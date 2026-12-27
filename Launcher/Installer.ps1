# Office Tool - Windows 11 Style Deployment Front-End
# by aakashkumar97
# Requires Windows PowerShell 5.1 and official Microsoft ODT (setup.exe)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$AppVersion = "v1.0.0"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$Setup = Join-Path $Root "setup.exe"
$LogDir = Join-Path $Root "Logs"
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null

$Products = [ordered]@{
    "Office Home and Student 2021" = @{
        Id = "HomeStudent2021Retail"; Channel = "Current"
        Apps = @("Word","Excel","PowerPoint","OneDrive","OneNote")
    }
    "Office Home and Business 2021" = @{
        Id = "HomeBusiness2021Retail"; Channel = "Current"
        Apps = @("Word","Excel","PowerPoint","Outlook","OneDrive","OneNote")
    }
    "Office Professional Plus 2021" = @{
        Id = "ProPlus2021Retail"; Channel = "Current"
        Apps = @("Word","Excel","PowerPoint","Outlook","OneDrive","OneNote","Access","Publisher")
    }
    "Office Home 2024" = @{
        Id = "Home2024Retail"; Channel = "Current"
        Apps = @("Word","Excel","PowerPoint","OneDrive","OneNote")
    }
    "Office Home and Business 2024" = @{
        Id = "HomeBusiness2024Retail"; Channel = "Current"
        Apps = @("Word","Excel","PowerPoint","Outlook","OneDrive","OneNote")
    }
    "Office Professional Plus 2024" = @{
        Id = "ProPlus2024Retail"; Channel = "Current"
        Apps = @("Word","Excel","PowerPoint","Outlook","OneDrive","OneNote","Access","Publisher")
    }
    "Microsoft 365" = @{
        Id = "O365EduCloudRetail"; Channel = "Current"
        Apps = @("Word","Excel","PowerPoint","OneDrive","OneNote")
    }
    "Microsoft 365 Apps Basic" = @{
        Id = "O365AppsBasicRetail"; Channel = "Current"
        Apps = @("Word","Excel","PowerPoint","OneDrive","OneNote")
    }
    "Microsoft 365 (Family & Personal)" = @{
        Id = "O365HomePremRetail"; Channel = "Current"
        Apps = @("Word","Excel","PowerPoint","Outlook","OneDrive","OneNote","Access","Publisher")
    }
}

# --- Windows 11 Fluent Color Palette ---
$BgMica       = [System.Drawing.Color]::FromArgb(243, 243, 243)
$CardBg       = [System.Drawing.Color]::White
$AccentBlue   = [System.Drawing.Color]::FromArgb(0, 103, 192)
$AccentHover  = [System.Drawing.Color]::FromArgb(25, 117, 197)
$SecondaryBg  = [System.Drawing.Color]::FromArgb(249, 249, 249)
$BorderColor  = [System.Drawing.Color]::FromArgb(229, 229, 229)
$TextPrimary  = [System.Drawing.Color]::FromArgb(26, 26, 26)
$TextMuted    = [System.Drawing.Color]::FromArgb(96, 96, 96)

$FontRegular  = New-Object System.Drawing.Font("Segoe UI", 9.5)
$FontSemibold = New-Object System.Drawing.Font("Segoe UI Semibold", 10)
$FontTitle    = New-Object System.Drawing.Font("Segoe UI Semibold", 19)
$FontSmall    = New-Object System.Drawing.Font("Segoe UI", 8.5)

# --- Custom 4-Square Microsoft-Style Logo (Red, Green, Blue, Yellow) ---
function New-OfficeStyleBitmap($size = 48) {
    $bmp = New-Object System.Drawing.Bitmap($size, $size)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.Clear([System.Drawing.Color]::Transparent)

    $red    = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(242, 80, 34))   # Top-Left Red
    $green  = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(127, 186, 0))   # Top-Right Green
    $blue   = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(0, 164, 239))   # Bottom-Left Blue
    $yellow = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 185, 0))   # Bottom-Right Yellow

    $pad = [float]($size * 0.08)
    $gap = [float]($size * 0.08)
    $sq  = [float](($size - ($pad * 2) - $gap) / 2)

    $g.FillRectangle($red, $pad, $pad, $sq, $sq)
    $g.FillRectangle($green, ($pad + $sq + $gap), $pad, $sq, $sq)
    $g.FillRectangle($blue, $pad, ($pad + $sq + $gap), $sq, $sq)
    $g.FillRectangle($yellow, ($pad + $sq + $gap), ($pad + $sq + $gap), $sq, $sq)

    $red.Dispose(); $green.Dispose(); $blue.Dispose(); $yellow.Dispose()
    $g.Dispose()
    return $bmp
}

