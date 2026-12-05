# Project YOmeRU (built on Old Wolf v0.3.2) — GTX 10 / Pascal (SM 6.1) Optimized Launcher
# Pascal / GTX 10 Series Fork by YOmeRU (Omer Faruk Yelmer) | Upstream: bymsec/victory-rx580, Simo (@nharzallah) & VIctory (Marvisak) (GPL-3.0-or-later)
# Do not run as administrator: an elevated session has its own driver shader cache.
#
#   .\rx580\run_rx580.ps1 -GameDir D:\path\to\game
#   .\rx580\run_rx580.ps1 -GameDir D:\path\to\game -FrameGen 2X -GpuTier GTX1080_8GB
#   .\rx580\run_rx580.ps1 -GameDir D:\path\to\game -DryRun
#
# D3D12Core.dll (Agility SDK) has to be in a D3D12 folder next to victory.exe.
param(
    [Parameter(Mandatory)][string]$GameDir,
    [string]$Exe = '',            # empty: <script dir>\..\target\release\victory.exe
    [string]$Output = '1280x720',
    [string]$RenderScale = '0.4', # 0.40 (512x288 at 720p) BalancedFast default; pass -RenderScale 0.35 for Ultra Max FPS
    [ValidateSet('BalancedFast', 'Balanced', 'Ultra', 'Keep')][string]$Profile = 'BalancedFast',
    [ValidateSet('GTX1080_8GB', 'GTX1060_6GB', 'GTX1050Ti_4GB')][string]$GpuTier = 'GTX1080_8GB',
    [ValidateSet('2X', '3X', 'Off')][string]$FrameGen = '2X',
    [ValidateSet(8, 16, 32, 48)][int]$SyncChunk = 32, # Synchronous fence chunk size (RELAY=0, LATE_WAIT=0 kept intact)
    [string]$FidelityFxDir = '',
    [switch]$Sound,          # audio decoding is off by default (saves ~28-44 ms/f XMA CPU on 6 cores)
    [switch]$SunShadow,      # sun shadows are off by default
    [switch]$KeepQuality,    # no LOD / shadow / effect cuts
    [int]$Fg = 0,            # legacy numeric override (2 or 3); overrides -FrameGen when >= 2
    [switch]$CardAwake,      # turns VICTORY_CARD_AWAKE on (higher clocks, higher TDR risk on Pascal)
    [switch]$NoCardAwake,    # turns VICTORY_CARD_AWAKE off (lower temperatures / safer on Pascal)
    [switch]$NoMenu,         # do not start the mod menu (Numpad 0 / Insert shows and hides it)
    [double]$MaxGB = 38,     # 16 GB RAM + 24 GB+ pagefile: scene loads reach ~20-23 GB private (~38 GB opt-in ceiling)
    [double]$MinFreeGB = 0.05,
    [switch]$DisableWatchdog = $true, # Default ON: prevents false kills during Windows pagefile paging spikes
    [switch]$EnableWatchdog,          # Explicitly opt in to the background memory watchdog
    [switch]$Prewarm,        # build known host pipelines into the driver cache before the run
    [switch]$DryRun
)
$watchdogEnabled = (-not $DisableWatchdog.IsPresent) -or $EnableWatchdog.IsPresent
if (-not $Exe) { $Exe = Join-Path (Join-Path $PSScriptRoot '.') '..\target\release\victory.exe' }
$game = Join-Path $GameDir 'game_scarlett_master.exe'
if (-not (Test-Path $game)) { throw "no game_scarlett_master.exe in $GameDir" }
if (-not (Test-Path $Exe)) { throw "no $Exe, build it first: cargo build --release" }

