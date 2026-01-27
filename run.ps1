# Smart Vehicle Procurement System - Auto Starter
$ErrorActionPreference = 'Stop'
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "  Smart Vehicle Procurement System - Auto Starter" -ForegroundColor Cyan
Write-Host "========================================================" -ForegroundColor Cyan

# 1. Setup Java
$javaExe = "java"
try {
    $ver = & $javaExe -version 2>&1
    if ($LASTEXITCODE -ne 0) { throw "Java not in PATH" }
} catch {
    Write-Host "[INFO] Java not in PATH. Checking common locations..." -ForegroundColor Yellow
    $commonPaths = @(
        "C:\Program Files\Java\jdk-17\bin\java.exe",
        "C:\Program Files\Java\jdk-17.0.1\bin\java.exe",
        "C:\Program Files\Java\jdk-11\bin\java.exe"
    )
    
    $found = $false
    foreach ($path in $commonPaths) {
        if (Test-Path $path) {
            $javaExe = $path
            $found = $true
            Write-Host "[INFO] Found Java at: $path" -ForegroundColor Green
            break
        }
    }
    
    if (-not $found) {
        Write-Error "Java 17 not found. Please install it manually."
        exit 1
    }
}

# 2. Setup Maven (Portable)
$mvnVersion = "3.9.6"
$mvnDir = Join-Path $PSScriptRoot "apache-maven-$mvnVersion"
$mvnExe = "mvn"

try {
    $ver = & $mvnExe -version 2>&1
    if ($LASTEXITCODE -ne 0) { throw "Maven not in PATH" }
} catch {
    if (-not (Test-Path $mvnDir)) {
        Write-Host "[INFO] Maven not found. Downloading Maven $mvnVersion..." -ForegroundColor Yellow
        # Use archive.apache.org for stability
        $url = "https://archive.apache.org/dist/maven/maven-3/$mvnVersion/binaries/apache-maven-$mvnVersion-bin.zip"
        $zipFile = "maven.zip"
        
        # TLS 1.2 Fix
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        
        try {
            Invoke-WebRequest -Uri $url -OutFile $zipFile
        } catch {
            Write-Host "[INFO] PowerShell download failed. Trying Curl..." -ForegroundColor Yellow
            if (Get-Command curl -ErrorAction SilentlyContinue) {
                curl.exe -L -o $zipFile $url
            } else {
                throw "Failed to download Maven. Check internet connection."
            }
        }
        
        Write-Host "[INFO] Extracting Maven..." -ForegroundColor Cyan
        Expand-Archive -Path $zipFile -DestinationPath $PSScriptRoot -Force
        Remove-Item $zipFile
    }
    
    $mvnBin = Join-Path $mvnDir "bin\mvn.cmd"
    if (Test-Path $mvnBin) {
        $mvnExe = $mvnBin
    } else {
        Write-Error "Maven extraction failed."
        exit 1
    }
}

Write-Host "Using Java: $javaExe" -ForegroundColor Gray
Write-Host "Using Maven: $mvnExe" -ForegroundColor Gray

# Setup JAVA_HOME environment variable for Maven if using explicit path
if ($javaExe -ne "java") {
    $env:JAVA_HOME = ($javaExe | Split-Path | Split-Path)
}

Write-Host "`n[Step 1/2] Installing Dependencies..." -ForegroundColor Green
& $mvnExe clean install -DskipTests
if ($LASTEXITCODE -ne 0) {
    Write-Error "Build failed."
    exit 1
}

Write-Host "`n[Step 2/2] Starting Application..." -ForegroundColor Green
Write-Host "Access URL: http://localhost:8080" -ForegroundColor Cyan
Write-Host "NOTE: Using In-Memory Database (H2) for testing..." -ForegroundColor Cyan
& $mvnExe spring-boot:run "-Dspring-boot.run.arguments=--spring.datasource.url=jdbc:h2:mem:testdb --spring.datasource.driver-class-name=org.h2.Driver --spring.jpa.database-platform=org.hibernate.dialect.H2Dialect --spring.datasource.username=sa --spring.datasource.password="
