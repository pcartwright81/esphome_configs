if (-not (Test-Path ".venv")) {
    uv venv
}
.venv\Scripts\activate
uv pip install esphome -U
uv pip install esphome-device-builder -U
esphome version
Start-Process chrome.exe http://localhost:6052/
esphome-device-builder .
pause