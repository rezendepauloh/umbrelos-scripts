🌐 **Language / Idioma:** **English** | [Português (PT-BR)](restauracao_iptv_jellyfin.pt-BR.md)

# IPTV Playlist Restoration (`config/iptv`)

This guide describes how to restore the channel playlist (`config/iptv/canais_brasil.m3u`) in Jellyfin.

## Step by Step

1. In the **Jellyfin** dashboard (`http://192.168.0.8:8096`), go to **Dashboard** → **Live TV**.
2. Under **Tuner Devices**, click **+ (Add)** and select **M3U Tuner**.
3. Enter the file path inside the container or copy `config/iptv/canais_brasil.m3u` to a directory accessible by Jellyfin (e.g., `/home/umbrel/umbrel/home/Downloads/media/iptv/canais_brasil.m3u`).
4. Save and run the scheduled task **Refresh Guide** under **Live TV**.
