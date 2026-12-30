# LumusOT — Construtor Automático do Cliente Próprio (Windows)
# Baixa o OTClient 4.2 DirectX + data/modules, renomeia para LumusOT.exe,
# aplica o branding/login automático do LumusOT e embute client/mods/lumusot/.

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$Dest = Join-Path $RepoRoot "LumusOT-Client"
$Downloads = Join-Path $env:USERPROFILE "Downloads"
$BinZip = Join-Path $Downloads "otclient-windows-solution-directx.zip"
$SrcZip = Join-Path $Downloads "otclient-4.2-source.zip"
$TmpDir = Join-Path $Downloads "otclient-4.2-tmp"

Write-Host "=== Montando Cliente Proprio do LumusOT ===" -ForegroundColor Yellow

if (-not (Test-Path $BinZip)) {
    Write-Host "[1/4] Baixando executavel OTClient 4.2 (DirectX)..."
    Invoke-WebRequest -Uri "https://github.com/opentibiabr/otclient/releases/download/4.2/otclient-windows-solution-directx.zip" -OutFile $BinZip -UseBasicParsing
}
if (-not (Test-Path $SrcZip)) {
    Write-Host "[2/4] Baixando data/modules do OTClient 4.2..."
    Invoke-WebRequest -Uri "https://github.com/opentibiabr/otclient/archive/refs/tags/4.2.zip" -OutFile $SrcZip -UseBasicParsing
}

Write-Host "[3/4] Montando pasta LumusOT-Client..."
New-Item -ItemType Directory -Force -Path $Dest | Out-Null
Expand-Archive -Path $BinZip -DestinationPath $Dest -Force
if (Test-Path (Join-Path $Dest "otclient_dx_x64.exe")) {
    Move-Item -Path (Join-Path $Dest "otclient_dx_x64.exe") -Destination (Join-Path $Dest "LumusOT.exe") -Force
}
Remove-Item -Force -ErrorAction SilentlyContinue (Join-Path $Dest "otclient_dx_x64.exp"), (Join-Path $Dest "otclient_dx_x64.lib"), (Join-Path $Dest "otclient_dx_x64.pdb")

Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $TmpDir
Expand-Archive -Path $SrcZip -DestinationPath $TmpDir -Force
$SrcRoot = (Get-ChildItem $TmpDir -Directory | Select-Object -First 1).FullName
foreach ($item in @("data", "modules", "mods", "otclientrc.lua")) {
    $p = Join-Path $SrcRoot $item
    if (Test-Path $p) {
        Copy-Item -Path $p -Destination $Dest -Recurse -Force
    }
}
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $TmpDir

Write-Host "[4/4] Aplicando configuracao, wallpaper, protocolo 1532 e Painel Arcano do LumusOT..."
Copy-Item -Path (Join-Path $RepoRoot "client\config\init.lua") -Destination (Join-Path $Dest "init.lua") -Force
if (Test-Path (Join-Path $RepoRoot "client\assets\background.png")) {
    Copy-Item -Path (Join-Path $RepoRoot "client\assets\background.png") -Destination (Join-Path $Dest "data\images\background.png") -Force
}
Copy-Item -Path (Join-Path $RepoRoot "client\mods\lumusot") -Destination (Join-Path $Dest "mods\lumusot") -Recurse -Force
$gameLua = Join-Path $Dest "modules\gamelib\game.lua"
if (Test-Path $gameLua) {
    $txt = Get-Content $gameLua -Raw
    if ($txt -notmatch "1532") {
        $txt = $txt -replace "1524, 1525", "1524, 1525, 1532"
        Set-Content -Path $gameLua -Value $txt -Encoding UTF8
    }
}

Write-Host "Pronto! Abra $Dest\LumusOT.exe para jogar." -ForegroundColor Green
