param([string]$tb)

if (-not $tb) {
    Write-Host "Usage: .\sim.ps1 <testbench_name_without_sv>" -ForegroundColor Yellow
    exit 1
}

# Grab every design .sv file in all subfolders (excluding testbenches)
$rtl = Get-ChildItem -Recurse -Filter *.sv | Where-Object { $_.Name -notlike "tb_*" } | ForEach-Object { $_.FullName }

# Find the requested testbench file anywhere in the repo
$tbFile = Get-ChildItem -Recurse -Filter "$tb.sv" | Select-Object -First 1 -ExpandProperty FullName

if (-not $tbFile) {
    Write-Host "Error: Could not find $tb.sv" -ForegroundColor Red
    exit 1
}

iverilog -g2012 -o sim.vvp $tbFile $rtl
if ($LASTEXITCODE -eq 0) {
    vvp sim.vvp
}