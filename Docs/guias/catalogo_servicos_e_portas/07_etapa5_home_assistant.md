🌐 **Language / Idioma:** **English** | [Português (PT-BR)](07_etapa5_home_assistant.pt-BR.md)

# 🏠 Stage 5 (Special): Home Assistant & Complete Home Automation

#### 5.6. Home Assistant (Home Automation & Smart Home)

**Home Assistant** runs on port `:8123` in `host` network mode (`http://192.168.0.8:8123` or `http://home.pk.local` via Nginx Proxy Manager). `host` mode enables transparent auto-discovery of local mDNS, SSDP, UPnP, and ONVIF devices:

1. **First Access and Administrator Account:**
   - Open in your browser: `http://home.pk.local` (or `http://192.168.0.8:8123`).
   - Create your master administrator username and password.
   - Confirm the time zone as **`America/Campo_Grande`** (UTC-4) and the metric system.

2. **HACS (Home Assistant Community Store):**
   - HACS is the community store that enables advanced custom integrations (such as Xiaomi Miot and Alexa Media Player).
   - **Installation in the container (run over SSH on the mini PC):**
     ```bash
     sudo docker exec home-assistant_server_1 sh -c 'wget -O - https://get.hacs.xyz | bash -'
     sudo docker restart home-assistant_server_1
     ```
   - **Activation in the web interface:**
     - Go to **Settings** ⚙️ ➡️ **Devices & Services** ➡️ **+ Add Integration**.
     - Search for **HACS**, check the acceptance terms, and enter the authentication code generated at `github.com/login/device`.

3. **Xiaomi Robot Vacuum Integration (Xiaomi Home):**
   - In the sidebar menu **HACS** ➡️ **+ Explore & download repositories** ➡️ search for **`Xiaomi Miot Auto`** and download it.
   - Restart Home Assistant.
   - In **Settings ⚙️ ➡️ Devices & Services ➡️ + Add Integration**, select **Xiaomi Miot Auto**:
     - Authentication method: **Log in with Xiaomi account**.
     - Enter your Xiaomi account credentials (email/ID and password) and the server (Brazil / `br` or Other).
     - The robot vacuum is imported with map, accessory wear sensors (brush, filter), battery level, and full suction and cleaning controls.

4. **ICSee Cameras Integration (Local ONVIF / RTSP):**
   - Cameras compatible with the **ICSee** (Xiongmai) app natively support **ONVIF** and **RTSP** on the local network:
     - **ONVIF Port:** `8899`
     - **RTSP Media Port:** `554`
     - **ICSee / NetSurveillance App Port:** `34567`
   - In **Settings ⚙️ ➡️ Devices & Services ➡️ + Add Integration**, search for **ONVIF**:
     - **Name:** `Câmera ICSee` *(or the corresponding room)*.
     - **Host:** Camera's local IP (e.g., `192.168.0.4`).
     - **Port:** `8899` (or `554`).
     - **Username:** `admin`
     - **Password:** The password configured for the camera in the ICSee app.
   - *Result:* Low-latency live video streaming, snapshots, and motion sensors available directly on the Home Assistant dashboard.
   - **Custom WebRTC Dashboard + PTZ Controls + Recording:**
     To create a dedicated full-screen dashboard with low-latency video, camera rotation (corrected Pan/Tilt), snapshot buttons, and 30s video recording with direct download:
     1. Create a dashboard from scratch in **Settings ➡️ Dashboards** named `Câmeras`.
     2. Add a view with the **Panel (single card)** layout and insert a **Manual** card with the YAML code:
     ```yaml
     type: vertical-stack
     cards:
       - type: custom:webrtc-camera
         entity: camera.camera_icsee_mainstream
         muted: false
         media: video,audio,microphone
         shortcuts:
           - name: Microfone
             icon: mdi:microphone
       - type: horizontal-stack
         cards:
           - type: button
             name: Esquerda
             icon: mdi:arrow-left-bold
             tap_action:
               action: perform-action
               perform_action: onvif.ptz
               target:
                 entity_id: camera.camera_icsee_mainstream
               data:
                 pan: RIGHT
                 move_mode: ContinuousMove
           - type: button
             name: Cima
             icon: mdi:arrow-up-bold
             tap_action:
               action: perform-action
               perform_action: onvif.ptz
               target:
                 entity_id: camera.camera_icsee_mainstream
               data:
                 tilt: DOWN
                 move_mode: ContinuousMove
           - type: button
             name: Baixo
             icon: mdi:arrow-down-bold
             tap_action:
               action: perform-action
               perform_action: onvif.ptz
               target:
                 entity_id: camera.camera_icsee_mainstream
               data:
                 tilt: UP
                 move_mode: ContinuousMove
           - type: button
             name: Direita
             icon: mdi:arrow-right-bold
             tap_action:
               action: perform-action
               perform_action: onvif.ptz
               target:
                 entity_id: camera.camera_icsee_mainstream
               data:
                 pan: LEFT
                 move_mode: ContinuousMove
       - type: horizontal-stack
         cards:
           - type: button
             name: Tirar Foto
             icon: mdi:camera
             tap_action:
               action: perform-action
               perform_action: camera.snapshot
               target:
                 entity_id: camera.camera_icsee_mainstream
               data:
                 filename: /config/www/recordings/foto.jpg
           - type: button
             name: Baixar Foto
             icon: mdi:tray-arrow-down
             tap_action:
               action: url
               url_path: /local/recordings/foto.jpg
           - type: button
             name: Gravar 30s
             icon: mdi:record-rec
             tap_action:
               action: perform-action
               perform_action: camera.record
               target:
                 entity_id: camera.camera_icsee_mainstream
               data:
                 filename: /config/www/recordings/ultimo_video.mp4
                 duration: 30
           - type: button
             name: Baixar Vídeo
             icon: mdi:download
             tap_action:
               action: url
               url_path: /local/recordings/ultimo_video.mp4
     ```
     *(Media files are available at `/local/recordings/` with the route allowed in `configuration.yaml` via `allowlist_external_dirs`).*

