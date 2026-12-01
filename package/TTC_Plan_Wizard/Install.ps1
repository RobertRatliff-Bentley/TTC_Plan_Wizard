<#
TTC Plan Wizard - installer

Copies TTC_Plan_Wizard.py (plus its bundled libraries) to a per-user folder and
adds it to the Python Manager list (Utilities > Python) of MicroStation 2026 and
OpenRoads Designer 2025. No administrator rights are needed. Run Install.cmd, or:

    powershell -ExecutionPolicy Bypass -File Install.ps1 [-Uninstall]

-InstallDir and -PrefsRoot exist for testing against a copy of the preferences.
#>
[CmdletBinding()]
param(
    [switch]$Uninstall,
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA 'TTC_Plan_Wizard'),
    [string]$PrefsRoot = (Join-Path $env:LOCALAPPDATA 'Bentley')
)

$ErrorActionPreference = 'Stop'
$ScriptName = 'TTC_Plan_Wizard.py'
$ExtraFiles = @('TTC_Plan_Wizard.mvba', 'TTC_SignArt.dat')   # optional VBA edition
$LibDir = Join-Path $InstallDir 'lib'
$Variable = 'MS_USERADDEDPYTHONSCRIPTS'
$PythonRoot = 'C:\ProgramData\Bentley\PowerPlatformPython\python'

$Products = @(
    @{ Name = 'MicroStation 2026';        Folder = 'MicroStation';      Version = '26.*'; Process = 'microstation' },
    @{ Name = 'OpenRoads Designer 2025'; Folder = 'OpenRoadsDesigner'; Version = '25.*'; Process = 'OpenRoadsDesigner' }
)

$Target = Join-Path $InstallDir $ScriptName
$TargetEntry = $Target.Replace('\', '/')          # the products store paths with forward slashes
$EntryPattern = '^\s*' + [regex]::Escape($Variable) + '\s*([=>])\s*(.*?)\s*$'
$Utf8Bom = New-Object System.Text.UTF8Encoding($true)

function Test-OurEntry([string]$Line) {
    $match = [regex]::Match($Line, $EntryPattern)
    return $match.Success -and ($match.Groups[2].Value.Replace('\', '/') -ieq $TargetEntry)
}

function Get-PrefsFiles($Product) {
    $root = Join-Path $PrefsRoot $Product.Folder
    if (-not (Test-Path $root)) { return @() }
    return @(Get-ChildItem $root -Directory -Filter $Product.Version |
        ForEach-Object { Join-Path $_.FullName 'prefs\Personal.ucf' } |
        Where-Object { Test-Path $_ })
}

function Backup-Prefs([string]$Path) {
    $backup = "$Path.before-ttc-wizard"
    if (-not (Test-Path $backup)) { Copy-Item $Path $backup }
}

function Add-Entry([string]$Path) {
    $lines = [System.Collections.Generic.List[string]]([System.IO.File]::ReadAllLines($Path))
    foreach ($line in $lines) { if (Test-OurEntry $line) { return 'already listed' } }
    $last = -1
    for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match $EntryPattern) { $last = $i } }
    Backup-Prefs $Path
    if ($last -ge 0) {
        $lines.Insert($last + 1, "$Variable > $TargetEntry")      # append to the existing list
    } else {
        $lines.Add("$Variable = $TargetEntry")
    }
    [System.IO.File]::WriteAllLines($Path, $lines, $Utf8Bom)
    return 'added'
}

function Remove-Entry([string]$Path) {
    $lines = [System.IO.File]::ReadAllLines($Path)
    $kept = [System.Collections.Generic.List[string]]@($lines | Where-Object { -not (Test-OurEntry $_) })
    if ($kept.Count -eq $lines.Count) { return 'not listed' }
    # The list must still start with "=": promote the first remaining entry if needed.
    $first = -1
    $hasAssignment = $false
    for ($i = 0; $i -lt $kept.Count; $i++) {
        $match = [regex]::Match($kept[$i], $EntryPattern)
        if (-not $match.Success) { continue }
        if ($first -lt 0) { $first = $i }
        if ($match.Groups[1].Value -eq '=') { $hasAssignment = $true }
    }
    if ($first -ge 0 -and -not $hasAssignment) {
        $kept[$first] = [regex]::Replace($kept[$first], '^(\s*' + [regex]::Escape($Variable) + '\s*)>', '$1=')
    }
    Backup-Prefs $Path
    [System.IO.File]::WriteAllLines($Path, $kept, $Utf8Bom)
    return 'removed'
}

Write-Host ''
Write-Host 'TTC Plan Wizard (MUTCD / VA MUTCD - VWAPM)' -ForegroundColor Cyan
Write-Host ('  ' + $(if ($Uninstall) { 'Uninstalling' } else { 'Installing' }) + " for user $env:USERNAME")
Write-Host ''
$problems = 0

if (-not $Uninstall) {
    $source = Join-Path $PSScriptRoot $ScriptName
    if (-not (Test-Path $source)) {
        Write-Host "ERROR: $ScriptName was not found beside the installer." -ForegroundColor Red
        Write-Host '       Extract the whole zip to a folder first, then run Install.cmd.'
        exit 1
    }
    New-Item $InstallDir -ItemType Directory -Force | Out-Null
    foreach ($dir in $LibDir, (Join-Path $InstallDir '__pycache__')) {
        if (Test-Path $dir) { Remove-Item $dir -Recurse -Force }
    }
    Copy-Item $source $Target -Force
    Write-Host "Copied the tool to:  $Target"
    foreach ($name in $ExtraFiles) {
        $file = Join-Path $PSScriptRoot $name
        if (Test-Path $file) { Copy-Item $file (Join-Path $InstallDir $name) -Force }
    }
    $bundled = Join-Path $PSScriptRoot 'lib'
    if (Test-Path (Join-Path $bundled '_tkinter.pyd')) {
        Copy-Item $bundled $LibDir -Recurse -Force
        Write-Host "Copied the bundled libraries (tkinter, Tcl/Tk 8.6) to:  $LibDir"
    } else {
        Write-Host 'WARNING: the lib folder is not beside the installer.' -ForegroundColor Yellow
    }

    $python = Join-Path $PythonRoot 'python.exe'
    if (-not (Test-Path $python)) {
        $problems++
        Write-Host ''
        Write-Host 'WARNING: Bentley PowerPlatform Python was not found at' -ForegroundColor Yellow
        Write-Host "         $PythonRoot" -ForegroundColor Yellow
        Write-Host '         It is installed with MicroStation 2026 / OpenRoads Designer 2025.'
    } else {
        $ErrorActionPreference = 'Continue'     # python's stderr must not stop the script
        & $python -c 'import _tkinter, tkinter' 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-Host 'tkinter:  using the copy that ships with MicroStation / OpenRoads.'
        } else {
            Write-Host 'tkinter:  not in Bentley Python - the tool will use the bundled copy.'
        }
        # Load the tool exactly as MicroStation would (outside MicroStation it previews only) and open Tk.
        $check = "import sys; sys.argv=[sys.argv[1]]; sys.path.insert(0, sys.argv[0].rsplit('\\',1)[0]); " +
                 "import runpy; g=runpy.run_path(sys.argv[0], run_name='ttc_check'); import tkinter; " +
                 "r=tkinter.Tk(); r.withdraw(); r.destroy(); print(len(g['TEMPLATES']))"
        $count = & $python -c $check $Target 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "Self-test:  passed ($count templates, dialog library OK)." -ForegroundColor Green
        } else {
            $problems++
            Write-Host 'ERROR: the self-test failed (the tool or tkinter could not be loaded).' -ForegroundColor Red
        }
        foreach ($dir in Get-ChildItem $InstallDir -Recurse -Directory -Filter __pycache__) {
            Remove-Item $dir.FullName -Recurse -Force
        }
        $ErrorActionPreference = 'Stop'
    }
}

