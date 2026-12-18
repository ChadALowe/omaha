@echo off
rem Serves the game locally (needed so the browser can load your Aseprite PNGs into WebGL).
cd /d "%~dp0"
start "" http://localhost:8044/
python -m http.server 8044
