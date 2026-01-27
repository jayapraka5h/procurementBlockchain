@echo off
setlocal
echo ========================================================
echo   Smart Vehicle Procurement System - Auto Starter
echo ========================================================

REM 1. Setup Java
set "JAVA_EXE=java"
%JAVA_EXE% -version >nul 2>&1
if %errorlevel% equ 0 goto :MAVEN_SETUP

REM Check explicit paths
if exist "C:\Program Files\Java\jdk-17\bin\java.exe" (
    set "JAVA_EXE=C:\Program Files\Java\jdk-17\bin\java.exe"
    goto :CHECK_JAVA
)

if exist "C:\Program Files\Java\jdk-17.0.1\bin\java.exe" (
    set "JAVA_EXE=C:\Program Files\Java\jdk-17.0.1\bin\java.exe"
    goto :CHECK_JAVA
)

:CHECK_JAVA
"%JAVA_EXE%" -version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Could not find a working Java installation.
    echo Please install Java 17 manually from https://adoptium.net/
    pause
    exit /b
)

:MAVEN_SETUP

REM 2. Setup Maven (Portable)
set "MAVEN_VERSION=3.9.6"
set "MAVEN_DIR=%~dp0apache-maven-%MAVEN_VERSION%"
set "MVN_EXE=mvn"

call %MVN_EXE% -version >nul 2>&1
if %errorlevel% neq 0 (
    if not exist "%MAVEN_DIR%" (
        echo [INFO] Maven not found. Downloading Maven %MAVEN_VERSION%...
        
        REM Try to use system CURL if available
        if exist "C:\Windows\System32\curl.exe" (
            echo [INFO] Using Windows Curl...
            "C:\Windows\System32\curl.exe" -L -o maven.zip "https://dlcdn.apache.org/maven/maven-3/%MAVEN_VERSION%/binaries/apache-maven-%MAVEN_VERSION%-bin.zip"
        ) else (
            echo [INFO] Using PowerShell (with TLS 1.2)...
            powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri 'https://dlcdn.apache.org/maven/maven-3/%MAVEN_VERSION%/binaries/apache-maven-%MAVEN_VERSION%-bin.zip' -OutFile 'maven.zip'"
        )

        if not exist "maven.zip" (
            echo [ERROR] Failed to download Maven. check your internet connection.
            pause
            exit /b
        )
        
        echo [INFO] Extracting Maven...
        powershell -Command "Expand-Archive -Path 'maven.zip' -DestinationPath '%~dp0' -Force"
        del maven.zip
    )
    
    if exist "%MAVEN_DIR%\bin\mvn.cmd" (
        set "MVN_EXE=%MAVEN_DIR%\bin\mvn.cmd"
    ) else (
        echo [ERROR] Maven extraction failed. Expected directory: %MAVEN_DIR%
        pause
        exit /b
    )
)

echo.
echo [INFO] Using Java: %JAVA_EXE%
echo [INFO] Using Maven: %MVN_EXE%
echo.

echo [Step 1/2] Installing Dependencies...
echo --------------------------------------------------------
call "%MVN_EXE%" clean install -DskipTests
if %errorlevel% neq 0 (
    echo [ERROR] Build failed.
    pause
    exit /b
)

echo.
echo [Step 2/2] Starting Application...
echo --------------------------------------------------------
echo Access URL: http://localhost:8080
echo.
call "%MVN_EXE%" spring-boot:run

pause
