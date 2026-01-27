$env:JAVA_HOME = "C:\Program Files\Java\jdk-25"
$env:Path = $env:JAVA_HOME + "\bin;" + $env:Path
$mvn = ".\apache-maven-3.9.6\bin\mvn.cmd"
Write-Host "Using Java at $env:JAVA_HOME"
Write-Host "Using Maven at $mvn"
& $mvn spring-boot:run "-Dspring-boot.run.arguments=--spring.datasource.url=jdbc:h2:mem:testdb --spring.datasource.driver-class-name=org.h2.Driver --spring.jpa.database-platform=org.hibernate.dialect.H2Dialect --spring.datasource.username=sa --spring.datasource.password="
