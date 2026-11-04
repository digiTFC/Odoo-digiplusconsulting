$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)

function New-Secret {
    $bytes = New-Object byte[] 32
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    return ([BitConverter]::ToString($bytes)).Replace('-', '').ToLowerInvariant()
}

$envPath = Join-Path $projectRoot '.env'
if (!(Test-Path -LiteralPath $envPath)) {
    [IO.File]::WriteAllText($envPath, [IO.File]::ReadAllText((Join-Path $projectRoot '.env.example')), $utf8)
}
$secretPath = Join-Path $projectRoot 'secrets/db_password.txt'
if (!(Test-Path -LiteralPath $secretPath)) {
    [IO.File]::WriteAllText($secretPath, (New-Secret), $utf8)
}
$configPath = Join-Path $projectRoot 'config/odoo.conf'
if (!(Test-Path -LiteralPath $configPath)) {
    $template = [IO.File]::ReadAllText((Join-Path $projectRoot 'config/odoo.conf.example'))
    [IO.File]::WriteAllText($configPath, $template.Replace('__ADMIN_PASSWORD__', (New-Secret)), $utf8)
}
Write-Host 'Configuration prete. Le mot de passe maitre est dans config/odoo.conf (admin_passwd).'
Write-Host 'Demarrage : docker compose up -d --build'
