<#
Builds dist\TTC_Plan_Wizard_<date>.zip. The bundled tkinter / Tcl/Tk runtime (package\...\lib)
is not kept in git; it is copied from the Bentley PowerPlatform Python on this machine.
#>
param([string]$PythonRoot = 'C:\ProgramData\Bentley\PowerPlatformPython\python')
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot
$pkg = Join-Path $repo 'package\TTC_Plan_Wizard'
$lib = Join-Path $pkg 'lib'
$keep = 'LICENSE-Python.txt', 'LICENSE-TclTk.txt'
Get-ChildItem $lib -Force -ErrorAction SilentlyContinue | Where-Object { $keep -notcontains $_.Name } | Remove-Item -Recurse -Force
New-Item $lib -ItemType Directory -Force | Out-Null
Copy-Item (Join-Path $PythonRoot 'Lib\site-packages\tkinter') (Join-Path $lib 'tkinter') -Recurse
foreach ($f in '_tkinter.pyd', 'tcl86t.dll', 'tk86t.dll', 'zlib1.dll') { Copy-Item (Join-Path $PythonRoot $f) $lib }
Copy-Item (Join-Path $PythonRoot 'tcl') (Join-Path $lib 'tcl') -Recurse
Get-ChildItem (Join-Path $lib 'tcl') -File | Remove-Item
Remove-Item (Join-Path $lib 'tcl\nmake') -Recurse -Force -ErrorAction SilentlyContinue
Get-ChildItem $pkg -Recurse -Directory -Filter __pycache__ | Remove-Item -Recurse -Force
if (-not (Test-Path (Join-Path $lib 'LICENSE-Python.txt'))) { Copy-Item (Join-Path $PythonRoot 'LICENSE.txt') (Join-Path $lib 'LICENSE-Python.txt') }
$dist = Join-Path $repo 'dist'
New-Item $dist -ItemType Directory -Force | Out-Null
$zip = Join-Path $dist ('TTC_Plan_Wizard_{0:yyyy-MM-dd}.zip' -f (Get-Date))
if (Test-Path $zip) { Remove-Item $zip }
Compress-Archive -Path $pkg -DestinationPath $zip
Write-Host "Built $zip"