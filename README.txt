========================================================================
                         OFFICE TOOL (v1.0.0)
             Offline Microsoft Office Deployment Utility
                    by github.com/aakashkumar97
========================================================================

OVERVIEW
--------
Office Tool is a modern, Windows 11 style PowerShell GUI front-end for
Microsoft's official Office Deployment Tool (ODT). It lets you download
Office installation files once into a shared local cache (Office\Data)
and install specific Office editions and apps completely offline.

KEY FEATURES
------------
- Windows 11 Fluent GUI with custom 4-square vector logo
- Shared Office\Data cache for Office 2021, 2024, and Microsoft 365
- Strictly offline installation (AllowCdnFallback="FALSE" + auto version)
- Smart Update Check against Microsoft's official release channel
- File Integrity Verification (0-byte & MSCF CAB header checks)
- Clean Re-download prompt if local cache is corrupted or ODT fails
- Individual app selection (Word, Excel, PowerPoint checked by default)
- Online-only "Activate" button (runs: winget upgrade)
- Non-blocking background execution with logs saved in Logs\

SUPPORTED EDITIONS
------------------
1. Office Home and Student 2021
2. Office Home and Business 2021
3. Office Professional Plus 2021
4. Office Home 2024
5. Office Home and Business 2024
6. Office Professional Plus 2024
7. Microsoft 365
8. Microsoft 365 Apps Basic
9. Microsoft 365 (Family & Personal)

REQUIREMENTS
------------
- Windows 10 / 11 (64-bit)
- Windows PowerShell 5.1
- Official Microsoft Office Deployment Tool (setup.exe):
  https://www.microsoft.com/en-us/download/details.aspx?id=49117
- Internet connection (only for downloading, updating, and winget)

FOLDER STRUCTURE
----------------
OfficeTool\
  setup.exe        (Official Microsoft ODT)
  Office\Data\     (Shared offline cache, created automatically)
  Logs\            (Execution logs, created automatically)

HOW TO USE
----------
1. Download the official Office Deployment Tool from Microsoft:
   https://www.microsoft.com/en-us/download/details.aspx?id=49117
   Extract setup.exe and place it in the main OfficeTool folder.
2. Run the PowerShell script.
3. Click "Download offline files" while online to create Office\Data.
4. Choose your Office edition, check the apps you want, and click
   "Install selected apps" (works completely offline).
5. Use "Update / Verify files" to check for updates or scan for
   corrupted files.

DISCLAIMER
----------
This utility is a deployment front-end for Microsoft's official ODT.
Ensure you have a valid Microsoft Office license for activation.

Created by: github.com/aakashkumar97
========================================================================