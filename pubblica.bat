
@echo off
title SS-COLLECTOR - GitHub Automatic Upload
color 0A

echo ==========================================
echo       SS-COLLECTOR GITHUB UPLOADER
echo ==========================================
echo.

cd /d "%~dp0"

echo [1/6] Controllo Git...

where git >nul 2>&1

if errorlevel 1 (
    echo Git non trovato. Installazione automatica...
    
    where winget >nul 2>&1
    if errorlevel 1 (
        echo ERRORE: winget non disponibile.
        echo Installa Git da https://git-scm.com/downloads/win
        pause
        exit /b 1
    )

    winget install --id Git.Git -e --source winget --accept-package-agreements --accept-source-agreements

    set "PATH=%ProgramFiles%\Git\cmd;%ProgramFiles%\Git\bin;%PATH%"
)

set "PATH=%ProgramFiles%\Git\cmd;%ProgramFiles%\Git\bin;%PATH%"

where git >nul 2>&1
if errorlevel 1 (
    echo Git non disponibile. Riavvia il file dopo l'installazione.
    pause
    exit /b 1
)

echo.
echo [2/6] Configurazione Git...

git init
if errorlevel 1 goto error

git branch -M main

git config --get user.name >nul 2>&1
if errorlevel 1 (
    set /p GITNAME=Inserisci il tuo nome Git:
    call git config user.name "%GITNAME%"
)

git config --get user.email >nul 2>&1
if errorlevel 1 (
    set /p GITEMAIL=Inserisci la tua email GitHub:
    call git config user.email "%GITEMAIL%"
)

echo.
echo [3/6] Collegamento repository GitHub...

git remote get-url origin >nul 2>&1
if errorlevel 1 (
    git remote add origin https://github.com/lethozz/ss-collector.git
) else (
    git remote set-url origin https://github.com/lethozz/ss-collector.git
)

echo.
echo [4/6] Aggiunta dei file...

git add .
if errorlevel 1 goto error

echo.
echo [5/6] Creazione commit...

git diff --cached --quiet
if errorlevel 1 (
    git commit -m "Update ss-collector"
    if errorlevel 1 goto error
) else (
    echo Nessuna modifica da salvare.
)

echo.
echo [6/6] Caricamento su GitHub...

git push -u origin main
if errorlevel 1 goto error

echo.
echo ==========================================
echo          CARICAMENTO COMPLETATO!
echo ==========================================
echo.
echo Repository:
echo https://github.com/lethozz/ss-collector
echo.
start https://github.com/lethozz/ss-collector
pause
exit /b 0

:error
echo.
echo ERRORE DURANTE L'OPERAZIONE.
echo Controlla il messaggio qui sopra.
pause
exit /b 1
