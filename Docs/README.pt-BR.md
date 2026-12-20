🌐 **Idioma / Language:** [English](README.md) | **Português (PT-BR)**

# 📚 Documentação Técnica — Homelab umbrelOS

> Bem-vindo à central de documentação e engenharia do **Homelab umbrelOS** rodando no **Blackview MP100 Pro** (Intel Core i5-12450H, 16GB RAM DDR4, 1TB NVMe, 3TB HDs externos).

Esta pasta organiza de forma clara, modular e rastreável todos os manuais operacionais, decisões arquiteturais, relatórios de contexto, testes automatizados e pendências do sistema.

---

## 🗂️ Estrutura e Mapa de Navegação

```text
Docs/
├── README.pt-BR.md                                 # Este índice central unificado (PT-BR)
│
├── 📖 guias/                                       # Manuais práticos de operação, manutenção e setup
│   ├── catalogo_servicos_e_portas/                 # Catálogo modular de portas, apps e credenciais
│   │   ├── README.pt-BR.md                         # Índice do catálogo de serviços
│   │   ├── 01_tabela_geral_portas_e_roteiro.pt-BR.md
│   │   ├── 02_etapa1_fundacao_rede_samba.pt-BR.md
│   │   ├── 03_etapa2_dockge_e_gerenciamento.pt-BR.md
│   │   ├── 04_etapa3_qbittorrent_prowlarr.pt-BR.md
│   │   ├── 05_etapa4_radarr_sonarr_bazarr.pt-BR.md
│   │   ├── 06_etapa5_streaming_e_nuvem.pt-BR.md
│   │   ├── 07_etapa5_home_assistant.pt-BR.md
│   │   └── 08_dominios_npm_rotinas_e_energia.pt-BR.md
│   ├── guia_autonomia_e_manutencao_remota.pt-BR.md # Scripts em 1 comando (Dashboard, Limpeza, Rollback)
│   ├── atualizacao_containers_docker.pt-BR.md      # Atualização segura de stacks customizadas e apps da loja
│   ├── backups_retencao_e_sincronizacao.pt-BR.md   # Backups no disk3, retenção (7) e sync leve no Pop!_OS
│   ├── betor_sincronizacao.pt-BR.md                # Sincronização e agendamento systemd do BeTor
│   ├── deduplicacao_hardlinks_disk1.pt-BR.md       # Deduplicação e hardlinks em /media no disk1
│   ├── dns_local_e_dominios_pk_local.pt-BR.md      # Verificação de DNS local e domínios *.pk.local
│   ├── fluxo_pedidos_jellyseerr_arr_betor.pt-BR.md # Fluxo completo Jellyseerr -> Arr-Stack -> BeTor -> Jellyfin
│   ├── guia_nextcloud_volumes_externos.pt-BR.md    # Restauração de volumes externos do Nextcloud após updates
│   ├── persistencia_volumes_loja_umbrel.pt-BR.md   # Persistência automática (--fix-mounts) de volumes da loja Umbrel
│   ├── recuperacao_hds_e_samba.pt-BR.md            # Diagnóstico e remontagem por UUID pós-queda de energia
│   ├── reparo-discos-ext4.pt-BR.md                 # Diagnóstico e reparo ext4 (fsck.ext4) nos discos externos
│   ├── reparo-zrok.pt-BR.md                        # Diagnóstico e reparo automático de túneis públicos zrok v2
│   ├── restauracao_tailscale_serve.pt-BR.md        # Restauração das rotas HTTPS do Tailscale Serve
│   ├── recuperacao_containers_docker.pt-BR.md      # Recuperação de containers Docker (restarting/exited/PID)
│   ├── restauracao_nginx_proxy_manager.pt-BR.md    # Restauração dos Proxy Hosts do Nginx Proxy Manager
│   ├── restauracao_samba.pt-BR.md                  # Restauração do smb.conf e trava imutável do Samba
│   ├── restauracao_certificados_ssl.pt-BR.md       # Restauração da CA local e certificados wildcard SSL
│   ├── restauracao_iptv_jellyfin.pt-BR.md          # Restauração da lista M3U de IPTV no Jellyfin
│   ├── pos_instalacao_portas_e_testes.pt-BR.md     # Índice de transição e resumo de portas
│   ├── acesso_mobile_android_samsung.pt-BR.md      # Acesso via smartphones Samsung / Android
│   ├── iptv_e_guia_epg_jellyfin.pt-BR.md           # Grade XMLTV e IPTV curado para o Jellyfin
│   ├── backup_rapido_ntfs_e_formatacao.pt-BR.md    # Migração inicial e particionamento ext4
│   └── deploy_projetos_dev_coolify_npm.pt-BR.md    # Orquestração e deploy de stacks de desenvolvimento
│
├── 🏛️ arquitetura/                                 # Decisões fundamentais e topologia de engenharia
│   ├── blindagem_falhas_energia.pt-BR.md           # Estratégia contra corrupção e dirty shutdowns
│   ├── formatacao_hds_mergerfs_snapraid.pt-BR.md   # Razões para a arquitetura 100% nativa sem camadas virtuais
│   ├── dns_dominios_locais_npm.pt-BR.md            # AdGuard Home + Nginx Proxy Manager (*.pk.local)
│   ├── zrok_acesso_remoto.pt-BR.md                 # Túneis Zero-Trust públicos via zrok v2
│   ├── cloudflare_tunnels_acesso_remoto.pt-BR.md   # Túneis Cloudflare alternativos
│   └── instalacao_certificado_ssl_homelab.pt-BR.md # Autoridade Certificadora local (CA) e HTTPS
│
├── 🧪 testes/                                      # Validação e testes automatizados
│   └── suite_de_testes_e_integridade.pt-BR.md      # Manual da suíte de testes (Python + Bash / Unitários + Integração)
│
├── 🚨 issues/                                      # Registro de pendências e melhorias
│   └── issues_e_pendencias.pt-BR.md                # Roadmap de homologações (BeTor, TVs, Issue 9 .env)
│
└── 📋 relatorios/                                  # Histórico e registros de contexto
    └── nova_conversa_contexto.pt-BR.md             # Linha do tempo e decisões acumuladas do projeto
```

