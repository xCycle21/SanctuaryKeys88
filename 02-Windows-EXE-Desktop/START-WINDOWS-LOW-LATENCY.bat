@echo off
echo Starting Sanctuary Keys 88 v6.0.7 in Zero-Jitter 128-Sample Mode (~2.7ms @ 48kHz)...
if not exist node_modules (
  echo Installing dependencies first...
  call npm install --no-fund --no-audit
)
call npm start
