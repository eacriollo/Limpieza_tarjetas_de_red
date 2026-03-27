@echo off
title ServiLink - Limpieza de Red
cd /d "%~dp0"

:: Verificar admin
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Solicitando permisos de administrador...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:menu
cls
echo ================================================================
echo              SERVILINK - LIMPIEZA DE RED
echo ================================================================
echo.
echo Carpeta actual: %~dp0
echo.
echo 1. Limpieza basica
echo 2. Limpieza profunda
echo 3. Salir
echo.

if not exist "%~dp0servilink_limpieza_red_v3.ps1" (
    echo [ERROR] No se encontro el archivo:
    echo servilink_limpieza_red_v3.ps1
    echo.
    echo Debe estar en la misma carpeta que este .bat
    echo.
    pause
    exit /b 1
)

set /p opcion=Seleccione una opcion [1-3]: 

if "%opcion%"=="1" goto basica
if "%opcion%"=="2" goto profunda
if "%opcion%"=="3" goto fin

echo.
echo Opcion no valida.
pause
goto menu

:basica
cls
echo Ejecutando limpieza basica...
powershell -NoProfile -ExecutionPolicy Bypass -NoExit -File "%~dp0servilink_limpieza_red_v3.ps1"
echo.
pause
goto fin

:profunda
cls
echo Ejecutando limpieza profunda...
powershell -NoProfile -ExecutionPolicy Bypass -NoExit -File "%~dp0servilink_limpieza_red_v3.ps1" -DeepClean -RestartAtEnd
echo.
pause
goto fin

:fin
exit /b