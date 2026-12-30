@echo off
title LumusOT — Parar Servidor
echo Encerrando containers do LumusOT (MariaDB, Canary e Portal Web)...
docker compose down
echo.
echo LumusOT encerrado com sucesso!
pause