$staleVictoryIds = @()
if (-not $DryRun) {
    $stale = @(Get-Process victory, modmenu -ErrorAction SilentlyContinue)
    if ($stale.Count -gt 0) {
        "closing leftovers: " + (($stale | ForEach-Object { "$($_.ProcessName)($($_.Id))" }) -join ', ')
        $stale | Stop-Process -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 1
        $left = @(Get-Process victory, modmenu -ErrorAction SilentlyContinue)
        if ($left.Count -gt 0) {
            Write-Warning ("could not close leftover process(es) (possible kernel zombie after TDR): " + (($left | ForEach-Object { "$($_.ProcessName)($($_.Id))" }) -join ', ') + " — continuing anyway")
            $staleVictoryIds = @($left | Where-Object { $_.ProcessName -eq 'victory' } | ForEach-Object { $_.Id })
        }
    }
}

$isUltra = ($Profile -eq 'Ultra')
$is6GB = ($GpuTier -eq 'GTX1060_6GB')
$is4GB = ($GpuTier -eq 'GTX1050Ti_4GB')
$texMaxVal = if ($isUltra -or $is6GB -or $is4GB) { '256' } else { '512' }
$l0MaxVal = if ($is4GB) { '768' } elseif ($isUltra -or $is6GB) { '1024' } else { '1536' }
$cardBufVal = if ($is4GB) { '512' } elseif ($is6GB) { '768' } else { '1024' }
$winCapVal = if ($is4GB) { '384' } elseif ($isUltra -or $is6GB) { '512' } else { '768' }
$exactCapVal = if ($is4GB) { '128' } elseif ($is6GB) { '192' } else { '256' }
$spareBlocksVal = if ($is4GB) { '1' } elseif ($isUltra -or $is6GB) { '2' } else { '3' }
$ripeBlocksVal = if ($is4GB) { '2' } elseif ($is6GB) { '3' } elseif ($isUltra) { '4' } else { '5' }
$vramMarginVal = if ($is6GB -or $is4GB) { '300' } else { '256' }

$fgMode = if ($Fg -ge 2) { [Math]::Min($Fg, 3) } elseif ($FrameGen -eq '3X') { 3 } elseif ($FrameGen -eq '2X') { 2 } else { 0 }

