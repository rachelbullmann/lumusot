@echo off
title LumusOT — Inicializacao 1-Clique
echo ============================================
echo        LumusOT — Academia de Aethelgard
echo ============================================
echo.

where docker >nul 2>&1
if errorlevel 1 (
    echo [ERRO] Docker nao encontrado. Instale e abra o Docker Desktop primeiro.
    pause
    exit /b 1
)

docker info >nul 2>&1
if errorlevel 1 (
    echo [AVISO] Docker Desktop nao esta rodando. Abra o Docker Desktop e aguarde ficar verde.
    pause
    exit /b 1
)

if not exist ".env" (
    echo [1/3] Criando arquivo .env a partir do .env.example...
    copy /Y ".env.example" ".env" >nul
) else (
    echo [1/3] Arquivo .env ja existe.
)

echo [2/3] Subindo MariaDB, Servidor Canary e Portal Web no Docker...
docker compose up -d --build
if errorlevel 1 (
    echo [ERRO] Falha ao subir os containers. Verifique os logs acima.
    pause
    exit /b 1
)

echo [3/3] Abrindo o Portal Web em http://localhost:8080 ...
start "" "http://localhost:8080"

echo.
echo ============================================
echo  LumusOT iniciado com sucesso!
echo  Portal Web:   http://localhost:8080
echo  Login HTTP:   http://127.0.0.1:8080/login.php
echo  Login TCP:    127.0.0.1:7171 (Jogo: 7172)
echo  Conta GM:     @god / senha: god (use !lumusot_setup)
echo ============================================
echo.
pause
