@echo off
echo Starting Sanctuary Keys 88 v6.0.1 for Focusrite Scarlett 2i2 (64-Sample WASAPI Exclusive)...
echo Tip: Set Focusrite Driver 4.150.0 to 48000 Hz / 64 samples and close other audio apps first.
if not exist node_modules (
  echo Installing dependencies first...
  call npm install --no-fund --no-audit
)
call npx electron . --exclusive-audio --buffer-size=64
