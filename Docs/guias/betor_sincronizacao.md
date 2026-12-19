🌐 **Language / Idioma:** **English** | [Português (PT-BR)](betor_sincronizacao.pt-BR.md)

# Periodic BeTor Synchronization (`homelab-betor-sync`)

**BeTor** has an automatic schedule on the server (`192.168.0.8`) that triggers scraping of Brazilian trackers every **6 hours** via a `systemd timer` (configured by `homelab-daemon.sh`):

- **Timer:** `homelab-betor-sync.timer`
- **Service:** `homelab-betor-sync.service`
- **Executed action:** `docker exec prowlarr curl -s -X POST -H "Content-Type: application/json" -d '{"deep": 1}' http://betor-api:8000/v1/scrape/`

---

## 1. Check if the Timer Ran Properly

From **Pop!_OS (Desktop)**, run:

```bash
./scripts/utils/homelab_betor_sync.sh
```

The script connects via SSH to the server and displays:
1. When the **last run** (`LAST`) was and when the **next run** (`NEXT`) will be.
2. The current status of `homelab-betor-sync.service`.
3. The latest `journalctl` logs to confirm whether the call to the BeTor API (`betor-api:8000/v1/scrape/`) succeeded.

---

## 2. Run Manually or Reschedule

- **Run now (without changing the timer schedule):**
  ```bash
  ./scripts/utils/homelab_betor_sync.sh --run
  ```
- **Run now and reschedule the next 6h cycle starting from now:**
  ```bash
  ./scripts/utils/homelab_betor_sync.sh --reschedule
  ```
