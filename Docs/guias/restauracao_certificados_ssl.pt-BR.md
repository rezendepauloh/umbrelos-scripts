🌐 **Idioma / Language:** [English](restauracao_certificados_ssl.md) | **Português (PT-BR)**

# Restauração dos Certificados SSL (`config/ssl`)

Este guia descreve como restaurar a Autoridade Certificadora local (`homelab-ca.crt`) e o certificado wildcard (`wildcard.crt` / `wildcard.key`) para os domínios `*.pk.local`.

## 1. No Mini PC (Nginx Proxy Manager)
1. Acesse o painel do Nginx Proxy Manager (`http://192.168.0.8:81`).
2. Vá em **SSL Certificates** → **Add SSL Certificate** → **Custom**.
3. Envie os arquivos de `config/ssl/`:
   - **Certificate Key:** `wildcard.key`
   - **Certificate:** `wildcard.crt`
   - **Intermediate Certificate:** `homelab-ca.crt`

## 2. Nos Dispositivos Clientes (Pop!_OS / Desktop)
Para que o navegador confie nos certificados `*.pk.local` sem alertas:
```bash
sudo cp config/ssl/homelab-ca.crt /usr/local/share/ca-certificates/homelab-ca.crt
sudo update-ca-certificates
```

> [!NOTE]
> Consulte também [config/ssl/README.md](../../config/ssl/README.md) para detalhes de regeneração caso o certificado expire.
