🌐 **Language / Idioma:** **English** | [Português (PT-BR)](restauracao_certificados_ssl.pt-BR.md)

# SSL Certificates Restoration (`config/ssl`)

This guide describes how to restore the local Certificate Authority (`homelab-ca.crt`) and the wildcard certificate (`wildcard.crt` / `wildcard.key`) for `*.pk.local` domains.

## 1. On the Mini PC (Nginx Proxy Manager)
1. Access the Nginx Proxy Manager dashboard (`http://192.168.0.8:81`).
2. Go to **SSL Certificates** → **Add SSL Certificate** → **Custom**.
3. Upload the files from `config/ssl/`:
   - **Certificate Key:** `wildcard.key`
   - **Certificate:** `wildcard.crt`
   - **Intermediate Certificate:** `homelab-ca.crt`

## 2. On Client Devices (Pop!_OS / Desktop)
So the browser trusts `*.pk.local` certificates without warnings:
```bash
sudo cp config/ssl/homelab-ca.crt /usr/local/share/ca-certificates/homelab-ca.crt
sudo update-ca-certificates
```

> [!NOTE]
> Also see [config/ssl/README.md](../../config/ssl/README.md) for regeneration details in case the certificate expires.
