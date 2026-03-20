[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$url = 'https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.8%2B7/OpenJDK17U-jdk_x64_windows_hotspot_17.0.8_7.zip'
$output = 'jdk17.zip'

if (-not (Test-Path $output)) {
    Invoke-WebRequest -Uri $url -OutFile $output
}

