@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

:: Configuración
set REPO_NAME=Universo
set GITHUB_USER=quark-cha  :: ¡Cámbialo por tu usuario!

echo === GESTOR DE REPOSITORIO UNIVERSO ===
echo.

:: Verificar si Git está instalado
where git >nul 2>nul
if errorlevel 1 (
    echo ERROR: Git no está instalado o no está en el PATH
    pause
    exit /b 1
)

:: Moverse a la carpeta padre (desde Universo a su directorio padre)
cd ..
echo Directorio actual: %CD%

:: Verificar que estamos en el lugar correcto
if not exist "%REPO_NAME%" (
    echo ERROR: No se encuentra la carpeta %REPO_NAME% en el directorio actual
    echo Directorio actual: %CD%
    pause
    exit /b 1
)

:: Entrar a la carpeta Universo
cd %REPO_NAME%
echo Trabajando en: %CD%
echo.

:: Verificar si es un repositorio Git, si no inicializarlo
if not exist ".git" (
    echo Inicializando repositorio Git...
    git init
    echo ¡Repositorio Git inicializado!
) else (
    echo Repositorio Git ya está inicializado.
)

:: Verificar conexión con repositorio remoto
git remote -v | findstr "origin" >nul
if errorlevel 1 (
    echo.
    echo No hay repositorio remoto configurado.
    echo ¿Deseas crear el repositorio en GitHub? (S/N)
    set /p crear_github=
    if /i "!crear_github!"=="S" (
        echo Creando repositorio en GitHub...
        :: Intentar con GitHub CLI si está instalado
        where gh >nul 2>nul
        if not errorlevel 1 (
            gh repo create %REPO_NAME% --public --confirm --push
        ) else (
            echo.
            echo GitHub CLI no está instalado.
            echo Para crear el repositorio manualmente:
            echo curl -u %GITHUB_USER% https://api.github.com/user/repos -d "{\"name\":\"%REPO_NAME%\"}"
            echo git remote add origin https://github.com/%GITHUB_USER%/%REPO_NAME%.git
            echo.
            echo ¿Quieres añadir el remote manualmente? (S/N)
            set /p add_remote=
            if /i "!add_remote!"=="S" (
                git remote add origin https://github.com/%GITHUB_USER%/%REPO_NAME%.git
            )
        )
    )
)

:: Añadir todos los archivos
echo.
echo Añadiendo todos los archivos al staging...
git add .

:: Verificar si hay cambios para commit
git status | findstr "nothing to commit" >nul
if not errorlevel 1 (
    echo.
    echo No hay cambios para commit.
    goto :push_changes
)

:: Hacer commit
echo.
echo Haciendo commit de los cambios...
git commit -m "Actualización automática: %date% %time%"

:push_changes
:: Subir cambios si hay remote configurado
git remote -v | findstr "origin" >nul
if not errorlevel 1 (
    echo.
    echo Subiendo cambios al repositorio remoto...
    
    :: Intentar con main primero, luego master
    git push -u origin main 2>nul 
    if errorlevel 1 (
        git push -u origin master 2>nul
        if errorlevel 1 (
            echo Creando rama main y subiendo...
            git branch -M main
            git push -u origin main
        )
    )
    echo ¡Cambios subidos exitosamente!
) else (
    echo.
    echo No hay repositorio remoto configurado. Los cambios están guardados localmente.
)

echo.
echo === PROCESO COMPLETADO ===
echo Repositorio: %CD%
echo Estado: Actualizado
echo.
pause