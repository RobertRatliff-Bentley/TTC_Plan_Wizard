# TTC Plan Wizard

Temporary Traffic Control plan wizard for **MicroStation 2026 / OpenRoads Designer 2025**, using the
**MUTCD 11th Edition (Part 6)** and the **Virginia MUTCD / VDOT Work Area Protection Manual (VWAPM)**.

Created by Robert Ratliff.

- Every VWAPM figure (TTC-1.0 … TTC-75.0) and MUTCD Typical Application (TA-1 … TA-54)
- Parametric spacing, tapers, buffers and device spacing from speed, lane width and facility
- Live preview, then the plan follows the cursor until you click to place it
- Notes, legend, sign table and a `TCP Sign` item type (number, size, total square inches) on every sign
- Python edition (`TTC_Plan_Wizard.py`) plus a pure-VBA edition (`TTC_Plan_Wizard.mvba` + `TTC_SignArt.dat`)

## Install

1. Download `TTC_Plan_Wizard_<date>.zip` from [Releases](../../releases/latest).
2. Close MicroStation / OpenRoads, extract the zip, and run `Install.cmd` (no admin rights needed).
3. In MicroStation: **Utilities > Python > TTC_Plan_Wizard > Run**.

The zip includes every library the script needs. It uses only the Python standard library, tkinter and
the MicroStation Python API; a tkinter + Tcl/Tk 8.6 runtime for Bentley Python 3.12 is bundled in `lib\`
and used only when the built-in tkinter is missing. See
[`package/TTC_Plan_Wizard/README.txt`](package/TTC_Plan_Wizard/README.txt) and
[`THIRD_PARTY_NOTICES.txt`](package/TTC_Plan_Wizard/THIRD_PARTY_NOTICES.txt).

## Build the release zip

```powershell
powershell -ExecutionPolicy Bypass -File tools\Build-Package.ps1
```

This copies the tkinter / Tcl/Tk runtime from `C:\ProgramData\Bentley\PowerPlatformPython\python`
into `package\TTC_Plan_Wizard\lib` (not stored in git) and writes `dist\TTC_Plan_Wizard_<date>.zip`.

> Output is a drafting aid. Plans must be checked against the current VWAPM / MUTCD and sealed/approved
> per agency requirements.
