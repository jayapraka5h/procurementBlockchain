$env:JAVA_HOME = "C:\Program Files\Java\jdk-25"
$env:Path = "$env:JAVA_HOME\bin;" + $env:Path
Write-Host "Setting JAVA_HOME to $env:JAVA_HOME"
Write-Host "Path updated."
& .\run.ps1
