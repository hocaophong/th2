@echo off
REM Run Flutter on Chrome using fixed hostname and port
pushd %~dp0\..
flutter pub get
flutter run -d chrome --web-hostname 127.0.0.1 --web-port 5000 %*
popd