Write-Host ''
$registered = 0
foreach ($product in $Products) {
    $files = Get-PrefsFiles $product
    if ($files.Count -eq 0) {
        Write-Host ("  {0,-26} not found for this user (start the product once, then run this again)" -f $product.Name)
        continue
    }
    if (Get-Process -Name $product.Process -ErrorAction SilentlyContinue) {
        $problems++
        Write-Host ("  {0,-26} is RUNNING - skipped. Close it and run this again." -f $product.Name) -ForegroundColor Yellow
        continue
    }
    foreach ($file in $files) {
        try {
            $result = if ($Uninstall) { Remove-Entry $file } else { Add-Entry $file }
            Write-Host ("  {0,-26} Python Manager list: {1}" -f $product.Name, $result) -ForegroundColor Green
            if (-not $Uninstall) { $registered++ }
        } catch {
            $problems++
            Write-Host ("  {0,-26} could not update {1}: {2}" -f $product.Name, $file, $_.Exception.Message) -ForegroundColor Red
        }
    }
}

Write-Host ''
if ($Uninstall) {
    foreach ($name in @($ScriptName) + $ExtraFiles) {
        $file = Join-Path $InstallDir $name
        if (Test-Path $file) { Remove-Item $file -Force }
    }
    foreach ($dir in $LibDir, (Join-Path $InstallDir '__pycache__')) {
        if (Test-Path $dir) { Remove-Item $dir -Recurse -Force }
    }
    if ((Test-Path $InstallDir) -and -not (Get-ChildItem $InstallDir -Force)) { Remove-Item $InstallDir -Force }
    Write-Host "Removed the tool from:  $InstallDir"
} else {
    Write-Host 'To run the tool:'
    if ($registered -gt 0) {
        Write-Host '  Utilities > Python (Python Manager), choose TTC_Plan_Wizard, Run'
    }
    Write-Host '  or key in:  PYTHON LOAD "' -NoNewline
    Write-Host $TargetEntry -NoNewline
    Write-Host '"'
    $macro = Join-Path $InstallDir 'TTC_Plan_Wizard.mvba'
    if (Test-Path $macro) {
        Write-Host '  VBA edition:  VBA LOAD "' -NoNewline
        Write-Host $macro.Replace('\', '/') -NoNewline
        Write-Host '"   then  VBA RUN [TTC_Plan_Wizard]modMain.Main'
    }
}
Write-Host ''
if ($problems -gt 0) {
    Write-Host "Finished with $problems item(s) needing attention (see above)." -ForegroundColor Yellow
    exit 2
}
Write-Host 'Finished.' -ForegroundColor Green
exit 0