---

## 🚀 Acessos Rápidos Mais Utilizados

### 1. Rotinas Diárias e Manutenção
- **Como funciona o backup (disk3 + Pop!_OS) e retenção de 7 snapshots:** [Backups, Retenção e Sincronização](guias/backups_retencao_e_sincronizacao.pt-BR.md)
- **Como monitorar a saúde do Mini PC:** [Guia de Autonomia e Manutenção Remota](guias/guia_autonomia_e_manutencao_remota.pt-BR.md#1-painel-de-saúde-do-hardware-e-discos)
- **O que fazer se um HD sumir ou cair o cabo USB:** [Recuperação de HDs e Samba](guias/recuperacao_hds_e_samba.pt-BR.md)
- **Como diagnosticar e reparar erros ext4 / I/O (`fsck.ext4`) nos discos:** [Diagnóstico e Reparo de Discos Externos](guias/reparo-discos-ext4.pt-BR.md)
- **Como diagnosticar e reparar túneis públicos zrok v2 com shares órfãos:** [Diagnóstico e Reparo de Túneis Públicos (`zrok v2`)](guias/reparo-zrok.pt-BR.md)
- **Como restaurar o Tailscale Serve (`config/tailscale`):** [Restauração do Tailscale Serve](guias/restauracao_tailscale_serve.pt-BR.md)
- **Como recuperar containers Docker em restart/exited:** [Recuperação de Containers Docker](guias/recuperacao_containers_docker.pt-BR.md)
- **Como restaurar o Nginx Proxy Manager (`config/npm`):** [Restauração do Nginx Proxy Manager](guias/restauracao_nginx_proxy_manager.pt-BR.md)
- **Como restaurar o Samba (`config/samba`):** [Restauração do Samba](guias/restauracao_samba.pt-BR.md)
- **Como restaurar os Certificados SSL (`config/ssl`):** [Restauração dos Certificados SSL](guias/restauracao_certificados_ssl.pt-BR.md)
- **Como restaurar a Lista IPTV (`config/iptv`):** [Restauração da Lista IPTV](guias/restauracao_iptv_jellyfin.pt-BR.md)
- **Como rodar testes de integridade:** [Suíte de Testes e Integridade](testes/suite_de_testes_e_integridade.pt-BR.md)

### 2. Configurações e Portas das Aplicações
- **Tabela de Portas e Credenciais:** [Catálogo 01 - Portas e Serviços](guias/catalogo_servicos_e_portas/01_tabela_geral_portas_e_roteiro.pt-BR.md)
- **Home Assistant (Câmeras, Xiaomi, Alexa, TVs):** [Catálogo 07 - Home Assistant](guias/catalogo_servicos_e_portas/07_etapa5_home_assistant.pt-BR.md)
- **Streaming e Nuvem (Jellyfin, Immich, Nextcloud):** [Catálogo 06 - Streaming e Nuvem](guias/catalogo_servicos_e_portas/06_etapa5_streaming_e_nuvem.pt-BR.md)
- **Acesso Remoto Seguro Fora de Casa:** [Arquitetura de Túneis zrok v2](arquitetura/zrok_acesso_remoto.pt-BR.md)

---

## 🛡️ Princípios Canônicos do Repositório
Para qualquer intervenção no servidor, consulte previamente as diretrizes centrais em:
👉 **[`AGENTS.md`](../AGENTS.md)** (Topologia, senhas, IP fixo `192.168.0.8`, regras de `sudo` e Rugix OS).