5. **Rojeco Pet Feeder Integration (Tuya / Smart Life):**
   - Rojeco feeder hardware is based on the Tuya platform:
     - The feeder can be paired via the **Tuya Smart** or **Smart Life** app (putting it into pairing mode by holding the Wi-Fi button for 5s).
   - In **Settings ⚙️ ➡️ Devices & Services ➡️ + Add Integration**, select **Tuya**.
   - Open the Tuya/Smart Life app on your smartphone, use the QR Code scanner to scan the code on the Home Assistant screen, and confirm linking.
   - *Result:* Entities for manual portion dispensing, feeding log tracking, and empty-hopper alerts.

6. **Alexa Integration (Amazon Echo - Voice Announcements and Media):**
   - In **HACS** ➡️ **+ Explore & download repositories** ➡️ install the **`Alexa Media Player`** integration.
   - Restart Home Assistant.
   - In **Settings ⚙️ ➡️ Devices & Services ➡️ + Add Integration**, select **Alexa Media Player**:
     - Enter your Amazon email and password.
     - Domain: **`amazon.com.br`**.
     - Complete two-factor authentication (2FA/OTP).
   - *Result:* Your Echo speakers work as media players and you can create TTS (Text-to-Speech) automations so Alexa announces out loud when the robot finishes vacuuming or when the cats' food is served.

