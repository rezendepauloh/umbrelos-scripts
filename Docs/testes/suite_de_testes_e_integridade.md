🌐 **Language / Idioma:** **English** | [Português (PT-BR)](suite_de_testes_e_integridade.pt-BR.md)

# 🧪 Unified Test and Integrity Suite (Homelab umbrelOS)

This document describes the architecture, structure, and complete execution guide for the **Automated Test Suite** of the umbrelOS Homelab.

Following the same architectural pattern as our **Pop!_OS Workstation Setup**, **Espanso STI**, and **Paulo Investimentos** projects, the suite was redesigned to provide:
1. **Local Unit Tests:** Instant static and syntax validation of Bash scripts (`bash -n`), execute permissions (`+x`), Docker Compose files, and configuration templates, without needing network access or touching the server.
2. **Remote Integration Tests:** Infrastructure audit on the mini PC (`192.168.0.8`) covering physical disks, Samba, persistence daemons, Docker containers, HTTP ports, public zrok v2 tunnels, and Tailscale VPN.
3. **Flexible Runners:** Support for both a modern Python runner (`run_all.py` with detailed ANSI millisecond statistics) and an executable Bash wrapper (`run_all.sh`).

---

## 🎯 Suite Objective

Ensure automated end-to-end validations without manual intervention after critical events such as:
1. Power outages and cold reboots (*dirty shutdowns*).
2. umbrelOS system updates or Debian package upgrades.
3. Creating or updating stacks in Dockge.
4. Maintenance on USB connections and external HDD cables.
5. Edits to infrastructure scripts or additions of new variables/stacks.

---

## 🏗️ Architecture and Directory Structure

The suite is organized under the [`tests/`](../../tests) directory with a strict separation between unit and integration tests:

<!-- doc-ref: tests/run_all.py::run_suite -->
<!-- doc-ref: tests/unit/test_config_consistency.py::TestConfigAndArchitectureConsistency -->
<!-- doc-ref: tests/unit/test_docs_governance.py::TestDocsAsCodeGovernance -->

```text
tests/
├── run_all.py                      # Unified Python runner with ANSI formatting, timings, and statistics
├── run_all.sh                      # Smart executable Bash wrapper with flag detection
├── README.md                       # Quick technical execution documentation
├── test_framework.sh               # Core Bash assertion library and remote SSH commands
│
├── unit/                           # 🔧 LOCAL UNIT TESTS (Pop!_OS / Zero side effects)
│   ├── test_syntax.py              # Validates 'bash -n' on scripts, Compose YAML, permissions (+x), and test_fix_mounts.sh
│   ├── test_config_consistency.py  # Validates config.env.example consistency, UUIDs, unified .env architecture, and no leaked passwords
│   ├── test_docs_governance.py     # Automated "Docs as Code" gate (indexes, links, H1, env vars, doc-ref, CLI flags)
│   ├── test_versioning.py          # Validates VERSION SemVer format and required bump on functional changes
│   ├── test_fix_mounts.sh          # Static validation of bind mount persistence (--fix-mounts)
│   └── test_reparar_discos.sh      # CLI and argument validation for homelab_reparar_discos.sh
│
└── integration/                    # 🚀 REMOTE INTEGRATION TESTS (Mini PC 192.168.0.8 via SSH)
    ├── test_homelab_integration.py # Python bridge to orchestrate infrastructure tests (with offline skipTest)
    ├── test_storage_and_mounts.sh  # Tests hardware UUIDs, mounts, and absence of duplicates
    ├── test_samba_services.sh      # Tests daemons (smbd/nmbd/wsdd2), chattr +i, and SMB shares
    ├── test_docker_stacks.sh       # Tests homelab_network and container statuses
    ├── test_http_endpoints.sh      # Tests HTTP status codes on web application ports
    ├── test_remote_tunnels.sh      # Tests public zrok v2 tunnels and Tailscale VPN
    ├── test_config_unification.sh  # Tests .env -> config.env unification, symlinks, and warning-free compose configs
    └── test_betor_arr_hardlinks.sh # Tests BeTor, Arr-Stack integration, and hardlink support on /media
```

---

## 📋 What Each Module Validates