# Helper for Rounded Corners (Win 11 feel)
function Set-RoundedRegion($control, $radius = 8) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $rect = New-Object System.Drawing.Rectangle(0, 0, $control.Width, $control.Height)
    $d = $radius * 2
    $path.AddArc($rect.X, $rect.Y, $d, $d, 180, 90)
    $path.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
    $path.AddArc($rect.Right - $d, $rect.Bottom - $d, $d, $d, 0, 90)
    $path.AddArc($rect.X, $rect.Bottom - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    $control.Region = New-Object System.Drawing.Region($path)
}

function New-Label($text, $x, $y, $w, $h, $font=$FontRegular, $color=$TextPrimary) {
    $c = New-Object System.Windows.Forms.Label
    $c.Text = $text; $c.Location = New-Object System.Drawing.Point($x,$y)
    $c.Size = New-Object System.Drawing.Size($w,$h); $c.Font = $font
    $c.ForeColor = $color; $c.BackColor = [System.Drawing.Color]::Transparent
    return $c
}

function New-Win11Button($text, $x, $y, $w, $h, $primary=$false) {
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $text; $b.Location = New-Object System.Drawing.Point($x,$y)
    $b.Size = New-Object System.Drawing.Size($w,$h)
    $b.Font = $FontSemibold; $b.FlatStyle = "Flat"
    $b.Cursor = "Hand"
    if ($primary) {
        $b.BackColor = $AccentBlue; $b.ForeColor = [System.Drawing.Color]::White
        $b.FlatAppearance.BorderSize = 0
        $b.FlatAppearance.MouseOverBackColor = $AccentHover
    } else {
        $b.BackColor = $SecondaryBg; $b.ForeColor = $TextPrimary
        $b.FlatAppearance.BorderSize = 1
        $b.FlatAppearance.BorderColor = $BorderColor
        $b.FlatAppearance.MouseOverBackColor = [System.Drawing.Color]::FromArgb(238, 238, 238)
    }
    Set-RoundedRegion $b 6
    return $b
}

function New-Card($x, $y, $w, $h) {
    $p = New-Object System.Windows.Forms.Panel
    $p.Location = New-Object System.Drawing.Point($x,$y)
    $p.Size = New-Object System.Drawing.Size($w,$h)
    $p.BackColor = $CardBg
    $p.Add_Paint({
        param($sender, $e)
        $pen = New-Object System.Drawing.Pen($BorderColor, 1)
        $e.Graphics.DrawRectangle($pen, 0, 0, $sender.Width - 1, $sender.Height - 1)
        $pen.Dispose()
    })
    return $p
}

function Write-Config([string]$productName, [bool]$forDownload, [string[]]$selectedApps) {
    $p = $Products[$productName]
    # SourcePath is Root so ODT naturally creates/uses Root\Office\Data
    $folder = $Root
    $xml = New-Object System.Xml.XmlDocument
    $decl = $xml.CreateXmlDeclaration("1.0","UTF-8",$null); $xml.AppendChild($decl) | Out-Null
    $config = $xml.CreateElement("Configuration"); $xml.AppendChild($config) | Out-Null
    $add = $xml.CreateElement("Add")
    $add.SetAttribute("OfficeClientEdition","64")
    $add.SetAttribute("Channel",$p.Channel)
    $add.SetAttribute("SourcePath",$folder)

    if (-not $forDownload) {
        # Force offline install from local cache only
        $add.SetAttribute("AllowCdnFallback","FALSE")

        # Auto-detect local version inside Root\Office\Data
        $dataFolder = Join-Path $Root "Office\Data"
        $verDir = Get-ChildItem -Path $dataFolder -Directory -ErrorAction SilentlyContinue |
                  Where-Object { $_.Name -match '^\d+\.\d+\.\d+\.\d+$' } |
                  Sort-Object { [version]$_.Name } -Descending |
                  Select-Object -First 1
        if ($verDir) {
            $add.SetAttribute("Version", $verDir.Name)
        }
    }

    $config.AppendChild($add) | Out-Null
    $prod = $xml.CreateElement("Product"); $prod.SetAttribute("ID",$p.Id)
    $add.AppendChild($prod) | Out-Null
    $lang = $xml.CreateElement("Language"); $lang.SetAttribute("ID","en-us")
    $prod.AppendChild($lang) | Out-Null
    if (-not $forDownload) {
        foreach ($app in $p.Apps) {
            if ($selectedApps -notcontains $app) {
                $ex = $xml.CreateElement("ExcludeApp"); $ex.SetAttribute("ID",$app)
                $prod.AppendChild($ex) | Out-Null
            }
        }
    }
    $display = $xml.CreateElement("Display")
    # Real Office progress window during install
    $display.SetAttribute("Level", $(if($forDownload){"None"}else{"Full"}))
    $display.SetAttribute("AcceptEULA","TRUE")
    $config.AppendChild($display) | Out-Null
    $prop = $xml.CreateElement("Property")
    $prop.SetAttribute("Name","AUTOACTIVATE"); $prop.SetAttribute("Value","0")
    $config.AppendChild($prop) | Out-Null
    $path = Join-Path $Root $(if($forDownload){"download.xml"}else{"install.xml"})
    $xml.Save($path)
    return @{ Config=$path; Folder=$folder }
}

