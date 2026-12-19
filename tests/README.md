🌐 **Language / Idioma:** **English** | [Português (PT-BR)](README.pt-BR.md)

# 🧪 Automated Test Suite — umbrelOS Homelab

This standardized test suite strictly follows the same architecture as the **Pop!_OS Workstation Setup**, **Espanso STI**, and **Paulo Investimentos** projects, supporting both static code validation (unit tests) and remote infrastructure integrity checks (integration tests).

---

## 📁 Directory Structure

```
tests/
├── run_all.py                    # Unified main runner with ANSI output and statistics
├── run_all.sh                    # Bash wrapper with automatic fallback and CLI options
├── test_framework.sh             # Core Bash assertion library and remote command helpers
├── unit/                         # 🔧 Unit Tests (Run on Pop!_OS without touching the server)
│   ├── test_syntax.py            # Bash syntax validation (bash -n), Compose YAML, +x, and test_fix_mounts.sh
│   ├── test_config_consistency.py# Template validation, AGENTS.md, UUIDs, and anti-secret-leak audit
│   ├── test_docs_governance.py   # Automatic "Docs as Code" barrier (indexes, links, H1, env vars, doc-ref, flags, i18n)
│   ├── test_versioning.py        # Validates VERSION SemVer format and version bump requirement on functional changes
│   ├── test_fix_mounts.sh        # Static validation of mount persistence (--fix-mounts)
│   └── test_reparar_discos.sh    # CLI and argument validation for homelab_reparar_discos.sh
└── integration/                  # 🚀 Integration Tests (Run on Mini PC via SSH or locally)
    ├── test_homelab_integration.py # Python bridge to orchestrate infrastructure tests (skipTest offline)
    ├── test_storage_and_mounts.sh  # disk1, disk2, disk3 mount points and bind mounts
    ├── test_samba_services.sh      # smbd, nmbd, wsdd2 daemons, chattr +i, and shares
    ├── test_docker_stacks.sh       # Stacks and 20+ essential Docker containers
    ├── test_http_endpoints.sh      # HTTP ports, local web UIs, and ttyd authentication
    ├── test_remote_tunnels.sh      # 5 public zrok v2 tunnels, Basic Auth, panel block, and Tailscale VPN
    ├── test_config_unification.sh  # .env -> /data/config.env symlinks, 600/640 permissions, and compose config
    └── test_betor_arr_hardlinks.sh # BeTor, Arr-Stack integration, and hardlink support in /media
```

---

## 🚀 How to Run

### 1. Run Full Suite (Unit + Remote Integration)
```bash
./tests/run_all.sh
# or
python3 tests/run_all.py
```

### 2. Run Code Unit Tests Only (Local / Fast)
Tests only the syntax of all `.sh` scripts, permissions, Docker Compose files, and configuration files, without needing network access or the Mini PC:
```bash
./tests/run_all.sh --unit
# or
python3 tests/run_all.py --unit
```

### 3. Run Server Integration Tests Only (Remote)
Checks disks, Samba, containers, ports, and tunnels directly on the Mini PC `192.168.0.8`:
```bash
./tests/run_all.sh --integration
# or
python3 tests/run_all.py --integration
```

### 4. Run in Pure Bash Mode
If you want to run via the traditional Bash runner without Python:
```bash
./tests/run_all.sh --bash
```