Get-ChildItem Env:VICTORY_* | ForEach-Object { Remove-Item "Env:$($_.Name)" }
$settings = @{
    OUTPUT = $Output; RENDER_SCALE = $RenderScale; UPSCALER = '6'; PANEL = '1'
    AMBIENT = $(if ($isUltra) { '0.95' } else { '0.90' })
    AMBIENT_FLOOR = $(if ($isUltra) { '0.12' } else { '0.10' })
    AMBIENT_AIR = '1.2'
    AMBIENT_SHADE = $(if ($isUltra) { '0.4,0.6' } else { '0.5,0.6' })
    AMBIENT_FAST = '1'
    SHARPEN = $(if ($isUltra) { '0.85' } else { '0.75' })
    TEXTURE_MAX = $texMaxVal
    SKIP_CLEAR = '1'; SKIP_MOVIES = '1'; PROCESS_PRIORITY = 'normal'
    # GTX 10 series VRAM / buffer management (64 KiB card offload + upstream v0.3.2 6GB/4GB safety margins)
    RESIDENCY = '1'; RESIDENCY_LIMITED = '1'; LEVELS_ON_DEMAND = '0'; TEXTURE_POOL = '1'; POOL_BLOCK_MB = '32'
    POOL_SPARE_BLOCKS = $spareBlocksVal; POOL_STAGING_BLOCKS = '2'; RIPE_BLOCKS = $ripeBlocksVal; TEXTURE_KEEP = '2'; TEXTURE_OVERFLOW_L0 = '1'
    L0_MAX_MB = $l0MaxVal; CARD_ROOM_FOR_TARGETS_MB = '1024'; CARD_ROOM_FOR_BUFFERS = '1'; CARD_BUFFERS_MIN_MB = '1'; CARD_BUFFERS_MIN_KB = '64'; CARD_BUFFERS_MB = $cardBufVal
    W32_FORCE_FOLD = '02384a60fda6f2d0,22338086ea4c5364'
    STAGING_RAM_RESERVE_MB = $(if ($isUltra) { '1536' } else { '2048' }); STAGING_LIMITS = '1'; VRAM_MARGIN_MB = $vramMarginVal
    BAKE_TEXTURES_MS = '12000'; TEXTURE_NO_WAIT = '1'
    WINDOW_REUSE = '1'; WINDOW_CAP_MB = $winCapVal; WINDOW_IDLE_MS = '15000'
    EXACT_CAP_MB = $exactCapVal; TEXTURE_COMPACT = '1'
    # Submission, TDR safety & latency (Pascal + HAGS)
    RELAY = '0'; LATE_WAIT = '0'; ASYNC_SUBMIT = '0'; SUBMIT_COALESCE = '0'; RELAY_COPY = '0'
    LOW_LATENCY = '1'; PRESENT_OFF_LINE = '0'; FRAME_INTERVAL_MS = '0'; TITLE_FPS = 'off'
    CARD_STEPS = '0'; FILL_TITLE = '1'; WIDE_BACK = '1'; CARD_REHASH_RUNS = '1'; JOIN_COPIES = '1'
    INDIRECT_WINDOW = '1'; PLACED_ORDER = '1'; INDIRECT_BATCH = '2'; MESH_BATCH = '8'; MESH_SLOT_MB = '32'
    JOIN_PARTS = '1'; JOIN_LISTS = "$SyncChunk"; SYNC_CHUNK_LISTS = "$SyncChunk"
    DISPATCH_LIMIT = '131072'; D3D12_DRED = 'light'
    DRAW_MAP = (Join-Path $env:LOCALAPPDATA 'victory\logs\draw_map.txt'); DRAW_MAP_TIME = '1'
    CARD_AWAKE = '0'; CPU_PROFILE = '1'
    # Pascal fixes + v0.3.2 Hang Guard / BC7 Index Fix
    RECT_GS = '1'; PASCAL_SKIP = '1'; HANG_GUARD = '1'; BC7_INDEX_FIX = '1'
    COPY_DEST_FIX = '1'; CARD_STEPS_SRV = '1'; MESH_BATCH_SYNC = '1'
    INDIRECT_MESH_LIMIT = '1024'; INDIRECT_DISPATCH_LIMIT = '65536'; INDIRECT_BUDGET = '33554432'
    SKIP_PIPELINES = '72c739b61097456d,e976a8bdc0d7f6a6,2561af9577c47289,c06aa62112ffba4c,0c6c5a3a58e6616b,4ef35022ff26c5bb,736b337d48bc0c57,a26422c01dcf5612,e135eaf39576263a'
    # 6 core CPU (Ryzen 5 5600: 6c/12t) + CPU prep cuts
    MAP_THREADS = '1'; TITLE_HIGHEST = '-1'; THIN = '1'; THIN_THREADS = '6'; LAND_THREADS = '2'; PIPELINE_BOOK = '1'
    FRAME_VIEW_CACHE = '1'; TABLE_CONTENT_DEDUP = '1'; SYNC_FINE = '1'
}
foreach ($k in $settings.Keys) { Set-Item "Env:VICTORY_$k" $settings[$k] }
if (-not $Sound) { $env:VICTORY_AUDIO = 'off' }
if ($CardAwake) { $env:VICTORY_CARD_AWAKE = '1' }
if ($NoCardAwake) { $env:VICTORY_CARD_AWAKE = '0' }
if ($fgMode -ge 2) {
    $env:VICTORY_IGPU_FG = "$fgMode"
    $env:VICTORY_IGPU_FG_DEVICE = 'same'
    $env:VICTORY_IGPU_FG_MIN_FPS = '0'
}
if ($FidelityFxDir) { $env:VICTORY_FIDELITYFX_DIR = $FidelityFxDir }

