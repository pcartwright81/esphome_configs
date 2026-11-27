if (-not (Test-Path ".venv")) {
    if (Get-Command uv -ErrorAction SilentlyContinue) {
        uv venv
    } else {
        python -m venv .venv
    }
}

.venv\Scripts\activate

# Install/Update ESPHome if not installed
if (-not (Test-Path ".venv\Scripts\esphome.exe")) {
    Write-Host "Installing ESPHome..." -ForegroundColor Yellow
    if (Get-Command uv -ErrorAction SilentlyContinue) {
        uv pip install esphome
    } else {
        pip install esphome
    }
}

$yamlFiles = Get-ChildItem -Path . -Filter *.yaml -File | Where-Object { $_.Name -notlike "secret*" }

$failedCount = 0

foreach ($file in $yamlFiles) {
    Write-Host "--------------------------------------------------" -ForegroundColor Gray
    Write-Host "Checking $($file.Name)..." -ForegroundColor Cyan
    esphome config $file.FullName
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Failed to validate $($file.Name)" -ForegroundColor Red
        $failedCount++
    }
    else {
        Write-Host "Successfully validated $($file.Name)" -ForegroundColor Green
    }
}

Write-Host "--------------------------------------------------" -ForegroundColor Gray
if ($failedCount -gt 0) {
    Write-Host "Completed: $failedCount configuration(s) failed validation." -ForegroundColor Red
    exit 1
}
else {
    Write-Host "Completed: All configurations are valid!" -ForegroundColor Green
    exit 0
}
