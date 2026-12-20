🌐 **Idioma / Language:** [English](reparo-zrok.md) | **Português (PT-BR)**

# Diagnóstico e Reparo de Túneis Públicos (`zrok v2`)

Este guia documenta como diagnosticar e reparar automaticamente os túneis públicos zrok v2 (`zrok-karteman`, `zrok-diarios`, `zrok-investimentos`, `zrok-cloud` e `zrok-jellyfin`) quando falham por shares órfãos/presos ou rate limit na API, utilizando o script `scripts/utils/homelab_reparar_zrok.sh`.

<!-- doc-ref: scripts/utils/homelab_reparar_zrok.sh::find_share_token_for_name -->
<!-- doc-ref: scripts/utils/homelab_reparar_zrok.sh::delete_share_with_retry -->

## Quando usar

- Um ou mais containers `zrok-*` aparecem como `Exited (1)` ou `Exited (2)` após queda de energia ou reinicialização abrupta.
- Os logs dos containers exibem conflito de share órfão:
  `name '<nome>' in namespace 'public' is in use by share '<token>'; run 'zrok2 delete share <token>' to release it`.
- Os logs exibem erro de rate limit da API:
  `the zrok service is busy, retry shortly`.
- O `scripts/utils/homelab_auditar_zrok.sh` reporta HTTP `404` para um túnel público após a janela de escalonamento de boot (`~90s`).

## Execução (Pop!_OS ou Mini PC)

O script detecta automaticamente se está rodando localmente no Mini PC (`/data/zrok/.zrok2` presente) ou no Pop!_OS (executando os comandos remotamente via SSH em `umbrel@192.168.0.8`).

### 1. Diagnóstico (somente leitura)

```bash
./scripts/utils/homelab_reparar_zrok.sh --check
```

Verifica:
- Status atual dos 5 containers Docker do zrok.
- Tokens de share ativos ou órfãos vinculados a cada nome reservado via `zrok2 overview --json`.
- Últimas linhas de erro dos logs para qualquer container parado.

### 2. Reparo automático

Reparar todos os túneis parados/com falha (pula containers que já estão `Up`):

```bash
./scripts/utils/homelab_reparar_zrok.sh --repair
```

Reparar um túnel específico (aceita o nome completo do container ou apelido curto: `karteman`, `diarios`, `investimentos`, `cloud`, `jellyfin`):

```bash
./scripts/utils/homelab_reparar_zrok.sh --repair jellyfin
```

Forçar recriação mesmo que os containers já estejam rodando, com intervalo customizado anti-rate-limit:

```bash
./scripts/utils/homelab_reparar_zrok.sh --repair all --force --delay 20
```

## Validação

Como o `compose/tunnels/docker-compose.yml` usa escalonamento interno no boot (`20s` a `80s`), aguarde cerca de `90s` após o reparo e execute o auditor:

```bash
./scripts/utils/homelab_auditar_zrok.sh
```