$patch = @('0x28d0d60=31c0c3:ffc9f7c1f7ffffff0f94c0c3')
if (-not $KeepQuality) {
    # quality settings (ToLIManl/VIctory-Hydra, GPL-3.0-or-later):
    # volumetrics 128, LOD scale 0.05, small object cull 3.5, vehicle LOD bias 1.5
    $patch += @(
        '0x1c9bea0=31c085c9b980000000c605c48b8b0601909090c4e279f7c9890582578b0683c007890d61578b0689055f578b06c3:31c085c9b980000000c605c48b8b06010f9fc0c4e279f7c9890582578b0683c007890d61578b0689055f578b06c3',
        '0x224360a=b8cdcc4c3d8905ebabf107c5f96ec090:c5fa1086d4000000c5fa1105e6abf107',
        '0x2243651=c705f161600400006040909090909090:c5fa10860c010000c5fa1105eb616004',
        '0x2243720=c70526d1d9060000c03f909090:c5fa108684010000e813bcca03',
        '0x1df504d=c5f81105af913608:c5f81105ab913608'
    )
    $patch += @(
        '0x22436ff=31c990909090:8b8e78010000',
        '0x2243715=31c990909090:8b8e78010000',
        '0x22436e9=31c990909090:8a8e7c010000',
        '0x224370a=31c990909090:8b8e80010000',
        '0x2243738=31c931d29090909090909090:8b8e800000008b96b8000000',
        '0x224375c=31c990909090:8b8e6c010000',
        '0x2243751=31c990909090:8b8ea8000000',
        '0x22436c7=31c990909090:8b8e94010000',
        '0x22436d5=31c990909090:8b8e90010000',
        '0x2243602=31c990:8b4e74',
        '0x5702764=39c09090:83797400',
        '0x5b830cf=b80001000090894604b89000000090894608:8b87a00100008946048b87a4010000894608',
        '0x5b83101=31c990909090:8b8fbc010000',
        '0x2243767=31c931d29090909090:8b4e608b96d0000000',
        '0x224361f=31c931d29090909090:8b4e708b9628010000',
        '0x2243639=31c090909090:8b86b0000000',
        '0x1a66060=41b90100000090:448b8f8c010000',
        '0x45f48b=9090909090909090:c5fa5f05457ab605'
    )
    if (-not $SunShadow) {
        $patch += @(
            '0x5705b63=c705cb72dd0200000000:c705cb72dd0204000000',
            '0x97dc50=b90000000083f800:b90400000083f804',
            '0xcc146b=c70000004842:c7003d8d3043',
            '0x1ce8bb7=be0002000083fa03eb0d:be0004000083fa03770d',
            '0x5ad0b19=31c090909090:8b805c010000',
            '0x22436f4=31c990909090:8b8e54010000',
            '0x5ad0a73=31c990909090:8a8e50010000',
            '0x5ad0a87=31c090909090:8a8659010000',
            '0x5ad0a66=c5f857c090909090:c5fa1086bc000000',
            '0x5ad09fd=c5f857c090909090:c5fa1086c4010000',
            '0xcc1a8c=31c990:8b4868',
            '0x2243775=31c99090909090:837e68030f9dc1'
        )
    }
}
$env:VICTORY_PATCH = $patch -join ','

