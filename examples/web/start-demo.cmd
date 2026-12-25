@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0\..\.."

if not exist "KugouCore.exe" (
  echo 正在编译 KugouCore.exe ...
  powershell -NoProfile -ExecutionPolicy Bypass -File "build.ps1"
  if errorlevel 1 (
    echo 编译失败，请检查 .NET Framework 4.x 是否可用。
    pause
    exit /b 1
  )
)

echo 启动 KugouCore HTTP 服务 http://127.0.0.1:8765 ...
start "" "%~dp0..\..\KugouCore.exe" server --port 8765
timeout /t 1 /nobreak >nul
start "" "%~dp0index.html"
exit /b 0