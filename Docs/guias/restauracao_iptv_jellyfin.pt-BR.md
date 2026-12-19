🌐 **Idioma / Language:** [English](restauracao_iptv_jellyfin.md) | **Português (PT-BR)**

# Restauração da Lista IPTV (`config/iptv`)

Este guia descreve como restaurar a lista de canais (`config/iptv/canais_brasil.m3u`) no Jellyfin.

## Passo a Passo

1. No painel do **Jellyfin** (`http://192.168.0.8:8096`), acesse **Painel (Dashboard)** → **TV ao Vivo (Live TV)**.
2. Em **Dispositivos de Sintonização (Tuner Devices)**, clique em **+ (Adicionar)** e selecione **M3U Tuner**.
3. Informe o caminho do arquivo no container ou copie `config/iptv/canais_brasil.m3u` para um diretório acessível pelo Jellyfin (ex.: `/home/umbrel/umbrel/home/Downloads/media/iptv/canais_brasil.m3u`).
4. Salve e execute a tarefa agendada **Atualizar Guia (Refresh Guide)** em **TV ao Vivo**.
