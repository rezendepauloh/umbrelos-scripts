# -*- coding: utf-8 -*-
"""
Testes de Integração: Validação de Serviços, Hardware e Túneis no Homelab umbrelOS.
Executa verificações remotas diretas no mini PC (192.168.0.8) ou no próprio host se rodado nele.
"""

import os
import socket
import subprocess
import unittest

ROOT_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
TESTS_DIR = os.path.join(ROOT_DIR, 'tests')


def _is_homelab_reachable():
    """Retorna (True, motivo) se rodando no Mini PC ou se o host SSH estiver acessível."""
    if (
        socket.gethostname() == "umbrel"
        or os.path.exists("/data/umbrel-os")
        or os.path.exists("/data/bin/homelab-daemon.sh")
    ):
        return True, "local umbrelOS host"

    target_host = os.environ.get("TARGET_HOST", "192.168.0.8")
    ssh_user = os.environ.get("SSH_USER", "umbrel")
    ssh_key = os.environ.get("SSH_KEY", os.path.expanduser("~/.ssh/id_ed25519"))

    cmd = [
        "ssh",
        "-o", "BatchMode=yes",
        "-o", "ConnectTimeout=2",
        "-o", "StrictHostKeyChecking=no",
    ]
    if os.path.exists(ssh_key):
        cmd.extend(["-i", ssh_key])
    cmd.extend([f"{ssh_user}@{target_host}", "true"])

    try:
        res = subprocess.run(cmd, capture_output=True, text=True, timeout=4)
        if res.returncode == 0:
            return True, f"SSH reachable ({ssh_user}@{target_host})"
        return False, f"Servidor Homelab ({target_host}) inacessível via SSH neste ambiente (sandbox/CI)"
    except Exception as exc:
        return False, f"SSH indisponível ({exc})"


class TestHomelabIntegration(unittest.TestCase):
    """Executa a validação de infraestrutura e conectividade no mini PC."""

    @classmethod
    def setUpClass(cls):
        reachable, reason = _is_homelab_reachable()
        if not reachable:
            raise unittest.SkipTest(reason)

    def _run_sh_test(self, script_name):
        script_path = os.path.join(os.path.dirname(__file__), script_name)
        self.assertTrue(os.path.exists(script_path), f"Script {script_name} não encontrado em {os.path.dirname(__file__)}")
        res = subprocess.run(
            ['bash', script_path],
            capture_output=True,
            text=True
        )
        self.assertEqual(
            res.returncode, 0,
            f"Falha na execução de {script_name}:\n{res.stdout}\n{res.stderr}"
        )

    def test_01_storage_and_mounts(self):
        """Valida pontos de montagem dos 3 discos físicos e ausência de duplicatas *(2)."""
        self._run_sh_test('test_storage_and_mounts.sh')

    def test_02_samba_services_and_shares(self):
        """Valida daemons Samba (smbd, nmbd, wsdd2), blindagem chattr +i e acesso aos shares."""
        self._run_sh_test('test_samba_services.sh')

    def test_03_docker_stacks_and_containers(self):
        """Valida execução saudável dos containers Docker essenciais no servidor."""
        self._run_sh_test('test_docker_stacks.sh')

    def test_04_http_endpoints_and_web_uis(self):
        """Valida disponibilidade das portas HTTP de todos os serviços locais."""
        self._run_sh_test('test_http_endpoints.sh')

    def test_05_remote_tunnels_and_tailscale(self):
        """Valida acesso aos túneis públicos zrok v2 e conectividade Tailscale."""
        self._run_sh_test('test_remote_tunnels.sh')

    def test_06_config_unification(self):
        """Valida a unificação de variáveis (.env symlink para /data/config.env) e ausência de warnings."""
        self._run_sh_test('test_config_unification.sh')

    def test_07_betor_arr_and_hardlinks(self):
        """Valida BeTor, integração Prowlarr/Radarr/Sonarr/qBittorrent e suporte a hardlinks em /media."""
        self._run_sh_test('test_betor_arr_hardlinks.sh')


if __name__ == '__main__':
    unittest.main()

