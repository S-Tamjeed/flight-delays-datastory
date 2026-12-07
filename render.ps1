# Render the website.
# Works around Windows' path-length limit: if this folder's path is very long, Quarto's
# cache fails ("unable to open database file"). This script copies the project to a
# short temporary folder, renders there, and copies docs/ and _freeze/ back.
# On a normal short path (e.g. C:\projects\flights) you can just run:  quarto render

$ErrorActionPreference = "Stop"
$proj  = $PSScriptRoot
$build = Join-Path $env:TEMP "qbuild"
$env:QUARTO_R = "C:\Program Files\R\R-4.5.1\bin"

robocopy $proj $build /MIR /XD docs .quarto .claude .git /NFL /NDL /NJH /NJS | Out-Null
Push-Location $build
try { & "C:\Program Files\Quarto\bin\quarto.exe" render } finally { Pop-Location }
robocopy "$build\docs" "$proj\docs" /MIR /NFL /NDL /NJH /NJS | Out-Null
robocopy "$build\_freeze" "$proj\_freeze" /MIR /NFL /NDL /NJH /NJS | Out-Null
# GitHub Pages: serve docs/ as plain files (no Jekyll processing)
New-Item -ItemType File -Force (Join-Path $proj "docs\.nojekyll") | Out-Null
Write-Host "Done: open docs\index.html"