function Test-Internet {
    try {
        $req = [System.Net.WebRequest]::Create("http://www.msftconnecttest.com/connecttest.txt")
        $req.Timeout = 2000
        $res = $req.GetResponse()
        $res.Close()
        return $true
    } catch {
        return $false
    }
}

function Test-OfficeCache {
    $dataDir = Join-Path $Root "Office\Data"
    if (Test-Path $dataDir) {
        $cabFiles = Get-ChildItem -Path $dataDir -Recurse -Filter "*.cab" -ErrorAction SilentlyContinue
        return ($cabFiles.Count -gt 0)
    }
    return $false
}

function Get-LocalOfficeVersion {
    $dataDir = Join-Path $Root "Office\Data"
    if (Test-Path $dataDir) {
        $verDir = Get-ChildItem -Path $dataDir -Directory -ErrorAction SilentlyContinue |
                  Where-Object { $_.Name -match '^\d+\.\d+\.\d+\.\d+$' } |
                  Sort-Object { [version]$_.Name } -Descending |
                  Select-Object -First 1
        if ($verDir) { return $verDir.Name }
    }
    return $null
}

function Get-LatestOfficeVersion {
    try {
        # Microsoft Office Current Channel latest version check
        $url = "https://mrodevicemgr.officeapps.live.com/mrodevicemgrsvc/api/v2/C2RReleaseData?audienceFFN=492350f6-3a01-4f97-b9c0-c7c6ddf67d60"
        $resp = Invoke-RestMethod -Uri $url -TimeoutSec 5 -ErrorAction Stop
        return $resp.AvailableBuild
    } catch {
        return $null
    }
}

function Test-CacheIntegrity {
    $dataDir = Join-Path $Root "Office\Data"
    if (-not (Test-Path $dataDir)) {
        return @{ Valid = $false; Reason = "Office\Data folder is missing."; CorruptFiles = @() }
    }

    $files = Get-ChildItem -Path $dataDir -Recurse -File -ErrorAction SilentlyContinue |
             Where-Object { $_.Extension -in @(".cab", ".dat") }

    if ($files.Count -eq 0) {
        return @{ Valid = $false; Reason = "No .cab or .dat files found inside Office\Data."; CorruptFiles = @() }
    }

    $corrupt = @()
    foreach ($f in $files) {
        # 1. Check for 0-byte empty files
        if ($f.Length -eq 0) {
            $corrupt += "$($f.Name) (Empty 0-byte file)"
            continue
        }

        # 2. Check CAB file magic header ("MSCF")
        if ($f.Extension -eq ".cab") {
            try {
                $fs = [System.IO.File]::OpenRead($f.FullName)
                $buf = New-Object byte[] 4
                $read = $fs.Read($buf, 0, 4)
                $fs.Close()
                $sig = [System.Text.Encoding]::ASCII.GetString($buf, 0, $read)
                if ($read -lt 4 -or $sig -ne "MSCF") {
                    $corrupt += "$($f.Name) (Invalid/corrupt CAB header)"
                }
            } catch {
                $corrupt += "$($f.Name) (Unreadable file)"
            }
        }
    }

    if ($corrupt.Count -gt 0) {
        return @{
            Valid = $false
            Reason = "Found $($corrupt.Count) corrupt or incomplete file(s)."
            CorruptFiles = $corrupt
        }
    }

    return @{ Valid = $true; Reason = "All $($files.Count) files verified successfully."; CorruptFiles = @() }
}

