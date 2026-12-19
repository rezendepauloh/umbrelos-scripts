🌐 **Language / Idioma:** **English** | [Português (PT-BR)](03_etapa2_dockge_e_gerenciamento.pt-BR.md)

# 🐳 Stage 2: Dockge and Stack Management

### 🔹 STAGE 2: Dockge and Management Credentials

#### 2.1. Dockge (`http://umbrel.local:5001`)
1. On first access, create your master administrator username and password.
2. You will see the `management` and `arr-stack` stacks listed in green as active.

#### 2.2. Uptime Kuma (`http://umbrel.local:3001`)
1. Create the administrator account.
2. Add the first HTTP monitors to track service health:
   - Type: HTTP(s)
   - Name: `umbrelOS` ➡️ `http://umbrel.local`
   - Name: `Dockge` ➡️ `http://umbrel.local:5001`
   - Name: `NPM` ➡️ `http://umbrel.local:81`

---
