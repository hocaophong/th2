#!/usr/bin/env pwsh
# Run Flutter on Chrome using fixed hostname and port
Set-Location -Path $PSScriptRoot\..\
flutter pub get
flutter run -d chrome --web-hostname 127.0.0.1 --web-port 5000 $args