| Module / Layer | File | Validation Scope |
| :--- | :--- | :--- |
| **Unit: Syntax & Mounts** | `unit/test_syntax.py`, `unit/test_fix_mounts.sh` | Validates syntax of all `.sh` scripts via `bash -n`, checks execute permission (`+x`), shebangs, syntactic integrity of `docker-compose.yml` files, and `--fix-mounts` mode consistency. |
| **Unit: Configs & Security** | `unit/test_config_consistency.py` | Validates required variables in `config.env.example`, checks hardware UUIDs against `AGENTS.md`, scans 100% of Git-tracked files (`git ls-files`) for secret leaks, and validates Fail-Closed hardening (`ttyd`, `zrok`), local bind (`127.0.0.1`) of internal proxies, and anti-Command Injection sanitization. |
| **Unit: Docs as Code** | `unit/test_docs_governance.py` | Enforces continuous documentation governance: no orphan files in `Docs/`, listing of modules/scripts/tests, integrity of relative Markdown links, `# H1` titles, variable coverage in `config.env.example`, `<!-- doc-ref: ... -->` validation via AST/regex, and CLI flag documentation. |
| **Integration: Storage** | `integration/test_storage_and_mounts.sh` | Mounting of `disk1`, `disk2`, `disk3`; exact hardware UUID matching (`fc0b5d7b-...` and `490440f1-...`); absence of duplicate `*(2)` mounts; native Jellyfin bind mount at `/home/Downloads/media`. |
| **Integration: Samba** | `integration/test_samba_services.sh` | `active` status for `smbd`, `nmbd`, and `wsdd2`; kernel immutable hardening (`chattr +i` on `/etc/samba/smb.conf`); listing and live connection to `[Compartilhado]` and `[Midia]` shares via `smbclient`. |
| **Integration: Docker** | `integration/test_docker_stacks.sh` | Presence of Docker network `homelab_network`; `running` status for Dockge, Dozzle, qBittorrent, Prowlarr, Jackett, Radarr, Sonarr, Jellyseerr, Bazarr, Karteman, Evolution API, BeTor, Diários Oficiais, Investimentos, Jellyfin, Nextcloud, Immich, Tailscale, and AdGuard. |
| **Integration: HTTP** | `integration/test_http_endpoints.sh` | Valid HTTP responses (`200`, `301`, `302`, `307`) on local service ports and authentication audit of the `ttyd` Web Terminal (`:7681` -> `401` without credentials, `401` with invalid password, and `200` with `config.env` credentials). |
| **Integration: Tunnels** | `integration/test_remote_tunnels.sh` | Verifies that the `umbrel-paulo` dashboard remains blocked (`404`), that `diarios-paulo` and `investimentos-paulo` reject anonymous access (`401`), that all 5 public tunnels (`cloud-paulo`, `jellyfin-paulo`, `karteman-paulo`, `diarios-paulo`, `investimentos-paulo`) respond online, and that the Tailscale VPN (`100.88.159.41`) is operational. |
| **Integration: Configs** | `integration/test_config_unification.sh` | Validates integrity and restricted permissions (`600`/`640`) of `/data/config.env`, presence of Compose variables, dynamic symlinks (`.env -> /data/config.env`), and runs `docker compose config` on all stacks ensuring no empty-variable warnings. |
| **Integration: BeTor & Hardlinks** | `integration/test_betor_arr_hardlinks.sh` | Validates BeTor workers, Prowlarr/Radarr/Sonarr/qBittorrent integration, and unified `/media` mount for hardlinks on `disk1`. |

---

## 🚀 How to Run the Tests

The suite features **automatic environment detection**: it identifies whether it is running from Pop!_OS (dispatching remote commands over key-authenticated SSH) or directly inside the mini PC's terminal.

### 💻 1. Run Only Local Code Unit Tests (Local and Instant)
Ideal for quickly verifying that new scripts have valid syntax and proper permissions, without depending on the network or connecting to the mini PC (runs in ~50ms):
```bash
./tests/run_all.sh --unit
# or directly via Python:
python3 tests/run_all.py --unit
```

### 🖥️ 2. Run Only Server Integration Tests (Remote)
Connects via SSH to the mini PC (`192.168.0.8`), runs checks with appropriate privileges, and audits peripherals, disks, containers, ports, and tunnels:
```bash
./tests/run_all.sh --integration
# or directly via Python:
python3 tests/run_all.py --integration
```

