# Office Tool

**Office Tool** is a modern, Windows 11 Fluent-style PowerShell deployment utility designed to download, verify, manage, and install Microsoft Office offline using the official Microsoft **Office Deployment Tool (ODT)**.

*Created by [aakashkumar97](https://github.com/aakashkumar97)*

---

## Features

* **Modern Windows 11 Fluent GUI:** Clean mica-inspired background, rounded buttons, custom 4-square MS-style vector logo, and a responsive no-scroll layout.
* **Offline-First Installation:** Uses `AllowCdnFallback="FALSE"` and auto-detects the local version inside `Office\Data` so installations strictly use local cached files without downloading from the internet.
* **Shared Caching Architecture:** Office 2021, Office 2024, and Microsoft 365 editions share the same `Current` channel `Office\Data` folder to save disk space.
* **Smart Update & Integrity Verification:**
  * Checks your local Office build against Microsoft's official release API before downloading.
  * If already up to date, scans local `.cab` and `.dat` files for **0-byte corruption** and **MSCF CAB header integrity**.
  * Prompts for repair or a **Clean Re-download** (clearing `Office\Data`) if files are corrupted or if ODT fails.
* **Individual App Selection:** Select only the apps you want to install (`Word`, `Excel`, and `PowerPoint` are checked by default).
* **Integrated Activation Shortcut:** Online-aware **Activate** button that launches `winget upgrade` in a new PowerShell window.
* **Non-Blocking UI:** Runs ODT in the background using a timer with live status updates and detailed logs saved in the `Logs` folder.

---

## Supported Editions

* Office Home and Student 2021
* Office Home and Business 2021
* Office Professional Plus 2021
* Office Home 2024
* Office Home and Business 2024
* Office Professional Plus 2024
* Microsoft 365
* Microsoft 365 Apps Basic
* Microsoft 365 (Family & Personal)

---

## Requirements

* Windows 10 or Windows 11 (64-bit)
* Windows PowerShell 5.1
* Official Microsoft **Office Deployment Tool (`setup.exe`)** — [Download from Microsoft](https://www.microsoft.com/en-us/download/details.aspx?id=49117)
* Internet connection (only required for the initial download, updates, and the Activate/winget action)

---

## Folder Structure

Place your files in the following layout:

```text
OfficeTool/
├── launcher.cmd           # Double-click to launch Office Tool
├── setup.exe              # Official Microsoft ODT executable
├── Luncher/
│   └── installer.ps1      # Main PowerShell GUI script
├── Office/
│   └── Data/              # Auto-created by ODT during download
└── Logs/                  # Auto-created for ODT execution logs
```

---

## How to Use

1. **Download Official ODT:** Download the Office Deployment Tool from the [Official Microsoft Download Center](https://www.microsoft.com/en-us/download/details.aspx?id=49117), extract `setup.exe`, and place it in the root `OfficeTool` folder.
2. **Run the Tool:** Double-click launcher.cmd in the root OfficeTool folder to start the utility.
3. **Download Offline Files (Online):**
   * Select any Office edition and click **Download offline files**.
   * This downloads the full shared `Current` channel cache into `Office\Data`.
4. **Install Selected Apps (Offline or Online):**
   * Choose the desired **Office Edition**.
   * Check only the **Apps** you want to install on the target PC.
   * Click **Install selected apps**.
5. **Update / Verify Files (Online):**
   * Click **Update / Verify files** to check for a newer Office build and verify local `.cab`/`.dat` file integrity.

---

## License & Attribution

* **Tool Author:** `github.com/aakashkumar97`
* **Note:** This tool is a front-end wrapper for Microsoft's official Office Deployment Tool (`setup.exe`). A valid Microsoft Office license is required to activate installed products.