7. **Samsung Smart TVs & The Freestyle Projector (Tizen Remote Control):**
   - Samsung TVs and projectors are integrated via native websocket protocol (`samsungtv` / port `8002`):
     - **Living Room TV:** `media_player.tv_paumila_un70cu7700gxzd` / `remote.tv_paumila_un70cu7700gxzd` (IP `192.168.0.5`, MAC `1c:af:4a:d4:c6:e2`).
     - **Paumila Projector:** `media_player.projetor_paumila_sp_lsp3blaxza` / `remote.projetor_paumila_sp_lsp3blaxza` (IP `192.168.0.13`, MAC `80:8a:bd:2e:1a:d8`).
   - The D-Pad remote control uses the unified `remote.send_command` service sending direct commands (`KEY_UP`, `KEY_DOWN`, `KEY_LEFT`, `KEY_RIGHT`, `KEY_ENTER`, `KEY_HOME`, `KEY_RETURN`, number keys, and teletext colors `KEY_RED`, `KEY_GREEN`, `KEY_YELLOW`, `KEY_CYAN`).
   - **Remote Control YAML Template (Living Room TV):**
     ```yaml
     type: vertical-stack
     cards:
       - type: media-control
         entity: media_player.tv_paumila_un70cu7700gxzd
       - type: grid
         columns: 3
         square: false
         cards:
           - type: button
             name: Ligar/Desligar
             icon: mdi:power
             tap_action:
               action: perform-action
               perform_action: remote.toggle
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
           - type: button
             name: Início (Home)
             icon: mdi:home
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_HOME
           - type: button
             name: Voltar
             icon: mdi:undo
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_RETURN
       - type: grid
         columns: 3
         square: true
         cards:
           - type: button
             icon: mdi:blank
           - type: button
             name: Cima
             icon: mdi:chevron-up
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_UP
           - type: button
             icon: mdi:blank
           - type: button
             name: Esquerda
             icon: mdi:chevron-left
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_LEFT
           - type: button
             name: OK
             icon: mdi:checkbox-blank-circle
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_ENTER
           - type: button
             name: Direita
             icon: mdi:chevron-right
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_RIGHT
           - type: button
             icon: mdi:blank
           - type: button
             name: Baixo
             icon: mdi:chevron-down
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_DOWN
           - type: button
             icon: mdi:blank
       - type: horizontal-stack
         cards:
           - type: button
             name: Vol -
             icon: mdi:volume-minus
             tap_action:
               action: perform-action
               perform_action: media_player.volume_down
               target:
                 entity_id: media_player.tv_paumila_un70cu7700gxzd
           - type: button
             name: Mudo
             icon: mdi:volume-mute
             tap_action:
               action: perform-action
               perform_action: media_player.volume_mute
               target:
                 entity_id: media_player.tv_paumila_un70cu7700gxzd
           - type: button
             name: Vol +
             icon: mdi:volume-plus
             tap_action:
               action: perform-action
               perform_action: media_player.volume_up
               target:
                 entity_id: media_player.tv_paumila_un70cu7700gxzd
       - type: grid
         columns: 4
         square: false
         cards:
           - type: button
             name: Vermelho
             icon: mdi:circle
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_RED
           - type: button
             name: Verde
             icon: mdi:circle
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_GREEN
           - type: button
             name: Amarelo
             icon: mdi:circle
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_YELLOW
           - type: button
             name: Azul
             icon: mdi:circle
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_CYAN
       - type: grid
         columns: 3
         square: false
         cards:
           - type: button
             name: "1"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_1
           - type: button
             name: "2"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_2
           - type: button
             name: "3"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_3
           - type: button
             name: "4"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_4
           - type: button
             name: "5"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_5
           - type: button
             name: "6"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_6
           - type: button
             name: "7"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_7
           - type: button
             name: "8"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_8
           - type: button
             name: "9"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_9
           - type: button
             icon: mdi:blank
           - type: button
             name: "0"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.tv_paumila_un70cu7700gxzd
               data:
                 command: KEY_0
           - type: button
             icon: mdi:blank
     ```
   - **Remote Control YAML Template (Paumila Projector):**
     ```yaml
     type: vertical-stack
     cards:
       - type: media-control
         entity: media_player.projetor_paumila_sp_lsp3blaxza
       - type: grid
         columns: 3
         square: false
         cards:
           - type: button
             name: Ligar/Desligar
             icon: mdi:power
             tap_action:
               action: perform-action
               perform_action: remote.toggle
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
           - type: button
             name: Início (Home)
             icon: mdi:home
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_HOME
           - type: button
             name: Voltar
             icon: mdi:undo
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_RETURN
       - type: grid
         columns: 3
         square: true
         cards:
           - type: button
             icon: mdi:blank
           - type: button
             name: Cima
             icon: mdi:chevron-up
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_UP
           - type: button
             icon: mdi:blank
           - type: button
             name: Esquerda
             icon: mdi:chevron-left
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_LEFT
           - type: button
             name: OK
             icon: mdi:checkbox-blank-circle
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_ENTER
           - type: button
             name: Direita
             icon: mdi:chevron-right
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_RIGHT
           - type: button
             icon: mdi:blank
           - type: button
             name: Baixo
             icon: mdi:chevron-down
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_DOWN
           - type: button
             icon: mdi:blank
       - type: horizontal-stack
         cards:
           - type: button
             name: Vol -
             icon: mdi:volume-minus
             tap_action:
               action: perform-action
               perform_action: media_player.volume_down
               target:
                 entity_id: media_player.projetor_paumila_sp_lsp3blaxza
           - type: button
             name: Mudo
             icon: mdi:volume-mute
             tap_action:
               action: perform-action
               perform_action: media_player.volume_mute
               target:
                 entity_id: media_player.projetor_paumila_sp_lsp3blaxza
           - type: button
             name: Vol +
             icon: mdi:volume-plus
             tap_action:
               action: perform-action
               perform_action: media_player.volume_up
               target:
                 entity_id: media_player.projetor_paumila_sp_lsp3blaxza
       - type: grid
         columns: 4
         square: false
         cards:
           - type: button
             name: Vermelho
             icon: mdi:circle
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_RED
           - type: button
             name: Verde
             icon: mdi:circle
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_GREEN
           - type: button
             name: Amarelo
             icon: mdi:circle
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_YELLOW
           - type: button
             name: Azul
             icon: mdi:circle
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_CYAN
       - type: grid
         columns: 3
         square: false
         cards:
           - type: button
             name: "1"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_1
           - type: button
             name: "2"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_2
           - type: button
             name: "3"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_3
           - type: button
             name: "4"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_4
           - type: button
             name: "5"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_5
           - type: button
             name: "6"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_6
           - type: button
             name: "7"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_7
           - type: button
             name: "8"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_8
           - type: button
             name: "9"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_9
           - type: button
             icon: mdi:blank
           - type: button
             name: "0"
             tap_action:
               action: perform-action
               perform_action: remote.send_command
               target:
                 entity_id: remote.projetor_paumila_sp_lsp3blaxza
               data:
                 command: KEY_0
           - type: button
             icon: mdi:blank
     ```

---