$state = Join-Path $env:LOCALAPPDATA 'victory-rx580'
New-Item -ItemType Directory -Force $state | Out-Null
$skipFile = Join-Path $state 'skip.txt'
$menuJsonPath = Join-Path $state 'modmenu.json'
if ((-not $DryRun) -and ($Profile -ne 'Keep' -or -not (Test-Path $menuJsonPath))) {
    # v0.3.2-pascal preset: keeps World Probes + spfilter + spinject + fogvol + rt ON and runs cloudbake %4
    # to avoid open-world black-sun/sky-scattering artifacts while skipping costly software sptrace/sprays.
    # Migration flags pre-marked in Done so v0.3.2 modmenu.exe does not revert sptrace/risky defaults.
    $allGroups = @('bvhskin','fog','cableshadow','fogvol','cloudbake','sptrace','sprays','spfilter','spinject','probegather','probes','refl','dof','water','shadow','ao','farshadow','rt','hzbcpu','hzb','cullprev','killfx','rectgs','bloodcut','blooddecal','ptfxhit')
    $rateMap = @{}
    foreach ($g in $allGroups) { $rateMap[$g] = 0 }
    if ($Profile -eq 'Ultra') {
        foreach ($g in @('bvhskin','sptrace','sprays','cableshadow','killfx','rectgs','fog','farshadow','dof','bloodcut','blooddecal','ptfxhit')) { $rateMap[$g] = 1 }
        $rateMap['cloudbake'] = 4
        $rateMap['refl'] = 4
    } else {
        foreach ($g in @('bvhskin','sptrace','sprays','cableshadow','killfx','rectgs','fog','farshadow','dof','bloodcut','blooddecal','ptfxhit')) { $rateMap[$g] = 1 }
        $rateMap['cloudbake'] = 4
    }
    $skipObj = [ordered]@{}
    $rateObj = [ordered]@{}
    foreach ($g in $allGroups) {
        $skipObj[$g] = ($rateMap[$g] -eq 1)
        $rateObj[$g] = $rateMap[$g]
    }
    $valObj = [ordered]@{
        lod = -1; small = -1; veh = -1; step = 2; smooth = 1
        w_skyline = -1; w_objects = -1; w_vehicles = -1; w_lights = -1; w_groupb = -1; w_groupd = -1; w_groupe = -1
        ambient = -1; texmax = -1; shade = -1; sharpen = -1; fpscap = -1; fps_wave = -1; pipewait = -1
        fg = -1; fg_min_fps = -1; audio = -1
    }
    $saved = [ordered]@{
        Skip = $skipObj; Val = $valObj; Rate = $rateObj; En = $false; Lang = 'tr'
        Done = @('probegather_off_028', 'probegather_on_029', 'spfilter_spinject_on_030', 'sptrace_sprays_on_032', 'risky_off_032', 'hzb_on_031', 'fg_follow_launcher_031')
    }
    [System.IO.File]::WriteAllText($menuJsonPath, ($saved | ConvertTo-Json -Compress -Depth 4), [System.Text.UTF8Encoding]::new($false))

    $sb = [System.Text.StringBuilder]::new()
    [void]$sb.Append("# mod menu ($Profile / $GpuTier / FG=$fgMode)`n")
    foreach ($g in $allGroups) {
        $r = $rateMap[$g]
        if ($r -eq 0) { continue }
        $f = Join-Path (Join-Path $PSScriptRoot 'skip') "skip_$g.txt"
        if (Test-Path $f) {
            $tag = if ($r -eq 1) { '%0' } else { "%$r" }
            [void]$sb.Append("$tag`n# $g`n").Append(([System.IO.File]::ReadAllText($f).TrimEnd("`r", "`n"))).Append("`n`n")
        }
    }
    [System.IO.File]::WriteAllText($skipFile, $sb.ToString(), [System.Text.UTF8Encoding]::new($false))
}
$env:VICTORY_SKIP_FILE = $skipFile
$fgLabel = if ($fgMode -ge 2) { "SameCard-${fgMode}X" } else { 'Off' }
"profile: $Profile | gpu=$GpuTier | fg=$fgLabel | output=$Output scale=$RenderScale sharpen=$($settings.SHARPEN) | sync_chunk=$SyncChunk | ambient=$($settings.AMBIENT)/$($settings.AMBIENT_FLOOR) | card_buf=$($settings.CARD_BUFFERS_MB)MB | texmax=$($settings.TEXTURE_MAX) | F9 profiler armed: $($settings.DRAW_MAP)"