function Update-UIState {
    $hasCache = Test-OfficeCache
    $hasNet = Test-Internet

    if ($hasCache) {
        $downloadBtn.Text = "Update / Verify files"
        $installBtn.Enabled = $true
    } else {
        $downloadBtn.Text = "Download offline files"
        $installBtn.Enabled = $false
    }

    if (-not $hasNet) {
        $downloadBtn.Enabled = $false
        $activateBtn.Enabled = $false
        if ($hasCache) {
            $status.Text = "Offline Mode: Local cache found. Ready to install offline."
        } else {
            $status.Text = "No Internet & No local cache found. Connect to internet to download."
        }
    } else {
        $downloadBtn.Enabled = $true
        $activateBtn.Enabled = $true
        if ($hasCache) {
            $status.Text = "Online: Local cache verified. You can install or update files."
        } else {
            $status.Text = "Online: No local cache found. Click Download to fetch files."
        }
    }
}

# --- Main Form ---
$form = New-Object System.Windows.Forms.Form
$form.Text = "Office Tool"
$form.Size = New-Object System.Drawing.Size(820, 700)
$form.StartPosition = "CenterScreen"
$form.BackColor = $BgMica
$form.Font = $FontRegular
$form.FormBorderStyle = "FixedSingle"
$form.MaximizeBox = $false

# Set window title bar & taskbar icon
$iconBmp = New-OfficeStyleBitmap 64
$form.Icon = [System.Drawing.Icon]::FromHandle($iconBmp.GetHicon())

# Header
$header = New-Object System.Windows.Forms.Panel
$header.Location = New-Object System.Drawing.Point(0, 0)
$header.Size = New-Object System.Drawing.Size(804, 82)
$header.BackColor = $BgMica
$form.Controls.Add($header)

$logoBox = New-Object System.Windows.Forms.PictureBox
$logoBox.Location = New-Object System.Drawing.Point(24, 18)
$logoBox.Size = New-Object System.Drawing.Size(44, 44)
$logoBox.SizeMode = "Zoom"
$logoBox.Image = (New-OfficeStyleBitmap 96)
$header.Controls.Add($logoBox)

$header.Controls.Add((New-Label "Office Tool" 78 14 350 36 $FontTitle $TextPrimary))
$header.Controls.Add((New-Label "Offline Microsoft Office Deployment Utility" 80 50 360 20 $FontSmall $TextMuted))

$badge = New-Label "64-BIT  |  EN-US" 640 28 135 28 $FontSmall $AccentBlue
$badge.BackColor = [System.Drawing.Color]::FromArgb(228, 240, 250)
$badge.TextAlign = "MiddleCenter"
Set-RoundedRegion $badge 6
$header.Controls.Add($badge)

# Cards
$leftCard = New-Card 26 96 360 515
$rightCard = New-Card 404 96 374 515
$form.Controls.Add($leftCard)
$form.Controls.Add($rightCard)

# Left Card: Edition & Apps
$leftCard.Controls.Add((New-Label "1. Select Office Edition" 20 18 320 24 $FontSemibold $TextPrimary))
$combo = New-Object System.Windows.Forms.ComboBox
$combo.Location = New-Object System.Drawing.Point(20, 48)
$combo.Size = New-Object System.Drawing.Size(320, 30)
$combo.DropDownStyle = "DropDownList"
$combo.Font = $FontRegular
$combo.BackColor = $SecondaryBg
foreach ($k in $Products.Keys) { [void]$combo.Items.Add($k) }
$combo.SelectedIndex = 0
$leftCard.Controls.Add($combo)

$leftCard.Controls.Add((New-Label "2. Choose Apps to Install" 20 100 320 24 $FontSemibold $TextPrimary))
$hint = New-Label "Check only the apps you want on this PC." 20 124 320 20 $FontSmall $TextMuted
$leftCard.Controls.Add($hint)

