🌐 **Language / Idioma:** [English](recuperacao_containers_docker.md) | **Português (PT-BR)**

<!-- doc-ref: scripts/utils/homelab_recuperar_containers.sh -->

# Recuperação de Containers Docker (`homelab_recuperar_containers.sh`)

Este guia explica como diagnosticar e recuperar containers Docker presos em loop de `restarting`, parados (`exited`), `dead` ou não saudáveis (`unhealthy`) no Mini PC com umbrelOS (`192.168.0.8`).

## Causa Comum: Arquivos PID Órfãos (ex.: `betor-scrapyd`)

Após um desligamento abrupto ou queda de energia, alguns serviços deixam um arquivo PID órfão na camada gravável do container. Um exemplo clássico é o `betor-scrapyd` (Twisted/Scrapyd):

```text
Another twistd server is running, PID 1
```

Quando o Docker reinicia o container, o novo processo também recebe PID `1`, encontra o antigo arquivo `twistd.pid` apontando para o PID `1` e aborta imediatamente. Recriar o container com `docker compose up -d --force-recreate` limpa a camada gravável corrompida e restaura a operação normal.

## Uso

O script utilitário [homelab_recuperar_containers.sh](../../scripts/utils/homelab_recuperar_containers.sh) pode ser executado a partir do **Desktop Pop!_OS** (conecta via SSH em `umbrel@192.168.0.8`) ou diretamente no **Mini PC**:

| Comando | Ação |
| :--- | :--- |
| `./scripts/utils/homelab_recuperar_containers.sh --status` | Lista containers em estado `restarting`, `exited`, `dead` ou `unhealthy` com seus metadados do Compose e últimas linhas de log (padrão). |
| `./scripts/utils/homelab_recuperar_containers.sh --fix` | Recupera automaticamente os containers com falha: executa `docker compose --env-file /data/config.env -f <compose> up -d --force-recreate <service>` para serviços Compose, ou `docker restart` para containers avulsos. |
| `./scripts/utils/homelab_recuperar_containers.sh --stack <nome>` | Força a recriação de todos os serviços de uma stack customizada específica em `compose/<nome>/docker-compose.yml` (ex.: `betor`, `arr-stack`, `management`, `tunnels`). |
| `./scripts/utils/homelab_recuperar_containers.sh --help` | Exibe a ajuda e as flags disponíveis. |

## Exemplos

### 1. Verificar containers com falha (Desktop Pop!_OS ou Mini PC)
```bash
./scripts/utils/homelab_recuperar_containers.sh --status
```

### 2. Recuperar automaticamente todos os containers com falha
```bash
./scripts/utils/homelab_recuperar_containers.sh --fix
```

### 3. Forçar a recriação da stack BeTor
```bash
./scripts/utils/homelab_recuperar_containers.sh --stack betor
```
