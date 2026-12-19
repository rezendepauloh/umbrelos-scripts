🌐 **Idioma / Language:** [English](reparo-discos-ext4.md) | **Português (PT-BR)**

# Diagnóstico e Reparo de Discos Externos (`ext4` / I/O)

Este guia documenta como diagnosticar e reparar erros de sistema de arquivos (`EXT4-fs error`, `Input/output error`, remontagem em `read-only`) nos discos externos do Mini PC (`disk1`, `disk2`, `disk3`) utilizando o script `scripts/utils/homelab_reparar_discos.sh`.

<!-- doc-ref: scripts/utils/homelab_reparar_discos.sh::check_disks -->
<!-- doc-ref: scripts/utils/homelab_reparar_discos.sh::repair_single_disk -->

## Quando usar

- O **Files** do umbrelOS exibe *"Não há tal arquivo ou pasta"* ao abrir um disco montado.
- O `rsync` ou backup falha com `Input/output error (5)`.
- O `dmesg` no Mini PC registra `EXT4-fs error`, `Remounting filesystem read-only` ou `Buffer I/O error`.

## Execução (a partir do Pop!_OS)

### 1. Diagnóstico (somente leitura)

```bash
bash scripts/utils/homelab_reparar_discos.sh --check
```

Verifica para `disk1`, `disk2` e `disk3`:
- Resolução do dispositivo pelo UUID canônico (`blkid -U`).
- Estado de montagem (`rw` vs `ro`) e teste de listagem do diretório raiz.
- Últimos erros `EXT4-fs` / `I/O error` no `dmesg` do Mini PC.

### 2. Reparo seguro (`fsck.ext4`)

```bash
bash scripts/utils/homelab_reparar_discos.sh --repair disk3
```

Para execução não-interativa (sem confirmação):

```bash
bash scripts/utils/homelab_reparar_discos.sh --repair disk3 --yes
```

O script resolve o dispositivo pelo UUID, desmonta todos os pontos de montagem ativos (`umount -l` nos caminhos do Umbrel), executa `fsck.ext4 -y` e remonta o disco em `/home/umbrel/umbrel/external/<disco>`.