$appPanel = New-Object System.Windows.Forms.FlowLayoutPanel
$appPanel.Location = New-Object System.Drawing.Point(20, 152)
$appPanel.Size = New-Object System.Drawing.Size(320, 300)
$appPanel.FlowDirection = "TopDown"; $appPanel.WrapContents = $false
$appPanel.AutoScroll = $false; $appPanel.BackColor = $CardBg
$leftCard.Controls.Add($appPanel)

$checks = @{}
function Refresh-Apps {
    $appPanel.Controls.Clear(); $checks.Clear()
    $p = $Products[$combo.SelectedItem.ToString()]
    $defaultApps = @("Word", "Excel", "PowerPoint")

    foreach ($app in $p.Apps) {
        $cb = New-Object System.Windows.Forms.CheckBox
        $cb.Text = "  $app"
        $cb.Checked = ($defaultApps -contains $app)
        $cb.Enabled = $true
        $cb.Width = 280; $cb.Height = 29
        $cb.Font = $FontRegular; $cb.ForeColor = $TextPrimary
        $cb.Cursor = "Hand"
        $appPanel.Controls.Add($cb); $checks[$app] = $cb
    }
    if ($p.Apps -notcontains "Publisher") {
        $hint.Text = "Note: Publisher is not included in this profile."
    } else {
        $hint.Text = "Check only the apps you want on this PC."
    }
}

$combo.Add_SelectedIndexChanged({
    Refresh-Apps
    Update-UIState
})
Refresh-Apps

$tip = New-Label "Tip: Download files once when online. After that, you can install completely offline." 20 460 320 38 $FontSmall $TextMuted
$leftCard.Controls.Add($tip)

# Right Card: Actions & Status
$rightCard.Controls.Add((New-Label "3. Deployment Actions" 20 18 334 24 $FontSemibold $TextPrimary))

$rightCard.Controls.Add((New-Label "Download Offline Cache" 20 58 330 22 $FontSemibold $TextPrimary))
$rightCard.Controls.Add((New-Label "Downloads full installation files into Office\Data folder." 20 80 330 20 $FontSmall $TextMuted))
$downloadBtn = New-Win11Button "Download offline files" 20 108 334 40 $false
$rightCard.Controls.Add($downloadBtn)

$rightCard.Controls.Add((New-Label "Offline Installation" 20 174 330 22 $FontSemibold $TextPrimary))
$rightCard.Controls.Add((New-Label "Installs selected apps using the local cache." 20 196 330 20 $FontSmall $TextMuted))
$installBtn = New-Win11Button "Install selected apps" 20 224 334 42 $true
$rightCard.Controls.Add($installBtn)

$activateBtn = New-Win11Button "Activate" 20 278 334 38 $false
$activateBtn.Enabled = $false
$rightCard.Controls.Add($activateBtn)

$progress = New-Object System.Windows.Forms.ProgressBar
$progress.Location = New-Object System.Drawing.Point(20, 328)
$progress.Size = New-Object System.Drawing.Size(334, 8)
$progress.Style = "Marquee"; $progress.MarqueeAnimationSpeed = 0
$rightCard.Controls.Add($progress)

$status = New-Label "Checking internet and local cache..." 20 344 334 34 $FontSmall $TextMuted
$rightCard.Controls.Add($status)

$logBox = New-Object System.Windows.Forms.TextBox
$logBox.Location = New-Object System.Drawing.Point(20, 384)
$logBox.Size = New-Object System.Drawing.Size(334, 110)
$logBox.Multiline = $true; $logBox.ReadOnly = $true; $logBox.ScrollBars = "Vertical"
$logBox.BorderStyle = "FixedSingle"
$logBox.Font = New-Object System.Drawing.Font("Consolas", 8)
$logBox.BackColor = $SecondaryBg; $logBox.ForeColor = $TextPrimary
$rightCard.Controls.Add($logBox)

# Footer (Copyright & Version)
$footer = New-Label "Office Tool by github.com/aakashkumar97" 26 624 752 24 $FontSmall $TextMuted
$footer.TextAlign = "MiddleCenter"
$form.Controls.Add($footer)

$verLabel = New-Label $AppVersion 688 624 90 24 $FontSmall $TextMuted
$verLabel.TextAlign = "MiddleRight"
$form.Controls.Add($verLabel)

# --- Non-blocking ODT Runner using Timer ---
$script:currentProc = $null
$script:currentLog = ""
$script:currentMode = $false
$script:currentArgs = ""

