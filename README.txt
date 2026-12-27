========================================================================
                         OFFICE TOOL (v1.0.0)
               by aakashkumar97 (github.com/aakashkumar97)
========================================================================

Office Tool is a modern, Windows 11 Fluent-style PowerShell deployment
utility designed to download, verify, manage, and install Microsoft
Office offline using the official Microsoft Office Deployment Tool (ODT).

------------------------------------------------------------------------
FEATURES
------------------------------------------------------------------------
- Modern Windows 11 Fluent GUI: Clean mica-inspired background, rounded
  buttons, custom 4-square MS-style vector logo, and no-scroll layout.
- Offline-First Installation: Uses AllowCdnFallback="FALSE" and
  auto-detects the local version inside Office\Data so installations
  strictly use local cached files without re-downloading.
- Shared Caching Architecture: Office 2021, Office 2024, and Microsoft
  365 editions share the same Current channel Office\Data folder.
- Live Download Progress: Tracks real-time downloaded size (MB/GB) and
  approximate progress during offline cache downloads.
- Smart Update & Integrity Verification:
    * Checks your local build against Microsoft's release API.
    * Scans local .cab and .dat files for 0-byte corruption and MSCF
      CAB header integrity when already up to date.
    * Prompts for repair or a Clean Re-download (clearing Office\Data)
      if files are corrupted or if ODT fails.
- Individual App Selection: Choose only the apps you want to install
  (Word, Excel, and PowerPoint are checked by default).
- Integrated Activation Shortcut: Online-aware Activate button that
  launches "winget upgrade" in a new PowerShell window.
- Non-Blocking UI: Runs ODT in the background with live status updates
  and detailed timestamped logs in the Logs folder.

------------------------------------------------------------------------
SUPPORTED EDITIONS
------------------------------------------------------------------------
- Office Home and Student 2021
- Office Home and Business 2021
- Office Professional Plus 2021
- Office Home 2024
- Office Home and Business 2024
- Office Professional Plus 2024
- Microsoft 365
- Microsoft 365 Apps Basic
- Microsoft 365 (Family & Personal)

------------------------------------------------------------------------
REQUIREMENTS
------------------------------------------------------------------------
- Windows 10 or Windows 11 (64-bit)
- Windows PowerShell 5.1
- Official Microsoft Office Deployment Tool (setup.exe)
  Download: https://www.microsoft.com/en-us/download/details.aspx?id=49117
- Internet connection (only required for initial download, updates,
  and the Activate/winget action)

------------------------------------------------------------------------
FOLDER STRUCTURE
------------------------------------------------------------------------
OfficeTool/
  |-- launcher.cmd         (Double-click to launch Office Tool)
  |-- setup.exe            (Official Microsoft ODT executable)
  |-- Luncher/
  |     |-- installer.ps1  (Main PowerShell GUI script)
  |-- Office/
  |     |-- Data/          (Auto-created by ODT during download)
  |-- Logs/                (Auto-created for ODT execution logs)

------------------------------------------------------------------------
HOW TO USE
------------------------------------------------------------------------
1. Download Official ODT:
   Download the Office Deployment Tool from Microsoft:
   https://www.microsoft.com/en-us/download/details.aspx?id=49117
   Extract setup.exe and place it in the root OfficeTool folder.

2. Run the Tool:
   Double-click "launcher.cmd" in the root OfficeTool folder.

3. Download Offline Files (Online):
   Select any Office edition and click "Download offline files".
   This downloads the shared Current channel cache into Office\Data.

4. Install Selected Apps (Offline or Online):
   Choose the desired Office Edition, check only the Apps you want to
   install, and click "Install selected apps".

5. Update / Verify Files (Online):
   Click "Update / Verify files" to check for a newer Office build and
   verify local .cab / .dat file integrity.

------------------------------------------------------------------------
LICENSE & ATTRIBUTION
------------------------------------------------------------------------
Tool Author: github.com/aakashkumar97
Note: This tool is a front-end wrapper for Microsoft's official Office
Deployment Tool (setup.exe). A valid Microsoft Office license is
required to activate installed products.