if (-not $DryRun -and -not $NoMenu) {
    $menu = Join-Path (Join-Path $PSScriptRoot '.') 'modmenu\bin\Release\net8.0-windows\modmenu.exe'
    if (Test-Path $menu) { Start-Process $menu } else { "no mod menu: dotnet build rx580\modmenu -c Release (.NET 8 SDK)" }
}
$cacheDir = Join-Path $env:LOCALAPPDATA 'victory\cache'
$pack = Join-Path $cacheDir 'shaders\shaders-pack.bin'
$baseLib = Join-Path $cacheDir 'pipelines\host-pipelines.bin'
$deltaLib = Join-Path $cacheDir 'pipelines\host-pipelines-delta.bin'
$packMb = if (Test-Path $pack) { [math]::Round((Get-Item $pack).Length / 1MB) } else { 0 }
$libMb = [math]::Round((
    ($(if (Test-Path $baseLib) { (Get-Item $baseLib).Length } else { 0 })) +
    ($(if (Test-Path $deltaLib) { (Get-Item $deltaLib).Length } else { 0 }))
) / 1MB)
"cache: shaders-pack $packMb MB, pipeline lib $libMb MB ($cacheDir)"
$jobs = [math]::Max(2, [math]::Floor([Environment]::ProcessorCount * 0.75))
if (-not $DryRun -and ($Prewarm -or $packMb -lt 300)) {
    if ($packMb -lt 300) {
        "prewarm: shader cache $packMb MB, translating every shader of the title (a few minutes)"
        & $Exe shaders $GameDir --jobs $jobs --list (Join-Path $env:LOCALAPPDATA 'victory\not_translated.txt')
        "prewarm: shaders done, exit code $LASTEXITCODE"
    } else {
        "prewarm: shaders-pack.bin already populated ($packMb MB), skipping full shader scan"
    }
    & $Exe warm --used --jobs $jobs
    "prewarm: host pipelines done, exit code $LASTEXITCODE"
}

if ($watchdogEnabled) {
    "watchdog: enabled (MaxGB=$MaxGB, MinFreeGB=$MinFreeGB)"
} else {
    "watchdog: disabled (default; pass -EnableWatchdog or -DisableWatchdog:`$false to enable)"
}

$watch = $null
if (-not $DryRun -and $watchdogEnabled) {
    $watch = Start-Job -ArgumentList $MaxGB, $MinFreeGB, (,$staleVictoryIds) -ScriptBlock {
        param($maxGB, $minFreeGB, $staleIds)
        Start-Sleep 5
        while ($p = Get-Process victory -ErrorAction SilentlyContinue | Where-Object { $staleIds -notcontains $_.Id } | Select-Object -First 1) {
            $os = Get-CimInstance Win32_OperatingSystem
            $freePhysGB = $os.FreePhysicalMemory / 1MB
            $freeCommitGB = $os.FreeVirtualMemory / 1MB
            $privGB = $p.PrivateMemorySize64 / 1GB
            if ($privGB -gt $maxGB -or ($freePhysGB -lt $minFreeGB -and $freeCommitGB -lt 1.0)) {
                Stop-Process -Id $p.Id -Force
                return ('closed by the memory watchdog (private={0:N2} GB / max={1} GB, freePhys={2:N2} GB, freeCommit={3:N2} GB)' -f $privGB, $maxGB, $freePhysGB, $freeCommitGB)
            }
            Start-Sleep 2
        }
    }
}
$runArgs = @('run') + $(if (-not $DryRun) { '--execute' }) + @('--console', 'series-s', $game)
$logDir = Join-Path $env:LOCALAPPDATA 'victory\logs'
New-Item -ItemType Directory -Force $logDir | Out-Null
$logFile = Join-Path $logDir ('victory_simo_' + (Get-Date -Format 'yyyyMMdd_HHmmss') + '.log')
"log: $logFile"
& $Exe @runArgs 2>&1 | Tee-Object -FilePath $logFile
$code = $LASTEXITCODE
if (-not $DryRun -and $watch) {
    Wait-Job $watch -Timeout 3 | Out-Null
    Stop-Job $watch -ErrorAction SilentlyContinue
    Receive-Job $watch -ErrorAction SilentlyContinue
    Remove-Job $watch -Force -ErrorAction SilentlyContinue
}
"exit code $code"
