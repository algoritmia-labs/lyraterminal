# LYRA - instalacion con un comando corto, sin GitHub.
# Este archivo es PUBLICO y no contiene secretos. Descarga lyra.enc (el instalador CIFRADO),
# pide la contrasena de LYRA, lo descifra y lo ejecuta. Sin la contrasena, lyra.enc no sirve.
# Uso en CMD:  powershell -c "irm https://raw.githubusercontent.com/algoritmia-labs/lyraterminal/main/i.ps1|iex"

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Write-Host ''
Write-Host '  LYRA: descargando el instalador...' -ForegroundColor Cyan

$origen = $env:LYRA_ORIGEN
if (-not $origen) { $origen = 'https://raw.githubusercontent.com/algoritmia-labs/lyraterminal/main/lyra.enc?v=' + (Get-Random) }
try {
    if ($origen -match '^https?://') { $datos = (New-Object Net.WebClient).DownloadData($origen) }
    else { $datos = [IO.File]::ReadAllBytes($origen) }
} catch {
    Write-Host '  No se pudo descargar el instalador. Revisa la conexion a internet.' -ForegroundColor Red
    return
}
if ([Text.Encoding]::ASCII.GetString($datos, 0, 5) -ne 'LYRA1') {
    Write-Host '  El instalador descargado no es valido.' -ForegroundColor Red
    return
}
$sal = $datos[5..20]; $iv = $datos[21..36]
$cif = New-Object byte[] ($datos.Length - 37); [Array]::Copy($datos, 37, $cif, 0, $cif.Length)

function Descifrar([string]$clave) {
    try {
        $kdf = [Security.Cryptography.Rfc2898DeriveBytes]::new([Text.Encoding]::UTF8.GetBytes($clave), [byte[]]$sal, 200000, [Security.Cryptography.HashAlgorithmName]::SHA256)
        $aes = [Security.Cryptography.Aes]::Create(); $aes.Key = $kdf.GetBytes(32); $aes.IV = [byte[]]$iv
        $p = $aes.CreateDecryptor().TransformFinalBlock($cif, 0, $cif.Length)
        if ([Text.Encoding]::ASCII.GetString($p, 0, 6) -ne 'LYRAOK') { return $null }
        $out = New-Object byte[] ($p.Length - 6); [Array]::Copy($p, 6, $out, 0, $out.Length)
        return ,$out
    } catch { return $null }
}

$instalador = $null
if ($env:LYRA_CLAVE) { $instalador = Descifrar $env:LYRA_CLAVE }
for ($i = 1; -not $instalador -and $i -le 3; $i++) {
    $s = Read-Host '  Contrasena de LYRA' -AsSecureString
    $b = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($s)
    try { $clave = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($b) } finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($b) }
    Write-Host '  Verificando...'
    $instalador = Descifrar $clave
    if (-not $instalador) { Write-Host '  Contrasena incorrecta.' -ForegroundColor Red }
}
if (-not $instalador) { Write-Host '  Demasiados intentos. Vuelve a pegar el comando para reintentar.' -ForegroundColor Red; return }

$f = Join-Path $env:TEMP ('Instalar-LYRA-' + [guid]::NewGuid().ToString('N') + '.cmd')
[IO.File]::WriteAllBytes($f, $instalador)
try { & $f } finally { Remove-Item $f -Force -ErrorAction SilentlyContinue }
