param(
    [string]$GameDir = '',
    [switch]$SmokeTest,
    [int]$HoldMs = 0
)

$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$createdNew = $false
$mutex = New-Object System.Threading.Mutex($true, 'Local\GTA6_Pascal_v032_Launcher_UI_Mutex', [ref]$createdNew)

if (-not $createdNew) {
    if ($SmokeTest) {
        Write-Output 'SINGLE_INSTANCE_BLOCKED'
        exit 2
    }
    [void][System.Windows.Forms.MessageBox]::Show(
        'Project YOmeRU — GTA VI Pascal v0.3.2 Başlatıcı zaten açık.',
        'Project YOmeRU Başlatıcı',
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Information
    )
    exit 0
}

$form = $null
try {
    $repoDir = Split-Path -Parent $PSScriptRoot
    $runScript = Join-Path $PSScriptRoot 'run_rx580.ps1'
    $victoryExe = Join-Path $repoDir 'target\release\victory.exe'
    $cfgDir = Join-Path $env:LOCALAPPDATA 'victory-rx580'
    $gameDirCfg = Join-Path $cfgDir 'game_dir.txt'
    $releasesUrl = 'https://github.com/bymsec/victory-rx580/releases'

    $resolvedGameDir = if ($GameDir) {
        $GameDir
    } elseif ($env:VICTORY_GAME_DIR) {
        $env:VICTORY_GAME_DIR
    } elseif (Test-Path $gameDirCfg) {
        (Get-Content $gameDirCfg -Raw).Trim()
    } else {
        ''
    }
    $gameDir = $resolvedGameDir
    $gameExe = if ($gameDir) { Join-Path $gameDir 'game_scarlett_master.exe' } else { '' }

    $cacheDir = Join-Path $env:LOCALAPPDATA 'victory\cache'
    $packPath = Join-Path $cacheDir 'shaders\shaders-pack.bin'
    $baseLibPath = Join-Path $cacheDir 'pipelines\host-pipelines.bin'
    $deltaLibPath = Join-Path $cacheDir 'pipelines\host-pipelines-delta.bin'
    $earlyPath = Join-Path $cacheDir 'pipelines\early-pipelines.txt'

    $packMb = if (Test-Path $packPath) { [math]::Round((Get-Item $packPath).Length / 1MB, 1) } else { 0 }
    $baseMb = if (Test-Path $baseLibPath) { (Get-Item $baseLibPath).Length / 1MB } else { 0 }
    $deltaMb = if (Test-Path $deltaLibPath) { (Get-Item $deltaLibPath).Length / 1MB } else { 0 }
    $libMb = [math]::Round($baseMb + $deltaMb, 1)
    $earlyCount = if (Test-Path $earlyPath) { (Get-Content $earlyPath | Where-Object { $_ -ne '' }).Count } else { 0 }

    # Vice City Sunset-Neon Minimalist Palette
    $cCanvas = [System.Drawing.Color]::FromArgb(14, 13, 26)      # #0E0D1A
    $cSurface = [System.Drawing.Color]::FromArgb(22, 20, 40)     # #161428
    $cCard = [System.Drawing.Color]::FromArgb(30, 27, 54)        # #1E1B36
    $cCtrl = [System.Drawing.Color]::FromArgb(22, 20, 40)        # #161428
    $cHover = [System.Drawing.Color]::FromArgb(44, 38, 82)       # #2C2652
    $cBorder = [System.Drawing.Color]::FromArgb(45, 40, 82)      # #2D2852
    $cBorderSoft = [System.Drawing.Color]::FromArgb(62, 55, 107) # #3E376B
    $cBtnClose = [System.Drawing.Color]::FromArgb(36, 32, 62)    # #24203E
    $cBtnCloseHover = [System.Drawing.Color]::FromArgb(50, 45, 84) # #322D54
    $cBtnUpdateHover = [System.Drawing.Color]::FromArgb(40, 36, 74) # #28244A

    $cText = [System.Drawing.Color]::FromArgb(241, 245, 249)     # #F1F5F9
    $cTextSec = [System.Drawing.Color]::FromArgb(176, 172, 204)  # #B0ACCC
    $cTextMuted = [System.Drawing.Color]::FromArgb(138, 134, 168)# #8A86A8

    $cCoral = [System.Drawing.Color]::FromArgb(255, 107, 74)     # #FF6B4A
    $cCoralHover = [System.Drawing.Color]::FromArgb(255, 126, 95)# #FF7E5F
    $cAmber = [System.Drawing.Color]::FromArgb(245, 158, 11)     # #F59E0B
    $cPinkLilac = [System.Drawing.Color]::FromArgb(232, 121, 249)# #E879F9
    $cMagenta = [System.Drawing.Color]::FromArgb(217, 70, 239)   # #D946EF
    $cRose = [System.Drawing.Color]::FromArgb(244, 114, 182)     # #F472B6
    $cCyan = [System.Drawing.Color]::FromArgb(56, 189, 248)      # #38BDF8
    $cMint = [System.Drawing.Color]::FromArgb(52, 211, 153)      # #34D399
    $cDisabled = [System.Drawing.Color]::FromArgb(75, 69, 107)   # #4B456B

    # Resolve calligraphic signature font cleanly with guaranteed fallback
    $installedFonts = New-Object System.Drawing.Text.InstalledFontCollection
    $installedNames = @($installedFonts.Families | ForEach-Object { $_.Name })
    $scriptCandidates = @('Script MT Bold', 'Edwardian Script ITC', 'Segoe Script')
    $scriptFontName = 'Segoe Script'
    foreach ($candidate in $scriptCandidates) {
        if ($installedNames -contains $candidate) {
            $scriptFontName = $candidate
            break
        }
    }
    $sigFontSize = 10.8
    $sigYOffset = -4
    if ($scriptFontName -eq 'Script MT Bold') {
        $sigFontSize = 12.5
        $sigYOffset = -4
    } elseif ($scriptFontName -eq 'Edwardian Script ITC') {
        $sigFontSize = 15.0
        $sigYOffset = -6
    }

    $fontTitle = New-Object System.Drawing.Font('Segoe UI', 13, [System.Drawing.FontStyle]::Bold)
    $fontSubtitle = New-Object System.Drawing.Font('Segoe UI', 8.8, [System.Drawing.FontStyle]::Regular)
    $fontSection = New-Object System.Drawing.Font('Segoe UI', 7.8, [System.Drawing.FontStyle]::Bold)
    $fontLabel = New-Object System.Drawing.Font('Segoe UI', 9.2, [System.Drawing.FontStyle]::Bold)
    $fontCtrl = New-Object System.Drawing.Font('Segoe UI', 9.3, [System.Drawing.FontStyle]::Regular)
    $fontSub = New-Object System.Drawing.Font('Segoe UI', 8.5, [System.Drawing.FontStyle]::Regular)
    $fontMicro = New-Object System.Drawing.Font('Segoe UI', 8.0, [System.Drawing.FontStyle]::Regular)
    $fontBtn = New-Object System.Drawing.Font('Segoe UI', 10.2, [System.Drawing.FontStyle]::Bold)
    $fontBtnSec = New-Object System.Drawing.Font('Segoe UI', 9.2, [System.Drawing.FontStyle]::Bold)
    $fontSigScript = New-Object System.Drawing.Font($scriptFontName, $sigFontSize, [System.Drawing.FontStyle]::Bold)

    $setDoubleBuffered = {
        param([System.Windows.Forms.Control]$ctrl)
        $prop = [System.Windows.Forms.Control].GetProperty('DoubleBuffered', [System.Reflection.BindingFlags]'Instance,NonPublic')
        if ($prop) { $prop.SetValue($ctrl, $true, $null) }
    }

    $form = New-Object System.Windows.Forms.Form
    $form.Text = 'Project YOmeRU — GTA VI Pascal Başlatıcı (Old Wolf v0.3.2)'
    $form.ClientSize = New-Object System.Drawing.Size(640, 774)
    $form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
    $form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedDialog
    $form.MaximizeBox = $false
    $form.AutoScaleMode = [System.Windows.Forms.AutoScaleMode]::None
    $form.BackColor = $cCanvas
    $form.ForeColor = $cText
    $form.KeyPreview = $true
    & $setDoubleBuffered $form
    $form.Add_KeyDown({
        if ($_.KeyCode -eq [System.Windows.Forms.Keys]::Escape) {
            $form.Close()
        }
    })

    # Header panel with Vice City sunset-neon top accent strip
    $header = New-Object System.Windows.Forms.Panel
    $header.BackColor = $cSurface
    $header.Location = New-Object System.Drawing.Point(0, 0)
    $header.Size = New-Object System.Drawing.Size(640, 128)
    & $setDoubleBuffered $header
    $header.Add_Paint({
        param($sender, $e)
        [int]$w = [int]$header.ClientSize.Width
        [int]$h = [int]$header.ClientSize.Height
        if ($w -le 1 -or $h -le 1) { return }
        [int]$h1 = $h - 1

        $rectTop = New-Object System.Drawing.Rectangle(0, 0, $w, 3)
        $brushTop = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
            $rectTop,
            $cCoral,
            $cCyan,
            [System.Drawing.Drawing2D.LinearGradientMode]::Horizontal
        )
        $blend = New-Object System.Drawing.Drawing2D.ColorBlend(3)
        $blend.Colors = @($cCoral, $cPinkLilac, $cCyan)
        $blend.Positions = [float[]]@(0.0, 0.52, 1.0)
        $brushTop.InterpolationColors = $blend
        $e.Graphics.FillRectangle($brushTop, $rectTop)
        $brushTop.Dispose()

        $penDiv = New-Object System.Drawing.Pen($cBorder, 1)
        $e.Graphics.DrawLine($penDiv, 0, $h1, $w, $h1)
        $penDiv.Dispose()
    })
    $form.Controls.Add($header)

    $lblTitle = New-Object System.Windows.Forms.Label
    $lblTitle.Text = 'Project YOmeRU (Old Wolf v0.3.2 üzerine inşa edildi)'
    $lblTitle.Font = $fontTitle
    $lblTitle.ForeColor = $cText
    $lblTitle.Location = New-Object System.Drawing.Point(24, 16)
    $lblTitle.Size = New-Object System.Drawing.Size(592, 28)
    $header.Controls.Add($lblTitle)

    $lblSubtitle = New-Object System.Windows.Forms.Label
    $lblSubtitle.Text = 'Vice City Sunset Edition  ·  GTX 10 / Pascal (SM 6.1)  ·  Same-Card FG & Düşük Gecikme'
    $lblSubtitle.Font = $fontSubtitle
    $lblSubtitle.ForeColor = $cRose
    $lblSubtitle.Location = New-Object System.Drawing.Point(24, 46)
    $lblSubtitle.Size = New-Object System.Drawing.Size(592, 20)
    $header.Controls.Add($lblSubtitle)

    # Inline measured signature row: Pascal / GTX 10 Series Fork by YOmeRU | GPL-3.0-or-later
    $measureLimit = New-Object System.Drawing.Size(600, 40)
    $noPadFlag = [System.Windows.Forms.TextFormatFlags]::NoPadding
    $sigPrefixTxt = 'Pascal / GTX 10 Series Fork by '
    $sigNameTxt = 'YOmeRU'
    $sigSuffixTxt = ' | GPL-3.0-or-later'

    $prefixSz = [System.Windows.Forms.TextRenderer]::MeasureText($sigPrefixTxt, $fontSubtitle, $measureLimit, $noPadFlag)
    $sigSz = [System.Windows.Forms.TextRenderer]::MeasureText($sigNameTxt, $fontSigScript, $measureLimit, $noPadFlag)
    $suffixSz = [System.Windows.Forms.TextRenderer]::MeasureText($sigSuffixTxt, $fontSubtitle, $measureLimit, $noPadFlag)

    [int]$prefixW = [int]$prefixSz.Width
    [int]$sigW = [int]$sigSz.Width
    [int]$suffixW = [int]$suffixSz.Width
    [int]$sigBaseY = 74
    [int]$sigNameX = 24 + $prefixW
    [int]$sigNameY = $sigBaseY + [int]$sigYOffset
    [int]$sigNameW = $sigW + 12
    [int]$sigSuffixX = $sigNameX + $sigW + 4
    [int]$sigSuffixW = $suffixW + 12

    $lblSigPrefix = New-Object System.Windows.Forms.Label
    $lblSigPrefix.Text = $sigPrefixTxt
    $lblSigPrefix.Font = $fontSubtitle
    $lblSigPrefix.ForeColor = $cTextSec
    $lblSigPrefix.Location = New-Object System.Drawing.Point(24, $sigBaseY)
    $lblSigPrefix.Size = New-Object System.Drawing.Size(($prefixW + 4), 20)
    $header.Controls.Add($lblSigPrefix)

    $lblSigName = New-Object System.Windows.Forms.Label
    $lblSigName.Text = $sigNameTxt
    $lblSigName.Font = $fontSigScript
    $lblSigName.ForeColor = $cPinkLilac
    $lblSigName.Location = New-Object System.Drawing.Point($sigNameX, $sigNameY)
    $lblSigName.Size = New-Object System.Drawing.Size($sigNameW, 26)
    $header.Controls.Add($lblSigName)

    $lblSigSuffix = New-Object System.Windows.Forms.Label
    $lblSigSuffix.Text = $sigSuffixTxt
    $lblSigSuffix.Font = $fontSubtitle
    $lblSigSuffix.ForeColor = $cTextMuted
    $lblSigSuffix.Location = New-Object System.Drawing.Point($sigSuffixX, $sigBaseY)
    $lblSigSuffix.Size = New-Object System.Drawing.Size($sigSuffixW, 20)
    $header.Controls.Add($lblSigSuffix)

    $lblUpstream = New-Object System.Windows.Forms.Label
    $lblUpstream.Text = 'Upstream: bymsec/victory-rx580 (Old Wolf)  ·  Simo (@nharzallah)  ·  VIctory (Marvisak)'
    $lblUpstream.Font = $fontMicro
    $lblUpstream.ForeColor = $cTextMuted
    $lblUpstream.Location = New-Object System.Drawing.Point(24, 102)
    $lblUpstream.Size = New-Object System.Drawing.Size(592, 18)
    $header.Controls.Add($lblUpstream)

    # Settings Card
    $card = New-Object System.Windows.Forms.Panel
    $card.BackColor = $cCard
    $card.Location = New-Object System.Drawing.Point(24, 144)
    $card.Size = New-Object System.Drawing.Size(592, 344)
    & $setDoubleBuffered $card
    $card.Add_Paint({
        param($sender, $e)
        [int]$w = [int]$card.ClientSize.Width
        [int]$h = [int]$card.ClientSize.Height
        if ($w -le 2 -or $h -le 2) { return }
        [int]$w1 = $w - 1
        [int]$h1 = $h - 1
        [int]$lineEndX = $w - 20
        $penBorder = New-Object System.Drawing.Pen($cBorder, 1)
        $e.Graphics.DrawRectangle($penBorder, 0, 0, $w1, $h1)
        $e.Graphics.DrawLine($penBorder, 20, 300, $lineEndX, 300)
        $penBorder.Dispose()
    })
    $form.Controls.Add($card)

    $lblSection = New-Object System.Windows.Forms.Label
    $lblSection.Text = 'PERFORMANS VE GRAFİK YAPILANDIRMASI'
    $lblSection.Font = $fontSection
    $lblSection.ForeColor = $cCyan
    $lblSection.Location = New-Object System.Drawing.Point(20, 12)
    $lblSection.Size = New-Object System.Drawing.Size(552, 18)
    $card.Controls.Add($lblSection)

    # Dark owner-drawn ComboBox helper for crisp Vice City dropdown aesthetics
    $configureCombo = {
        param([System.Windows.Forms.ComboBox]$cmb, [string[]]$items, [int]$defaultIdx, [int]$yPos)
        $cmb.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
        $cmb.Font = $fontCtrl
        $cmb.BackColor = $cCtrl
        $cmb.ForeColor = $cText
        $cmb.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
        $cmb.DrawMode = [System.Windows.Forms.DrawMode]::OwnerDrawFixed
        $cmb.ItemHeight = 22
        [void]$cmb.Items.AddRange($items)
        $cmb.SelectedIndex = $defaultIdx
        $cmb.Location = New-Object System.Drawing.Point(194, $yPos)
        $cmb.Size = New-Object System.Drawing.Size(378, 28)
        $cmb.Add_DrawItem({
            param($sender, $e)
            if ($e.Index -lt 0) { return }
            $isEdit = (($e.State -band [System.Windows.Forms.DrawItemState]::ComboBoxEdit) -ne 0)
            $isSelected = (($e.State -band [System.Windows.Forms.DrawItemState]::Selected) -ne 0)
            $bgColor = if (-not $isEdit -and $isSelected) { $cHover } else { $cCtrl }
            $bgBrush = New-Object System.Drawing.SolidBrush($bgColor)
            $e.Graphics.FillRectangle($bgBrush, $e.Bounds)
            $bgBrush.Dispose()

            [int]$bx = [int]$e.Bounds.X
            [int]$by = [int]$e.Bounds.Y
            [int]$bw = [int]$e.Bounds.Width
            [int]$bh = [int]$e.Bounds.Height
            if (-not $isEdit -and $isSelected -and $bh -gt 4) {
                $accentBrush = New-Object System.Drawing.SolidBrush($cPinkLilac)
                [int]$barH = $bh - 4
                $e.Graphics.FillRectangle($accentBrush, $bx, ($by + 2), 3, $barH)
                $accentBrush.Dispose()
            }

            $itemText = [string]$sender.Items[$e.Index]
            [int]$tx = $bx + 8
            [int]$tw = [Math]::Max(1, ($bw - 12))
            $textRect = New-Object System.Drawing.Rectangle($tx, $by, $tw, $bh)
            $textFlags = [System.Windows.Forms.TextFormatFlags]::VerticalCenter -bor [System.Windows.Forms.TextFormatFlags]::EndEllipsis -bor [System.Windows.Forms.TextFormatFlags]::SingleLine
            [System.Windows.Forms.TextRenderer]::DrawText($e.Graphics, $itemText, $sender.Font, $textRect, $cText, $textFlags)
        })
        $card.Controls.Add($cmb)
    }

    $addRowLabel = {
        param([string]$text, [int]$yPos)
        $lbl = New-Object System.Windows.Forms.Label
        $lbl.Text = $text
        $lbl.Font = $fontLabel
        $lbl.ForeColor = $cText
        $lbl.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
        $lbl.Location = New-Object System.Drawing.Point(20, $yPos)
        $lbl.Size = New-Object System.Drawing.Size(166, 28)
        $card.Controls.Add($lbl)
        return $lbl
    }

    $rowY = 38
    $rowStep = 38

    [void](& $addRowLabel 'GPU Profili (Pascal):' $rowY)
    $cmbGpu = New-Object System.Windows.Forms.ComboBox
    & $configureCombo $cmbGpu @('GTX 1080 / 1070 (8 GB VRAM - Önerilen)', 'GTX 1060 (6 GB VRAM)', 'GTX 1050 Ti (4 GB VRAM)') 0 $rowY
    $rowY += $rowStep

    [void](& $addRowLabel 'Profil:' $rowY)
    $cmbProfile = New-Object System.Windows.Forms.ComboBox
    & $configureCombo $cmbProfile @('Balanced-Fast (Görünür + Hızlı - Önerilen)', 'Ultra-Performance (Maksimum FPS - 0.35)', 'Mevcut ModMenu Ayarını Koru (Keep)') 0 $rowY
    $rowY += $rowStep

    [void](& $addRowLabel 'Frame Generation:' $rowY)
    $cmbFg = New-Object System.Windows.Forms.ComboBox
    & $configureCombo $cmbFg @('2X Same-Card FG (Önerilen - Akıcı ~20+ FPS)', '3X Same-Card FG (Maksimum Akıcılık)', 'Kapalı (Saf Gerçek Kare / Base FPS Testi)') 0 $rowY
    $rowY += $rowStep

    [void](& $addRowLabel 'Çözünürlük:' $rowY)
    $cmbRes = New-Object System.Windows.Forms.ComboBox
    & $configureCombo $cmbRes @('1280x720', '1664x936', '1920x1080') 0 $rowY
    $rowY += $rowStep

    [void](& $addRowLabel 'Render Ölçeği:' $rowY)
    $cmbScale = New-Object System.Windows.Forms.ComboBox
    & $configureCombo $cmbScale @('0.35 (Maksimum FPS - 448x252)', '0.40 (Düşük Gecikme - 512x288)', '0.45 (Netlik + FPS Dengesi - 576x324)', '0.50 (Dengeli - 640x360)', '0.67 (Yüksek)', '1.00 (Doğal)') 1 $rowY
    $rowY += $rowStep

    [void](& $addRowLabel 'Sync Parça (TDR):' $rowY)
    $cmbSync = New-Object System.Windows.Forms.ComboBox
    & $configureCombo $cmbSync @('32 (Önerilen - Daha Az GPU Bekleme)', '16 (En Güvenli - TDR Korumalı)', '48 (Agresif - En Düşük Sync Bekleme)') 0 $rowY
    $rowY += $rowStep

    [void](& $addRowLabel 'Bellek Bekçisi:' $rowY)
    $cmbWd = New-Object System.Windows.Forms.ComboBox
    & $configureCombo $cmbWd @('Kapalı (Önerilen)', 'Açık (38 GB / 0.05 GB)') 0 $rowY

    $cmbProfile.Add_SelectedIndexChanged({
        $sel = [string]$cmbProfile.SelectedItem
        if ($sel -like 'Ultra-Performance*') {
            $cmbScale.SelectedIndex = 0
            $cmbSync.SelectedIndex = 0
        } elseif ($sel -like 'Balanced-Fast*') {
            $cmbScale.SelectedIndex = 1
            $cmbSync.SelectedIndex = 0
        }
    })

    $chkPrewarm = New-Object System.Windows.Forms.CheckBox
    $chkPrewarm.Text = 'Shader Prewarm (Oyun öncesi pipeline önbellek hazırlama)'
    $chkPrewarm.Font = $fontCtrl
    $chkPrewarm.BackColor = $cCard
    $chkPrewarm.ForeColor = $cTextSec
    $chkPrewarm.Checked = $false
    $chkPrewarm.Location = New-Object System.Drawing.Point(20, 310)
    $chkPrewarm.Size = New-Object System.Drawing.Size(552, 24)
    $card.Controls.Add($chkPrewarm)

    # Telemetry & Status Card
    $infoCard = New-Object System.Windows.Forms.Panel
    $infoCard.BackColor = $cSurface
    $infoCard.Location = New-Object System.Drawing.Point(24, 502)
    $infoCard.Size = New-Object System.Drawing.Size(592, 186)
    & $setDoubleBuffered $infoCard
    $infoCard.Add_Paint({
        param($sender, $e)
        [int]$w = [int]$infoCard.ClientSize.Width
        [int]$h = [int]$infoCard.ClientSize.Height
        if ($w -le 2 -or $h -le 2) { return }
        [int]$w1 = $w - 1
        [int]$h1 = $h - 1
        [int]$h2 = $h - 2
        [int]$lineEndX = $w - 20

        $rectLeft = New-Object System.Drawing.Rectangle(1, 1, 3, $h2)
        $brushLeft = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
            $rectLeft,
            $cCyan,
            $cPinkLilac,
            [System.Drawing.Drawing2D.LinearGradientMode]::Vertical
        )
        $e.Graphics.FillRectangle($brushLeft, $rectLeft)
        $brushLeft.Dispose()

        $penBorder = New-Object System.Drawing.Pen($cBorder, 1)
        $e.Graphics.DrawRectangle($penBorder, 0, 0, $w1, $h1)
        $e.Graphics.DrawLine($penBorder, 20, 84, $lineEndX, 84)
        $penBorder.Dispose()
    })
    $form.Controls.Add($infoCard)

    $lblCache = New-Object System.Windows.Forms.Label
    $lblCache.Text = "Önbellek (%LOCALAPPDATA%\victory\cache):`r`nshaders-pack.bin: $packMb MB  |  Pipeline Lib: $libMb MB  |  Early PSO: $earlyCount"
    $lblCache.Font = $fontSub
    $lblCache.ForeColor = $cTextSec
    $lblCache.BackColor = $cSurface
    $lblCache.Location = New-Object System.Drawing.Point(20, 12)
    $lblCache.Size = New-Object System.Drawing.Size(554, 38)
    $infoCard.Controls.Add($lblCache)

    $lblProfHint = New-Object System.Windows.Forms.Label
    $lblProfHint.Text = 'F9: Tek kare shader/GPU ms profiler (draw_map.txt)  ·  Numpad 0 / Ins: ModMenü'
    $lblProfHint.Font = $fontMicro
    $lblProfHint.ForeColor = $cCyan
    $lblProfHint.BackColor = $cSurface
    $lblProfHint.Location = New-Object System.Drawing.Point(20, 54)
    $lblProfHint.Size = New-Object System.Drawing.Size(554, 22)
    $infoCard.Controls.Add($lblProfHint)

    $getRamStatus = {
        $os = Get-CimInstance Win32_OperatingSystem
        $totalGb = [math]::Round($os.TotalVisibleMemorySize / 1MB, 1)
        $freeGb = [math]::Round($os.FreePhysicalMemory / 1MB, 1)
        $heavyMap = @{
            'chrome' = 'Chrome'; 'msedge' = 'Edge'; 'firefox' = 'Firefox'; 'brave' = 'Brave'; 'opera' = 'Opera'
            'cherry' = 'Cherry Studio'; 'cherrystudio' = 'Cherry Studio'; 'discord' = 'Discord'; 'code' = 'VS Code'
        }
        $appTotals = @{}
        foreach ($p in (Get-Process -ErrorAction SilentlyContinue)) {
            $pname = $p.ProcessName.ToLowerInvariant()
            $label = $null
            if ($heavyMap.ContainsKey($pname)) {
                $label = $heavyMap[$pname]
            } elseif ($pname -like '*cherry*') {
                $label = 'Cherry Studio'
            } elseif ($p.WorkingSet64 -ge 500MB -and $pname -notin @('victory','powershell','pwsh','dwm','system','idle','memory compression','explorer','antigravity')) {
                $label = $p.ProcessName
            }
            if ($label) {
                if (-not $appTotals.ContainsKey($label)) { $appTotals[$label] = 0.0 }
                $appTotals[$label] += ($p.WorkingSet64 / 1GB)
            }
        }
        $heavyList = $appTotals.GetEnumerator() | Sort-Object Value -Descending | Where-Object { $_.Value -ge 0.25 } | Select-Object -First 3 | ForEach-Object { '{0} ({1:N1} GB)' -f $_.Key, $_.Value }
        $isWarn = ($totalGb -le 18.0 -and ($freeGb -lt 6.0 -or $heavyList.Count -gt 0))
        if ($isWarn) {
            $appsTxt = if ($heavyList) { ' | Açık: ' + ($heavyList -join ', ') } else { '' }
            [PSCustomObject]@{ Warn = $true; Text = ("Uyarı: Boş RAM {0:N1}/{1:N1} GB — disk takasını azaltmak için ağır uygulamaları kapatmanız önerilir{2}" -f $freeGb, $totalGb, $appsTxt) }
        } else {
            [PSCustomObject]@{ Warn = $false; Text = ("RAM durumu: {0:N1}/{1:N1} GB boş — başlatmaya uygun" -f $freeGb, $totalGb) }
        }
    }

    $ramCheck = & $getRamStatus
    $lblRamWarn = New-Object System.Windows.Forms.Label
    $lblRamWarn.Text = $ramCheck.Text
    $lblRamWarn.Font = $fontSub
    $lblRamWarn.ForeColor = if ($ramCheck.Warn) { $cAmber } else { $cMint }
    $lblRamWarn.BackColor = $cSurface
    $lblRamWarn.Location = New-Object System.Drawing.Point(20, 92)
    $lblRamWarn.Size = New-Object System.Drawing.Size(554, 44)
    $infoCard.Controls.Add($lblRamWarn)

    $lblStatus = New-Object System.Windows.Forms.Label
    $lblStatus.Text = 'Hazır. v0.3.2-pascal: Same-Card FG + Smooth Motion + Hang Guard + Pascal Optimizasyonları.'
    $lblStatus.Font = $fontSub
    $lblStatus.ForeColor = $cTextMuted
    $lblStatus.BackColor = $cSurface
    $lblStatus.Location = New-Object System.Drawing.Point(20, 140)
    $lblStatus.Size = New-Object System.Drawing.Size(554, 38)
    $infoCard.Controls.Add($lblStatus)

    # Action Footer
    $script:startHover = $false
    $btnStart = New-Object System.Windows.Forms.Button
    $btnStart.Text = 'OYUNU BAŞLAT'
    $btnStart.Font = $fontBtn
    $btnStart.BackColor = $cCoral
    $btnStart.ForeColor = [System.Drawing.Color]::White
    $btnStart.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnStart.FlatAppearance.BorderSize = 0
    $btnStart.Cursor = [System.Windows.Forms.Cursors]::Hand
    $btnStart.Location = New-Object System.Drawing.Point(24, 706)
    $btnStart.Size = New-Object System.Drawing.Size(284, 46)
    $btnStart.Add_MouseEnter({ $script:startHover = $true; $btnStart.Invalidate() })
    $btnStart.Add_MouseLeave({ $script:startHover = $false; $btnStart.Invalidate() })
    $btnStart.Add_Paint({
        param($sender, $e)
        [int]$w = [int]$btnStart.ClientSize.Width
        [int]$h = [int]$btnStart.ClientSize.Height
        if ($w -le 1 -or $h -le 1) { return }
        [int]$w1 = $w - 1
        [int]$h1 = $h - 1
        $rectBtn = New-Object System.Drawing.Rectangle(0, 0, $w, $h)
        if (-not $btnStart.Enabled) {
            $brushDis = New-Object System.Drawing.SolidBrush($cDisabled)
            $e.Graphics.FillRectangle($brushDis, $rectBtn)
            $brushDis.Dispose()
        } else {
            $leftC = if ($script:startHover) { $cCoralHover } else { $cCoral }
            $rightC = if ($script:startHover) { $cPinkLilac } else { $cMagenta }
            $brushGrad = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
                $rectBtn,
                $leftC,
                $rightC,
                [System.Drawing.Drawing2D.LinearGradientMode]::Horizontal
            )
            $e.Graphics.FillRectangle($brushGrad, $rectBtn)
            $brushGrad.Dispose()
        }
        $penEdge = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(70, 255, 255, 255), 1)
        $e.Graphics.DrawRectangle($penEdge, 0, 0, $w1, $h1)
        $penEdge.Dispose()
        $btnFlags = [System.Windows.Forms.TextFormatFlags]::HorizontalCenter -bor [System.Windows.Forms.TextFormatFlags]::VerticalCenter -bor [System.Windows.Forms.TextFormatFlags]::SingleLine
        [System.Windows.Forms.TextRenderer]::DrawText($e.Graphics, $btnStart.Text, $btnStart.Font, $rectBtn, [System.Drawing.Color]::White, $btnFlags)
    })
    $form.Controls.Add($btnStart)

    $btnUpdates = New-Object System.Windows.Forms.Button
    $btnUpdates.Text = 'Güncellemeleri Kontrol Et'
    $btnUpdates.Font = $fontBtnSec
    $btnUpdates.BackColor = $cCard
    $btnUpdates.ForeColor = $cCyan
    $btnUpdates.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnUpdates.FlatAppearance.BorderColor = $cCyan
    $btnUpdates.FlatAppearance.BorderSize = 1
    $btnUpdates.FlatAppearance.MouseOverBackColor = $cBtnUpdateHover
    $btnUpdates.Cursor = [System.Windows.Forms.Cursors]::Hand
    $btnUpdates.Location = New-Object System.Drawing.Point(320, 706)
    $btnUpdates.Size = New-Object System.Drawing.Size(184, 46)
    $btnUpdates.Add_Click({
        try {
            $lblStatus.Text = "Sürüm sayfası açılıyor: $releasesUrl"
            Start-Process $releasesUrl | Out-Null
        } catch {
            $lblStatus.Text = "Tarayıcı açılamadı. Manuel kontrol: $releasesUrl"
            [void][System.Windows.Forms.MessageBox]::Show(
                "Tarayıcı başlatılamadı. Sürüm sayfası:`r`n$releasesUrl",
                'Güncelleme Kontrolü',
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Information
            )
        }
    })
    $form.Controls.Add($btnUpdates)

    $btnClose = New-Object System.Windows.Forms.Button
    $btnClose.Text = 'Kapat'
    $btnClose.Font = $fontCtrl
    $btnClose.BackColor = $cBtnClose
    $btnClose.ForeColor = $cText
    $btnClose.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnClose.FlatAppearance.BorderColor = $cBorderSoft
    $btnClose.FlatAppearance.BorderSize = 1
    $btnClose.FlatAppearance.MouseOverBackColor = $cBtnCloseHover
    $btnClose.Cursor = [System.Windows.Forms.Cursors]::Hand
    $btnClose.Location = New-Object System.Drawing.Point(516, 706)
    $btnClose.Size = New-Object System.Drawing.Size(100, 46)
    $btnClose.Add_Click({ $form.Close() })
    $form.Controls.Add($btnClose)

    $script:launching = $false

    $btnStart.Add_Click({
        if ($script:launching) { return }
        $script:launching = $true
        $btnStart.Enabled = $false

        try {
            if (-not (Test-Path $runScript)) { throw "Betik bulunamadı: $runScript" }
            if (-not (Test-Path $victoryExe)) { throw "victory.exe bulunamadı: $victoryExe" }
            if (-not $gameDir -or -not (Test-Path (Join-Path $gameDir 'game_scarlett_master.exe'))) {
                $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
                $dlg.Description = 'Xbox Series oyun klasörünü seçin (game_scarlett_master.exe içeren klasör)'
                if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
                    $gameDir = $dlg.SelectedPath
                    $gameExe = Join-Path $gameDir 'game_scarlett_master.exe'
                    if (Test-Path $gameExe) {
                        New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null
                        Set-Content -Path $gameDirCfg -Value $gameDir -Encoding UTF8
                    }
                }
            }
            if (-not $gameDir -or -not (Test-Path (Join-Path $gameDir 'game_scarlett_master.exe'))) {
                throw 'Geçerli oyun klasörü seçilmedi (game_scarlett_master.exe bulunamadı).'
            }
            $lblStatus.Text = 'Arka plandaki eski süreçler temizleniyor...'
            [System.Windows.Forms.Application]::DoEvents()

            $stale = Get-Process victory, modmenu -ErrorAction SilentlyContinue
            if ($stale) {
                $stale | Stop-Process -Force -ErrorAction SilentlyContinue
                Start-Sleep -Milliseconds 600
            }

            $ramNow = & $getRamStatus
            $lblRamWarn.Text = $ramNow.Text
            $lblRamWarn.ForeColor = if ($ramNow.Warn) { $cAmber } else { $cMint }

            $gpuSelected = [string]$cmbGpu.SelectedItem
            $gpuTier = if ($gpuSelected -like 'GTX 1060*') { 'GTX1060_6GB' } elseif ($gpuSelected -like 'GTX 1050 Ti*') { 'GTX1050Ti_4GB' } else { 'GTX1080_8GB' }
            $profSelected = [string]$cmbProfile.SelectedItem
            $profileName = if ($profSelected -like 'Ultra-Performance*') { 'Ultra' } elseif ($profSelected -like '*Keep*') { 'Keep' } else { 'BalancedFast' }
            $fgSelected = [string]$cmbFg.SelectedItem
            $fgModeArg = if ($fgSelected -like '3X*') { '3X' } elseif ($fgSelected -like '2X*') { '2X' } else { 'Off' }
            $res = [string]$cmbRes.SelectedItem
            $scaleSelected = [string]$cmbScale.SelectedItem
            $renderScale = if ($scaleSelected -like '0.35*') { '0.35' } elseif ($scaleSelected -like '0.45*') { '0.45' } elseif ($scaleSelected -like '0.50*') { '0.5' } elseif ($scaleSelected -like '0.67*') { '0.67' } elseif ($scaleSelected -like '1.00*') { '1.0' } else { '0.4' }
            $syncSelected = [string]$cmbSync.SelectedItem
            $syncChunk = if ($syncSelected -like '16*') { '16' } elseif ($syncSelected -like '48*') { '48' } else { '32' }
            $wdSelected = [string]$cmbWd.SelectedItem
            $wdFlag = if ($wdSelected -like 'Açık*') { '-EnableWatchdog' } else { '-DisableWatchdog' }

            $psArgs = @(
                '-NoProfile',
                '-ExecutionPolicy', 'Bypass',
                '-NoExit',
                '-File', "`"$runScript`"",
                '-GameDir', "`"$gameDir`"",
                '-GpuTier', $gpuTier,
                '-FrameGen', $fgModeArg,
                '-Output', $res,
                '-RenderScale', $renderScale,
                '-Profile', $profileName,
                '-SyncChunk', $syncChunk,
                '-NoCardAwake',
                $wdFlag
            )
            if ($chkPrewarm.Checked) {
                $psArgs += '-Prewarm'
            }

            $lblStatus.Text = "Başlatılıyor ($gpuTier, $profileName, FG=$fgModeArg, $res, Scale=$renderScale)..."
            [System.Windows.Forms.Application]::DoEvents()

            $proc = Start-Process -FilePath 'powershell.exe' -ArgumentList $psArgs -WorkingDirectory $repoDir -PassThru
            if ($null -eq $proc -or $proc.Id -le 0) {
                throw 'PowerShell başlatma süreci oluşturulamadı.'
            }

            $lblStatus.Text = "Oyun penceresi açıldı (PID: $($proc.Id)). Başlatıcı kapanıyor..."
            [System.Windows.Forms.Application]::DoEvents()
            Start-Sleep -Milliseconds 800
            $form.Close()
        } catch {
            $script:launching = $false
            $btnStart.Enabled = $true
            $lblStatus.Text = 'Hata oluştu. Detaylar iletişim kutusunda.'
            [void][System.Windows.Forms.MessageBox]::Show(
                $_.Exception.Message,
                'Başlatma Hatası',
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Error
            )
        }
    })

    if ($SmokeTest) {
        if ($cmbGpu.SelectedItem -notlike 'GTX 1080*') { throw "Unexpected default gpu: $($cmbGpu.SelectedItem)" }
        if ($cmbProfile.SelectedItem -notlike 'Balanced-Fast*') { throw "Unexpected default profile: $($cmbProfile.SelectedItem)" }
        if ($cmbFg.SelectedItem -notlike '2X*') { throw "Unexpected default frame gen: $($cmbFg.SelectedItem)" }
        if ($cmbRes.SelectedItem -ne '1280x720') { throw "Unexpected default resolution: $($cmbRes.SelectedItem)" }
        if ($cmbScale.SelectedItem -notlike '0.40*') { throw "Unexpected default scale: $($cmbScale.SelectedItem)" }
        if ($cmbSync.SelectedItem -notlike '32*') { throw "Unexpected default sync chunk: $($cmbSync.SelectedItem)" }
        if ($cmbWd.SelectedItem -ne 'Kapalı (Önerilen)') { throw "Unexpected default watchdog: $($cmbWd.SelectedItem)" }
        if ($chkPrewarm.Checked) { throw 'Expected Prewarm unchecked by default' }

        if ($lblTitle.Text -notlike 'Project YOmeRU*Old Wolf v0.3.2*') { throw "Unexpected title: $($lblTitle.Text)" }
        if ($lblSigName.Text -ne 'YOmeRU') { throw "Unexpected signature text: $($lblSigName.Text)" }
        if ($scriptFontName -notin @('Script MT Bold', 'Edwardian Script ITC', 'Segoe Script')) { throw "Unexpected signature font: $scriptFontName" }
        if ($releasesUrl -ne 'https://github.com/bymsec/victory-rx580/releases') { throw "Unexpected releases URL: $releasesUrl" }

        # Container overflow & text wrapping validation
        foreach ($pair in @(
            @{ Parent = $form; Children = @($header, $card, $infoCard, $btnStart, $btnUpdates, $btnClose); Name = 'Form' },
            @{ Parent = $header; Children = @($header.Controls); Name = 'Header' },
            @{ Parent = $card; Children = @($card.Controls); Name = 'Card' },
            @{ Parent = $infoCard; Children = @($infoCard.Controls); Name = 'InfoCard' }
        )) {
            $pw = $pair.Parent.ClientSize.Width
            $ph = $pair.Parent.ClientSize.Height
            foreach ($ctrl in $pair.Children) {
                if ($ctrl.Right -gt $pw -or $ctrl.Bottom -gt $ph) {
                    throw "Control overflow in $($pair.Name): $($ctrl.Text) Right=$($ctrl.Right)/$pw Bottom=$($ctrl.Bottom)/$ph"
                }
            }
        }
        $wrapFlag = [System.Windows.Forms.TextFormatFlags]::WordBreak
        $cacheMeasure = [System.Windows.Forms.TextRenderer]::MeasureText($lblCache.Text, $lblCache.Font, (New-Object System.Drawing.Size($lblCache.Width, 200)), $wrapFlag)
        if ($cacheMeasure.Height -gt $lblCache.Height) {
            throw "Cache label height insufficient: needed=$($cacheMeasure.Height) actual=$($lblCache.Height)"
        }
        $sampleRamWarn = 'Uyarı: Boş RAM 10,3/15,9 GB — disk takasını azaltmak için ağır uygulamaları kapatmanız önerilir | Açık: Chrome (1,8 GB), Discord (0,5 GB)'
        $ramMeasure = [System.Windows.Forms.TextRenderer]::MeasureText($sampleRamWarn, $lblRamWarn.Font, (New-Object System.Drawing.Size($lblRamWarn.Width, 200)), $wrapFlag)
        if ($ramMeasure.Height -gt $lblRamWarn.Height) {
            throw "RAM warning height insufficient: needed=$($ramMeasure.Height) actual=$($lblRamWarn.Height)"
        }
        $sampleStatus = 'Başlatılıyor (GTX1080_8GB, BalancedFast, FG=2X, 1280x720, Scale=0.4) — hazırlık kontrol ediliyor...'
        $statusMeasure = [System.Windows.Forms.TextRenderer]::MeasureText($sampleStatus, $lblStatus.Font, (New-Object System.Drawing.Size($lblStatus.Width, 200)), $wrapFlag)
        if ($statusMeasure.Height -gt $lblStatus.Height) {
            throw "Status height insufficient: needed=$($statusMeasure.Height) actual=$($lblStatus.Height)"
        }

        if ($HoldMs -gt 0) { Start-Sleep -Milliseconds $HoldMs }
        Write-Output "SMOKE_OK|gpu=$($cmbGpu.SelectedItem)|fg=$($cmbFg.SelectedItem)|profile=$($cmbProfile.SelectedItem)|res=$($cmbRes.SelectedItem)|scale=$($cmbScale.SelectedItem)|sync=$($cmbSync.SelectedItem)|wd=$($cmbWd.SelectedItem)|sigFont=$scriptFontName|layout=OK|ramWarn=$($ramCheck.Warn)|ramText=$($ramCheck.Text)"
        exit 0
    }

    [void]$form.ShowDialog()
} catch {
    if ($SmokeTest) {
        Write-Error $_.Exception.Message
        exit 1
    }
    [void][System.Windows.Forms.MessageBox]::Show(
        $_.Exception.ToString(),
        'Project YOmeRU Başlatıcı Kritik Hata',
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Error
    )
    exit 1
} finally {
    if ($form) { $form.Dispose() }
    if ($createdNew -and $mutex) {
        try { $mutex.ReleaseMutex() } catch {}
        $mutex.Dispose()
    }
}
