# LYRA Terminal

Abre **CMD** y pega:

```cmd
powershell -c "irm https://raw.githubusercontent.com/algoritmia-labs/lyraterminal/main/i.ps1|iex"
```

Pide la **contraseña de LYRA** y se instala sola. No necesita GitHub.

`lyra.enc` es el instalador **cifrado** (AES-256, llave derivada con PBKDF2-SHA256 de 200.000 iteraciones). Sin la contraseña no sirve.
