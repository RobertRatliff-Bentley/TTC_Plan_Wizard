TTC Plan Wizard - MUTCD / VA MUTCD (VWAPM) Temporary Traffic Control plans
==========================================================================

Created by Robert Ratliff

A "New Plan From Template" wizard for MicroStation 2026 / OpenRoads Designer 2025.
Pick a VWAPM TTC figure (TTC-1.0 ... TTC-75.0) or a MUTCD 11th Ed. Typical
Application (TA-1 ... TA-54), set speed / lane width / facility, preview it, then
place it: the plan follows the cursor until you click to drop it. Each plan has
notes, a legend, a sign table, and a "TCP Sign" item type on every sign (number,
size, total square inches).

INSTALL (no administrator rights needed)
  1. Close MicroStation and OpenRoads Designer.
  2. Extract the whole zip to a folder.
  3. Double-click Install.cmd.

  The tool is copied to %LOCALAPPDATA%\TTC_Plan_Wizard and added to the Python
  Manager list. Personal.ucf is backed up once as Personal.ucf.before-ttc-wizard.

RUN
  Utilities > Python (Python Manager) > TTC_Plan_Wizard > Run
  or key in:  PYTHON LOAD "%LOCALAPPDATA%/TTC_Plan_Wizard/TTC_Plan_Wizard.py"

  VBA edition (no Python needed):
    VBA LOAD "%LOCALAPPDATA%/TTC_Plan_Wizard/TTC_Plan_Wizard.mvba"
    VBA RUN [TTC_Plan_Wizard]modMain.Main
  Keep TTC_SignArt.dat beside the .mvba.

INCLUDED LIBRARIES
  The script uses only the Python standard library, tkinter, and the MicroStation
  Python API. The lib folder bundles tkinter + Tcl/Tk 8.6 for Bentley Python 3.12;
  it is used only if the built-in tkinter is missing. See THIRD_PARTY_NOTICES.txt.

UNINSTALL
  Double-click Uninstall.cmd.

The installer exits with code 2 if anything needs attention (for example a product
was running and was skipped).

DISCLAIMER: Output is a drafting aid. Plans must be checked against the current
VWAPM / MUTCD and sealed/approved per agency requirements.