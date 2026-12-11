$ErrorActionPreference = 'Stop'

# 用 src/molecule-template.html + Three.js r128 生成单文件离线网页
$root     = $PSScriptRoot
if (-not $root) { $root = (Get-Location).Path }
$template = Join-Path $root 'src\molecule-template.html'
$cacheDir = Join-Path $root '.cache'
$lib      = Join-Path $cacheDir 'three.r128.min.js'
$out      = Join-Path $root '分子球棍模型.html'

if (-not (Test-Path $cacheDir)) { New-Item -ItemType Directory -Path $cacheDir | Out-Null }
if (-not (Test-Path $lib)) {
    Write-Host 'Downloading three.js r128 ...'
    Invoke-WebRequest -Uri 'https://unpkg.com/three@0.128.0/build/three.min.js' -OutFile $lib
}

$html = [System.IO.File]::ReadAllText($template, [System.Text.Encoding]::UTF8)
$js   = [System.IO.File]::ReadAllText($lib, [System.Text.Encoding]::UTF8)
if (-not $html.Contains('/*__THREE_JS__*/')) { throw 'Placeholder /*__THREE_JS__*/ not found in template.' }

$html = $html.Replace('/*__THREE_JS__*/', $js)
[System.IO.File]::WriteAllText($out, $html, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Built: $out"