### ⚡ 3. Run the Full End-to-End Suite (Recommended)
Runs the local unit test battery followed by the full remote battery:
```bash
./tests/run_all.sh
# or:
python3 tests/run_all.py
```

### 🐚 4. Run in Pure Bash Mode
If you are directly on the server and want to run only the `.sh` scripts without invoking the Python interpreter:
```bash
./tests/run_all.sh --bash
```

---

## 📊 Sample Execution Output

```text
╔═══════════════════════════════════════════════════════════════╗
║     UMBRELOS SCRIPTS & HOMELAB — SUÍTE DE TESTES AUTOMATIZADA ║
╚═══════════════════════════════════════════════════════════════╝

▶ Executando Suíte: 🔧 Unitários: Sintaxe Bash, Compose YAML & Consistência de Configurações (/home/rezendepauloh/Documentos/DevProjects/Bash/umbrelos-scripts/tests/unit)
─────────────────────────────────────────────────────────────────
 ✔ PASS test_config_consistency.TestConfigAndArchitectureConsistency.test_01_config_example_contains_all_required_variables
 ✔ PASS test_config_consistency.TestConfigAndArchitectureConsistency.test_02_agents_md_has_canonical_uuids
 ✔ PASS test_config_consistency.TestConfigAndArchitectureConsistency.test_03_no_exposed_passwords_in_tracked_examples
 ✔ PASS test_syntax.TestBashSyntaxAndPermissions.test_01_all_bash_scripts_syntax_valid
 ✔ PASS test_syntax.TestBashSyntaxAndPermissions.test_02_all_scripts_have_shebang_and_permissions
 ✔ PASS test_syntax.TestBashSyntaxAndPermissions.test_03_docker_compose_files_valid_yaml
─────────────────────────────────────────────────────────────────
⏱ Tempo: 49.4ms | Rodados: 6 | Falhas: 0 | Erros: 0

▶ Executando Suíte: 🚀 Integração Remota: Storage, Samba, Docker, HTTP & Túneis zrok/Tailscale (/home/rezendepauloh/Documentos/DevProjects/Bash/umbrelos-scripts/tests/integration)
─────────────────────────────────────────────────────────────────
 ✔ PASS test_homelab_integration.TestHomelabIntegration.test_01_storage_and_mounts
 ✔ PASS test_homelab_integration.TestHomelabIntegration.test_02_samba_services_and_shares
 ✔ PASS test_homelab_integration.TestHomelabIntegration.test_03_docker_stacks_and_containers
 ✔ PASS test_homelab_integration.TestHomelabIntegration.test_04_http_endpoints_and_web_uis
 ✔ PASS test_homelab_integration.TestHomelabIntegration.test_05_remote_tunnels_and_tailscale
─────────────────────────────────────────────────────────────────
⏱ Tempo: 31101.0ms | Rodados: 5 | Falhas: 0 | Erros: 0

═════════════════════════════════════════════════════════════════
 ✔ SUCESSO: Todos os testes passaram perfeitamente!
 Total: 11 |  Passou: 11 |  Falhas: 0 |  Erros: 0 |  Ignorados: 0 |  Tempo Total: 31.15s
═════════════════════════════════════════════════════════════════
```

---

## 🛠️ Maintenance and Adding New Tests

To add validation for a newly added service, application, or tunnel:

1. **New Docker Container:** Open [`tests/integration/test_docker_stacks.sh`](../../tests/integration/test_docker_stacks.sh) and add:
   ```bash
   check_container "name-of-new-container" "Service Description"
   ```
2. **New Port / Web Endpoint:** Open [`tests/integration/test_http_endpoints.sh`](../../tests/integration/test_http_endpoints.sh) and add:
   ```bash
   assert_http_status "Application Name (:PORT)" "http://${HOST_IP}:PORT" "200|302"
   ```
3. **New zrok v2 Tunnel:** Open [`tests/integration/test_remote_tunnels.sh`](../../tests/integration/test_remote_tunnels.sh) and add:
   ```bash
   test_tunnel "Tunnel Name" "https://subdomain.shares.zrok.io" "user:password"
   ```
4. **New Configuration Variables:** Add the variable to the `required_vars` list in [`tests/unit/test_config_consistency.py`](../../tests/unit/test_config_consistency.py).
5. Run `./tests/run_all.sh` to confirm everything passes with 100% success.