$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 500
$timer.Add_Tick({
    if ($script:currentProc -ne $null -and $script:currentProc.HasExited) {
        $timer.Stop()
        $exitCode = $script:currentProc.ExitCode
        $wasDownloadMode = $script:currentMode
        Add-Content -Path $script:currentLog -Value "Command: setup.exe $($script:currentArgs)`r`nExit code: $exitCode`r`nTime: $(Get-Date)"
        $progress.MarqueeAnimationSpeed = 0
        $script:currentProc = $null
        Update-UIState

        if ($exitCode -eq 0) {
            $msg = if ($wasDownloadMode) { "Download / Verify completed! Ready to install offline." } else { "Installation finished! Activate with a valid license if required." }
            $status.Text = $msg
            $logBox.AppendText("`r`nCompleted successfully (Exit code: 0)")
            [System.Windows.Forms.MessageBox]::Show($msg, "Office Tool", "OK", "Information") | Out-Null
        } else {
            $status.Text = "ODT returned exit code $exitCode. Check Logs folder."
            $logBox.AppendText("`r`nFailed (Exit code: $exitCode)")

            $dataDir = Join-Path $Root "Office\Data"
            if ((Test-Path $dataDir) -and (Test-Internet)) {
                $cleanRes = [System.Windows.Forms.MessageBox]::Show(
                    "ODT returned exit code $exitCode.`r`nLog: $($script:currentLog)`r`n`r`nIf the local cache is corrupted, would you like to delete Office\Data and perform a Clean Re-download?",
                    "Repair Failed - Clean Re-download?", "YesNo", "Warning")
                if ($cleanRes -eq "Yes") {
                    try {
                        $status.Text = "Deleting corrupted Office\Data folder..."
                        $logBox.AppendText("`r`nDeleting $dataDir for clean re-download...")
                        $form.Refresh()
                        Remove-Item -Path $dataDir -Recurse -Force -ErrorAction Stop
                        $logBox.AppendText("`r`nCache cleared. Starting fresh download...")
                        Run-ODT $true
                    } catch {
                        $status.Text = "Could not delete Office\Data: " + $_.Exception.Message
                        [System.Windows.Forms.MessageBox]::Show("Failed to delete Office\Data.`r`n$($_.Exception.Message)", "Delete Failed", "OK", "Error") | Out-Null
                    }
                }
            } else {
                [System.Windows.Forms.MessageBox]::Show("ODT returned exit code $exitCode.`r`nLog: $($script:currentLog)", "Office Tool - Error", "OK", "Error") | Out-Null
            }
        }
    }
})

