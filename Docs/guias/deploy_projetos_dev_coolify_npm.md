🌐 **Language / Idioma:** **English** | [Português (PT-BR)](deploy_projetos_dev_coolify_npm.pt-BR.md)

# Dev Project Deployment and Organization Guide (Coolify, Dockge, Streamlit, JS, and NPM)

This guide explains how to organize your development applications (Python/Streamlit, Node.js/React, APIs, etc.), avoid port conflicts, and map friendly portless domains with **Nginx Proxy Manager (NPM)** and **AdGuard Home**.

---

## 1. Network and Port Architecture

In our Homelab, all containers run integrated on the internal Docker network named `homelab_network`.

### The Golden Rule of Nginx Proxy Manager (NPM):
> **You do not need to expose random ports on the host to access your applications from the browser!**

When a container is connected to the `homelab_network` network:
1. NPM can talk directly to the container using the **container name** (e.g., `streamlit-app`) and the **default internal port** (e.g., `8501`).
2. The user in the browser simply accesses `http://app.pk.local` (default port 80).
3. NPM transparently routes the request to the right container.

---

## 2. Option 1: Using Coolify (Self-Hosted PaaS - Vercel/Heroku Style)

**Coolify** is an all-in-one platform for managing deployments through a web interface.

### How to install Coolify on the mini PC:
Coolify has an official installer optimized to run on top of Docker:
```bash
curl -fsSL https://cdn.coollabs.io/coolify/install.sh | sudo bash
```
- **Web Dashboard:** `http://umbrel.local:8000`
- **In NPM:** Create the proxy host:
  - **Domain Names:** `coolify.pk.local`
  - **Forward Hostname / IP:** `http://umbrel.local` (or the IP `192.168.0.74`)
  - **Forward Port:** `8000`
  - **Websockets Support:** Enabled ✅

### Deploying on Coolify:
1. Open `http://coolify.pk.local`.
2. Create a new project.
3. Choose the source:
   - **Git Repository** (GitHub, GitLab, or local Git repository).
   - **Dockerfile** or **Docker Compose**.
4. Coolify automatically detects whether it is **Node.js**, **Python (Streamlit)**, **Static HTML**, etc.
5. It handles the build, environment variables (`.env`), and automatic restarts.

---

## 3. Option 2: Using Dockge or Docker Compose in `/mnt/storage/dev`

If you prefer creating your own `docker-compose.yml` files for each project:

### Recommended Folder Structure in `/mnt/storage/dev`:
```text
/mnt/storage/dev/
├── streamlit-financas/
│   ├── app.py
│   ├── requirements.txt
│   ├── Dockerfile
│   └── docker-compose.yml
├── node-dashboard/
│   ├── src/
│   ├── package.json
│   ├── Dockerfile
│   └── docker-compose.yml
└── api-python/
    ├── main.py
    └── docker-compose.yml
```

> **Samba Tip:** The `/mnt/storage/dev` folder is shared over the network as `smb://umbrel.local/Dev`. You can open this folder directly in your code editor (VS Code/Cursor) on Pop!_OS!

---

## 4. Ready-to-Use Deployment Templates

### A. Python Project with Streamlit
Create the `Dockerfile` in your project folder:
```dockerfile
FROM python:3.11-slim

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 8501

ENTRYPOINT ["streamlit", "run", "app.py", "--server.port=8501", "--server.address=0.0.0.0"]
```

And the `docker-compose.yml` file:
```yaml
services:
  streamlit-financas:
    build: .
    container_name: streamlit-financas
    restart: unless-stopped
    networks:
      - homelab_network

networks:
  homelab_network:
    external: true
```

---

### B. JavaScript / Node.js Project (Express / Fastify / React)
`docker-compose.yml` file:
```yaml
services:
  meu-app-node:
    build: .
    container_name: meu-app-node
    restart: unless-stopped
    networks:
      - homelab_network

networks:
  homelab_network:
    external: true
```

---

## 5. How to Register in Nginx Proxy Manager (NPM)

1. Access NPM at `http://umbrel.local:81` (Initial login: `admin@example.com` / `changeme`).
2. Go to **Hosts** ➡️ **Proxy Hosts** ➡️ **Add Proxy Host**.
3. Fill in your application's details:

| Field | What to fill in for Streamlit | What to fill in for Node.js |
| :--- | :--- | :--- |
| **Domain Names** | `financas.pk.local` | `app.pk.local` |
| **Scheme** | `http` | `http` |
| **Forward Hostname / IP** | `streamlit-financas` (container name!) | `meu-app-node` |
| **Forward Port** | `8501` | `3000` |
| **Block Common Exploits** | Enabled ✅ | Enabled ✅ |
| **Websockets Support** | Enabled ✅ *(required for Streamlit)* | Enabled ✅ |

4. Click **Save**.
5. Done! Now anyone in your home can access `http://financas.pk.local` directly, without memorizing ports!
