$javaPath = "C:\Program Files\Java\jdk-25\bin"
$env:Path = $javaPath + ";" + $env:Path
Write-Host "Added $javaPath to Path"
& java -version
if ($LASTEXITCODE -eq 0) {
    Write-Host "Java found. Running script..."
    & .\run.ps1
} else {
    Write-Error "Java still not found or executable."
}