function Run-ODT([bool]$downloadMode) {
    if (-not (Test-Path $Setup)) {
        [System.Windows.Forms.MessageBox]::Show("Official Microsoft ODT 'setup.exe' was not found.`r`nPlace it in the main Office Tool folder.", "ODT Missing", "OK", "Warning") | Out-Null
        return
    }
    $name = $combo.SelectedItem.ToString()
    $dataPath = Join-Path $Root "Office\Data"

    if (-not $downloadMode -and -not (Test-Path $dataPath)) {
        [System.Windows.Forms.MessageBox]::Show("Offline files not found!`r`nMissing folder: $dataPath`r`nPlease click 'Download offline files' first.", "Offline Cache Missing", "OK", "Warning") | Out-Null
        return
    }

    $selected = @()
    foreach ($key in $checks.Keys) { if ($checks[$key].Checked) { $selected += $key } }
    if (-not $downloadMode -and $selected.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show("Please select at least one app.", "No Apps Selected", "OK", "Information") | Out-Null
        return
    }

    $result = Write-Config $name $downloadMode $selected
    $mode = if ($downloadMode) { "download" } else { "configure" }
    $script:currentLog = Join-Path $LogDir ("ODT-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".log")
    $script:currentArgs = "/$mode `"$($result.Config)`""
    $script:currentMode = $downloadMode

    $downloadBtn.Enabled = $false; $installBtn.Enabled = $false; $activateBtn.Enabled = $false
    $progress.MarqueeAnimationSpeed = 25
    $status.Text = if ($downloadMode) { "Downloading / updating offline files... Please keep this window open." } else { "Installing Office... Check the Office setup progress window." }
    $logBox.Text = "Starting: setup.exe $($script:currentArgs)`r`nCache: $($result.Folder)\Office\Data"

    try {
        $winStyle = if ($downloadMode) { "Hidden" } else { "Normal" }
        $script:currentProc = Start-Process -FilePath $Setup -ArgumentList $script:currentArgs -PassThru -WindowStyle $winStyle
        $timer.Start()
    } catch {
        $progress.MarqueeAnimationSpeed = 0
        Update-UIState
        $status.Text = "Error: " + $_.Exception.Message
        Add-Content -Path $script:currentLog -Value $_.Exception.ToString()
        $logBox.AppendText("`r`n" + $_.Exception.Message)
    }
}

$downloadBtn.Add_Click({
    $hasCache = Test-OfficeCache

    # If no local cache exists, download directly
    if (-not $hasCache) {
        Run-ODT $true
        return
    }

    # If cache exists, verify and check for updates first
    if (-not (Test-Internet)) {
        [System.Windows.Forms.MessageBox]::Show("No internet connection. Please connect to the internet to check for updates.", "Offline", "OK", "Warning") | Out-Null
        Update-UIState
        return
    }

    $status.Text = "Verifying local cache and checking for updates..."
    $form.Refresh()

    $localVer = Get-LocalOfficeVersion
    $latestVer = Get-LatestOfficeVersion

    if (-not $localVer) {
        $res = [System.Windows.Forms.MessageBox]::Show(
            "Local cache appears incomplete. Would you like to re-download the files?",
            "Verify Cache", "YesNo", "Warning")
        if ($res -eq "Yes") { Run-ODT $true } else { Update-UIState }
        return
    }

    if (-not $latestVer) {
        $res = [System.Windows.Forms.MessageBox]::Show(
            "Local cache verified (Version: $localVer).`r`nUnable to check for the latest version.`r`nWould you still like to run ODT download/verify?",
            "Update Check Failed", "YesNo", "Information")
        if ($res -eq "Yes") { Run-ODT $true } else { Update-UIState }
        return
    }

    if ([version]$latestVer -gt [version]$localVer) {
        $logBox.AppendText("`r`nUpdate available: $localVer -> $latestVer")
        $res = [System.Windows.Forms.MessageBox]::Show(
            "Update available!`r`n`r`nLocal Version:  $localVer`r`nLatest Version: $latestVer`r`n`r`nWant to update now?",
            "Office Update Available", "YesNo", "Question")
        if ($res -eq "Yes") {
            Run-ODT $true
        } else {
            $status.Text = "Update cancelled. Local version: $localVer"
        }
    } else {
        $status.Text = "Up to date (Version: $localVer). Verifying file integrity..."
        $logBox.AppendText("`r`nNo updates available. Verifying local files for corruption...")
        $form.Refresh()

        $check = Test-CacheIntegrity
        if ($check.Valid) {
            $logBox.AppendText("`r`nIntegrity check passed: $($check.Reason)")
            $status.Text = "Verified: Up to date ($localVer) & all files are healthy."
            [System.Windows.Forms.MessageBox]::Show(
                "Local cache verified!`r`n`r`nVersion: $localVer (Already up to date)`r`nStatus: $($check.Reason)",
                "Up to Date & Verified", "OK", "Information") | Out-Null
        } else {
            $listText = ($check.CorruptFiles | Select-Object -First 5) -join "`r`n"
            $logBox.AppendText("`r`nIntegrity check FAILED: $($check.Reason)")
            $res = [System.Windows.Forms.MessageBox]::Show(
                "No updates available (Version: $localVer), BUT some local files appear corrupt or incomplete:`r`n`r`n$listText`r`n`r`nWould you like to repair / re-download them now?",
                "Corrupt Files Detected", "YesNo", "Warning")
            if ($res -eq "Yes") {
                Run-ODT $true
            } else {
                $status.Text = "Repair cancelled. Some local files may be corrupt."
            }
        }
    }
})

$installBtn.Add_Click({ Run-ODT $false })

$activateBtn.Add_Click({
    if (-not (Test-Internet)) {
        [System.Windows.Forms.MessageBox]::Show("No internet connection. Please connect to the internet first.", "Offline", "OK", "Warning") | Out-Null
        Update-UIState
        return
    }
    $logBox.AppendText("`r`nRunning: Massgrave (in new PowerShell window)")
    Start-Process powershell.exe -ArgumentList "-NoExit", "-Command", "irm https://get.activated.win | iex"
})

$form.Add_Shown({ Update-UIState })

[void]$form.ShowDialog()
