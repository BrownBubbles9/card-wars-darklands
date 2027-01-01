param(
    [string]$Source = (Join-Path $PSScriptRoot '..\..\dark\Тёмные Земли\Темные земли, итоговые файлы')
)

$ErrorActionPreference = 'Stop'
$target = Join-Path (Split-Path $PSScriptRoot -Parent) 'assets\darklands'
$folders = @{
    'Земли закругленные' = 'lands'
    'Карты Барьера - закругленные' = 'barriers'
    'Карты Проклятий - закругленные' = 'curses'
    'карты существ и темных повелителей с планшетами - закругленные' = 'creatures'
    'Рубашки  -закругленные' = 'backs'
}

foreach ($folder in $folders.Keys) {
    $from = Join-Path $Source $folder
    if (-not (Test-Path -LiteralPath $from -PathType Container)) {
        throw "DarkLands asset folder not found: $from"
    }
}
$board = Join-Path $Source 'Планшет.png'
if (-not (Test-Path -LiteralPath $board -PathType Leaf)) {
    throw "DarkLands board image not found: $board"
}

foreach ($folder in $folders.Keys) {
    $destination = Join-Path $target $folders[$folder]
    New-Item -ItemType Directory -Force -Path $destination | Out-Null
    Get-ChildItem -LiteralPath (Join-Path $Source $folder) -File -Filter '*.png' |
        Copy-Item -Destination $destination -Force
}
$destination = Join-Path $target 'board'
New-Item -ItemType Directory -Force -Path $destination | Out-Null
Copy-Item -LiteralPath $board -Destination $destination -Force
Write-Output "DarkLands assets copied to $target. Open the project in Godot to import them."
