<# :
:: The script creates a portable, auto updating build of the Maxthon browser from scratch and then works as a launcher.
:: It checks for updates at a specified interval; after closing, it cleans the profile and the registry.
:: To use it, simply place the batch file in any empty folder (except for root, system, and restricted access folders)
:: and run it. The latest version is downloaded immediately, unpacked into a folder next to the batch file, and the
:: browser is launched. Updates are downloaded from the official website to a subfolder within the batch file’s
:: folder and are deleted after installation. You can select the edition (release, beta) and bitness (x64/x86)
:: of the browser by specifying the required value in $Edition and $Bitness.
:: Portability is provided by version.dll from ca-x (https://github.com/ca-x/vivaldi_plus/) or
:: from Bush2021 (https://github.com/Bush2021/chrome_plus), as chosen and configured in the $versiondll variable.
:: The version.dll configurations are set up here, in the $ConfigData and $ConfigCache variables, in terms of the name
:: and location of the profile folders and cache, so there’s no point in specifying them directly in chrome++.ini/config.ini.
:: To check/download updates and for the browser, you can use opera-proxy (https://github.com/Alexey71/opera-proxy),
:: which will be downloaded and launched with the specified parameters; it will auto update when new versions are released.
:: If you specify the path to your profile in $ConfigData, the browser will launch with it; otherwise, a new profile will
:: be created. A folder named App (the name is customizable) will be created next to the script, and the build will be
:: located in it. The folders, files, and launch keys that are being deleted are added as a separate line in double quotes;
:: anything unnecessary is commented out/deleted. In the $SetupExclude variable, you can specify files and folders
:: that should be excluded from the browser’s composition during installation/update.

@echo off
cd /d "%~dp0"
set "Self=%~f0"
powershell.exe -NoP -NoL -NonI -EP Bypass -c "[ScriptBlock]::Create([IO.File]::ReadAllText($env:Self)).Invoke()"
exit /b
#>

# ============================================================================
# USER SETTINGS
# ============================================================================

$CheckInterval = 3 # The update check interval in days; if 0, it will check at each startup.
$CleanInterval = 7 # The interval for cleaning the profile and registry in days; if 0, it will be cleaned at each completion.
$ConfigData = "%app%\..\Profile" # The path to the profile that will be added to chrome++.ini/config.ini.
$ConfigCache = "%app%\..\Cache" # The path to the cache that will be added to chrome++.ini/config.ini.
$RunMode = 0 # 0 - normal mode, 1 - launch only, 2 - update check/installation only.
$CreateShortcut = $false # Create a shortcut on the desktop.
$AskUpdate = $true # Ask before updating.
$Backup = $false # When updating, create a zip backup of the profile in the batch file folder.
$MakeStub = $false # Create zero-size stub files in place of the folders deleted in the profile ($DelDirs).
$Edition = 0 # 0 - Release, 1 - Beta
$Bitness = "x64" # For the 32-bit version, specify "x86".
$VersionDll = 0 # 0 - version.dll the Bush2021, 1 - the ca-x (czyt.tech)
$AppDir = "App" # The build folder is created in the same folder as the script.
$7zpath = "" # The local path to 7zr.exe or 7z.exe; if left empty, it will be downloaded from github.com.
$DllPath = "" # The local path to chrome-windows-x86/x64.zip or setdll.7z; if left empty, it will be downloaded from github.com.
$UseProxy = 0 # 0 - do not include, 1 - only for the browser, 2 - for the browser and for checking/downloading updates
$ProxyPath = "" # The local path to the Opera Proxy; if left empty, it will be downloaded from github.com (if $UseProxy <> 0)
$ProxyArg = "-bind-address 127.0.0.1:18092","-verbosity 30" # Proxy parameters
$ShowConsole = $false # Show the console at startup to monitor errors.

$Switches = @( # browser launch keys
   "--no-default-browser-check"
   "--no-first-run"
#   "--disable-gpu-program-cache"
#   "--disable-gpu-shader-disk-cache"
#   "--disk-cache-size=1"
   "--show-component-extension-options"
#   "--disable-component-update" # Uncomment this and the following keys to disable automatic extension updates.
#   "--disable-background-networking"
   "--proxy-server=$(($ProxyArg -Split " ")[1])"
   "--disable-features=PrintCompositorLPAC"
   "--allow-legacy-mv2-extensions"
   "--disable-features=ExtensionManifestV2Unsupported,ExtensionManifestV2Disabled"
)

$DelDirs = @( # Profile folders that are deleted after the browser is closed.
   "AmountExtractionHeuristicRegexes"
   "AutofillStates"
   "BrowserMetrics"
   "Cache"
   "CertificateRevocation"
   "component_crx_cache"
   "CookieReadinessList"
   "Crashpad"
   "Crowd Deny"
   "DawnCache"
   "DawnGraphiteCache"
   "DawnWebGPUCache"
   "extensions_crx_cache"
   "FileTypePolicies"
   "FirstPartySetsPreloaded"
   "GPUCache"
   "GPUPersistentCache"
   "GraphiteDawnCache"
   "GrShaderCache"
   "HistorySearch"
   "hyphen-data"
   "Log Files"
   "MaskedDomainListPreloaded"
   "Maxthon Guest Profile"
   "MEIPreload"
   "OnDeviceHeadSuggestModel"
   "OpenCookieDatabase"
   "optimization*"
   "OriginTrials"
   "PKIMetadata"
   "PlusAddressBlocklist"
   "PrivacySandboxAttestationsPreloaded"
   "ProbabilisticRevealTokenRegistry"
   "SafetyTips"
   "segmentation_platform"
   "ShaderCache"
   "SSLErrorAssistant"
   "Subresource Filter"
   "TpcdMetadata"
   "TrustTokenKeyCommitments"
   "WasmTtsEngine"
   "WidevineCdm"
   "ZxcvbnData"
   "Default\AutofillStrikeDatabase"
   "Default\Backups"
   "Default\blob_storage"
   "Default\BudgetDatabase"
   "Default\Cache"
   "Default\chrome_cart_db"
   "Default\ClientCertificates"
   "Default\commerce_subscription_db"
   "Default\coupon_db"
   "Default\DawnGraphiteCache"
   "Default\DawnWebGPUCache"
   "Default\discount*"
   "Default\Download Service"
   "Default\Feature Engagement Tracker"
   "Default\feedv2"
   "Default\GCM Store"
   "Default\GPUCache"
   "Default\GraphiteDawnCache"
   "Default\GrShaderCache"
   "Default\JSDatabase"
   "Default\JumpListIcons*"
   "Default\MagicFill"
   "Default\Mx Theme"
   "Default\optimization_guide*"
   "Default\parcel_tracking_db"
   "Default\PersistentOriginTrials"
   "Default\Platform Notifications"
   "Default\power_bookmarks"
   "Default\QuickAccess"
   "Default\Safe Browsing Network"
   "Default\Search Logos"
   "Default\Segmentation Platform"
   "Default\Service Worker\cache*"
   "Default\ShaderCache"
   "Default\Shared*"
   "Default\Site Characteristics Database"
   "Default\Sync App Settings"
   "Default\Thumbnail"
#  Deleting these folders affects the browser’s operation; uncomment them if you know what you’re doing.
#   "Code Cache"
#   "Default\Code Cache"
#   "Default\IndexedDB\*.blob"
#   "Default\Storage"
#   "Default\Sync Data"
#   "Default\Sync Extension Settings"
#   "Default\System Cache"
#   "Default\Web Applications"
#   "Default\WebStorage"
)

$DelFiles = @( # Profile files that are deleted after the browser is closed.
   "*.log"
   "*.tmp"
   "BrowserMetrics*"
   "chrome_shutdown_ms*"
   "Certificate*"
   "CrashpadMetrics*"
   "discard.dat"
   "first_party_sets.*"
   "Safe Browsing*"
   "snap_screen.config"
   "mxprofile list"
   "Variations"
   "Default\*.bak"
   "Default\*.tmp"
   "Default\BookmarkMergedSurfaceOrdering"
   "Default\BrowsingTopics*"
   "Default\Conversions"
   "Default\DIPS*"
   "Default\enhancement_downloads"
   "Default\heavy_ad_intervention_opt_out*"
   "Default\History Provider cache*"
   "Default\ie_record.json"
   "Default\InterestGroups"
   "Default\MediaDeviceSalts"
   "Default\mjssync.dat"
   "Default\Network\Reporting and NEL*"
   "Default\Network\SCT Auditing Pending Reports"
   "Default\passkey_enclave_state"
   "Default\PreferredApps"
   "Default\PrivateAggregation"
   "Default\QuotaManager*"
   "Default\README"
   "Default\Reporting and NEL*"
   "Default\SCT Auditing Pending Reports"
   "Default\SharedStorage"
   "Default\sync.dat"
#  The browser’s functionality breaks down in many ways; uncomment it if privacy is more important than data loss.
#   "*-journal"
#   "First Run"
#   "Last *"
#   "Default\*.db"
#   "Default\*.ldb"
#   "Default\*-journal"
#   "Default\Affiliation Database"
#   "Default\Device Bound Sessions"
#   "Default\Extension State\*.log"
#   "Default\Extension State\*.ldb"
#   "Default\Favicons"
#   "Default\File System\Origins\*.log"
#   "Default\History*"
#   "Default\Last Session*"
#   "Default\Last Tabs*"
#   "Default\Local Storage\leveldb\*.ldb" 
#   "Default\LOCK*"
#   "Default\log"
#   "Default\log.old"
#   "Default\MANIFEST-*"
#   "Default\Network Action Predictor*"
#   "Default\Network Persistent State"
#   "Default\Network\*-journal"
#   "Default\Network\Network*"
#   "Default\Network\Trust Tokens"
#   "Default\Network\TransportSecurity"
#   "Default\ServerCertificate"
#   "Default\Session Storage\*.ldb"
#   "Default\Session Storage\*.log"
#   "Default\Session Storage\*.old"
#   "Default\Shortcuts"
#   "Default\TransportSecurity"
#   "Default\trust*"
#   "Default\Top Sites*"
#   "Default\Visited Links*"
#   "Default\Vpn Tokens*"
#   "Default\WebStorage\*-journal"
#   "Default\WebStorage\QuotaManager*"
)

$DelReg = @( # Registry data that is deleted after the browser is closed.
   "HKEY_CURRENT_USER\SOFTWARE\Maxthon"
)

$NoStub = @( # Folders for which stub files will not be created
   "Extension State"
   "Extensions"
   "File System"
   "IndexedDB"
   "Local Storage"
   "Local Extension Settings"
   "Managed Extension Settings"
   "Service Worker"
   "Sync Data"
   "Web Data"
)

$SetupExclude = @( # Folders and files excluded during installation/update
   "chrome_proxy.exe"
   "numver\data_files"
   "numver\default_apps"
   "numver\IwaKeyDistribution"
   "numver\MEIPreload"
   "numver\PrivacySandboxAttestationsPreloaded"
#   "numver\skin"
#   "numver\skin_pak"
#   "numver\third"
   "numver\VisualElements"
#   "numver\webs"
#   "numver\webui"
   "numver\chrome_pwa_launcher.exe"
   "numver\chrome_wer.dll"
   "numver\dxcompiler.dll"
   "numver\dxil.dll"
   "numver\eventlog_provider.dll"
   "numver\mxupdater.exe"
   "numver\notification_helper.exe"
   "numver\Locales\*FEMININE.pak"
   "numver\Locales\*MASCULINE.pak"
   "numver\Locales\*NEUTER.pak"
   "numver\Locales\af.pak"
   "numver\Locales\am.ini"
   "numver\Locales\am.pak"
   "numver\Locales\ar.ini"
   "numver\Locales\ar.pak"
   "numver\Locales\bg.ini"
   "numver\Locales\bg.pak"
   "numver\Locales\bn.ini"
   "numver\Locales\bn.pak"
   "numver\Locales\ca.ini"
   "numver\Locales\ca.pak"
   "numver\Locales\cs.ini"
   "numver\Locales\cs.pak"
   "numver\Locales\da.ini"
   "numver\Locales\da.pak"
   "numver\Locales\de.ini"
   "numver\Locales\de.pak"
   "numver\Locales\el.ini"
   "numver\Locales\el.pak"
   "numver\Locales\en-GB.ini"
   "numver\Locales\en-GB.pak"
   "numver\Locales\es-419.ini"
   "numver\Locales\es-419.pak"
   "numver\Locales\es.ini"
   "numver\Locales\es.pak"
   "numver\Locales\et.ini"
   "numver\Locales\et.pak"
   "numver\Locales\eu.ini"
   "numver\Locales\fa.ini"
   "numver\Locales\fa.pak"
   "numver\Locales\fi.ini"
   "numver\Locales\fi.pak"
   "numver\Locales\fil.ini"
   "numver\Locales\fil.pak"
   "numver\Locales\fr.ini"
   "numver\Locales\fr.pak"
   "numver\Locales\gu.ini"
   "numver\Locales\gu.pak"
   "numver\Locales\he.ini"
   "numver\Locales\he.pak"
   "numver\Locales\hi.ini"
   "numver\Locales\hi.pak"
   "numver\Locales\hr.ini"
   "numver\Locales\hr.pak"
   "numver\Locales\hu.ini"
   "numver\Locales\hu.pak"
   "numver\Locales\id.ini"
   "numver\Locales\id.pak"
   "numver\Locales\it.ini"
   "numver\Locales\it.pak"
   "numver\Locales\ja.ini"
   "numver\Locales\ja.pak"
   "numver\Locales\kn.ini"
   "numver\Locales\kn.pak"
   "numver\Locales\ko.ini"
   "numver\Locales\ko.pak"
   "numver\Locales\ku.ini"
   "numver\Locales\lt.ini"
   "numver\Locales\lt.pak"
   "numver\Locales\lv.ini"
   "numver\Locales\lv.pak"
   "numver\Locales\ml.ini"
   "numver\Locales\ml.pak"
   "numver\Locales\mr.ini"
   "numver\Locales\mr.pak"
   "numver\Locales\ms.ini"
   "numver\Locales\ms.pak"
   "numver\Locales\nb.pak"
   "numver\Locales\nl.ini"
   "numver\Locales\no.ini"
   "numver\Locales\pl.ini"
   "numver\Locales\nl.pak"
   "numver\Locales\pl.pak"
   "numver\Locales\pt-BR.ini"
   "numver\Locales\pt-BR.pak"
   "numver\Locales\pt-PT.ini"
   "numver\Locales\pt-PT.pak"
   "numver\Locales\ro.ini"
   "numver\Locales\ro.pak"
   "numver\Locales\sk.ini"
   "numver\Locales\sk.pak"
   "numver\Locales\sl.ini"
   "numver\Locales\sl.pak"
   "numver\Locales\sr.ini"
   "numver\Locales\sr.pak"
   "numver\Locales\sv.ini"
   "numver\Locales\sv.pak"
   "numver\Locales\sw.ini"
   "numver\Locales\sw.pak"
   "numver\Locales\ta.ini"
   "numver\Locales\ta.pak"
   "numver\Locales\te.ini"
   "numver\Locales\te.pak"
   "numver\Locales\th.ini"
   "numver\Locales\th.pak"
   "numver\Locales\tr.ini"
   "numver\Locales\tr.pak"
   "numver\Locales\uk.ini"
   "numver\Locales\uk.pak"
   "numver\Locales\ur.pak"
   "numver\Locales\vi.ini"
   "numver\Locales\vi.pak"
   "numver\Locales\zh-CN.ini"
   "numver\Locales\zh-CN.pak"
   "numver\Locales\zh-TW.ini"
   "numver\Locales\zh-TW.pak"
   "numver\webui\vbox.7z"
   "numver\webui\vbox_local.7z"
   "numver\web_config"
)

$Trash = @( # Folders and files outside the profile that should be deleted after closing the browser.
#   "$env:TEMP\*.tmp"
)

# ============================================================================
# GLOBAL VARIABLES
# ============================================================================

$lastcheck = "18032026"
$lastclean = "18032026"

$scriptName = $env:Self
$scriptPath = Split-Path -Path $scriptName -Parent

if (-not $AppDir) {$AppDir = 'App'}
$AppPath = Join-Path $scriptPath $AppDir

if ($Edition -ne 1) {$Edition = 0}
if ($Bitness -ne 'x86') {$Bitness = 'x64'}

$BrowserName = 'Maxthon' + @(if ($Edition -ne 0) {' Beta'}) +" $Bitness" -join ''

$ExeName = "Maxthon.exe"

if (-not $ProxyPath) {$ProxyPath = "$scriptPath\opera-proxy.windows-amd64.exe"}

if (-not $ConfigData) {$ConfigData = "%app%\..\Profile"}
$profilePath = [IO.Path]::GetFullPath([IO.Path]::Combine($AppPath, $($ConfigData -replace '%app%','.')))

if ($ConfigCache -ne 'nul') {
   if (-not $ConfigCache) {$ConfigCache = "%app%\..\Cache"}
   $cachePath = [IO.Path]::GetFullPath([IO.Path]::Combine($AppPath, $($ConfigCache -replace '%app%','.')))
}

if ($VersionDll -ne 0 -and $DllPath -and "$(Split-Path -Parent $DllPath)\chrome-windows-$Bitness.zip" -ne $DllPath) {
   $DllPath = $null
}

# TLS 1.2/1.3 for Windows 11
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 -bor [Net.SecurityProtocolType]::Tls13
} catch {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
}

$darkcyan = @{ForegroundColor = 'DarkCyan'}
$yellow   = @{ForegroundColor = 'Yellow'}
$green    = @{ForegroundColor = 'Green'}
$red      = @{ForegroundColor = 'Red'}

# ============================================================================
# DUPLICATE PROTECTION (MUTEX)
# ============================================================================

$Script:AppMutex = $null
$hash = [BitConverter]::ToString(
   [Security.Cryptography.SHA256]::Create().ComputeHash(
      [Text.Encoding]::UTF8.GetBytes($scriptName)
   )
).Replace('-','').Substring(0,8)
$Script:MutexName = "Global\MaxthonPortable_$hash"

Function Enter-SingleInstance {
    try {
        $createdNew = $false
        $Script:AppMutex = New-Object System.Threading.Mutex($true, $MutexName, [ref]$createdNew)

        if (-not $createdNew) {
            $acquired = $AppMutex.WaitOne(500)
            if (-not $acquired) {
                Write-Host "Browser is running" @red
                return $false
            }
        }
        return $true
    } catch {
        Write-Host "$_.Exception.Message" @red
        return $true
    }
}

Function Exit-SingleInstance {
    Write-Host "Exit-SingleInstance"
    if ($AppMutex) {
        try {
            $AppMutex.ReleaseMutex()
            $AppMutex.Dispose()
        } catch {Write-Host "$_.Exception.Message" @red}
        $Script:AppMutex = $null
    }
}

# ============================================================================
# AUXILIARY FUNCTIONS
# ============================================================================

# Controlling the visibility of the console window
Function Set-ConsoleWindow {
   param(
      [ValidateSet('Hide', 'Show', 'Restore')]
      [string]$State = 'Show'
   )

   if (-not ('Native.Win' -as [type])) {
      Add-Type -Namespace Native -Name Win -MemberDefinition @'
         [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
         [DllImport("kernel32.dll")] public static extern IntPtr GetConsoleWindow();
'@
   }

   if ($null -eq $Script:winHandle -or $Script:winHandle -eq [IntPtr]::Zero) {
      $Script:winHandle = [Native.Win]::GetConsoleWindow()
   }
   if ($null -eq $Script:winHandle -or $Script:winHandle -eq [IntPtr]::Zero) {
      Write-Host "$_.Exception.Message" @red
      return
   }

   $cmdShow = switch ($State) {
      'Hide'     { 0 }   # SW_HIDE
      'Restore'  { 9 }   # SW_RESTORE
      default    { 5 }   # SW_SHOW
   }
   [void][Native.Win]::ShowWindow($Script:winHandle, $cmdShow)
}

# Icon for notifications and progress bar
Function Extract-IconFromBase64 {
   $iconBase64 = @(
      'AAABAAEAECAAAAEAIABoBAAAFgAAACgAAAAQAAAAIAAAAAEAIAAAAAAAAAAA'
      'AAAAAAAAAAAAAAAAAAAAAAC8eS1QvYIt6b6KLv+/ky//v5sv/8CjMP/ArDD/'
      'wbQx/8K9Mv/CxTL/w84z/8PWM//E3jT/xeM1/8TkNenG5jNQvHUs6b19Lf++'
      'hS7/vo4u/7+WL/+/ny//wKcw/8GvMf/BuDH/wsAy/8LJMv/D0TP/xNo0/8Th'
      'NP/F5DX/xOQ16bxvLP+9eC3/vYAt/76JLv++kS7/v5ov/8CiMP/AqzD/wbMx'
      '/8G7Mf/CxDL/w8wz/8PVM//E3TT/xOM0/8XkNf+8ayz/vHMs/717Lf++hC7/'
      'vowu/7+VL/+/nS//wKYw/8GuMf/BtzH/wr8y/8LHMv/D0DP/w9gz/8TgNP/F'
      '5DX/u2Yr/7xuLP+/fTb/4MSd/+DInf/PrWT/yqpU/+HUnv/h2J7/ybxM/9TP'
      'b//i45//4+eg/8bWPv/E3DT/xOM0/7thK/+8aSz/wn4/////////////3cST'
      '/9S2dP///////////9DCZP/k3qb////////////J1Ef/w9cz/8TfNP+7XCv/'
      'u2Qr/8J5Pv///////////93Bk//Ts3T////////////PvmT/5Nym////////'
      '////yc9H/8PSM//E2zT/ulcq/7tfK//CdT7////////////dv5P/zKNd/+rb'
      'vP/q3rz/yrNT/+Papf///////////8jLRv/DzTP/w9Yz/7pSKv+7Wyv/wXA+'
      '////////////3b2S/76FLv++jS7/v5Yv/7+eL//YzJr/+Pj4///////Ix0b/'
      'wsgy/8PRM/+6TSr/ulYq/8FsPv////////////r28P/27uT/9u/k//bw4//2'
      '8eP/8e/p/+7u7v/5+fn/yMJG/8LDMv/DzDP/ukkq/7pRKv/BaD7/////////'
      '////////////////////////////////////////5N2p/8G3Mv/CvzL/wscy'
      '/7pIKv+6TCr/vVw0/96wmf/etJn/3riZ/9+9mv/fwZr/38Wa/+DJmv/gzZv/'
      '2MaC/8CpMP/BsTH/wbox/8LCMv+6SCr/ukgq/7pQKv+6WCr/u2Ar/7xpLP+8'
      'cSz/vXot/72CLf++iy7/v5Mv/7+bL//ApDD/wKww/8G1Mf/CvTL/ukgq/7pI'
      'Kv+6Syr/ulMq/7tcK/+7ZCv/vGws/7x1LP+9fS3/voYu/76OLv+/ly//v58v'
      '/8CnMP/BsDH/wbgx/7lHKOm6SCr/ukgq/7pOKv+6Vyr/u18r/7xoLP+8cCz/'
      'vXgt/72BLf++iS7/v5Iv/7+aL//AozD/wKsw/8GzMOm5RiZQuUco6bpIKv+6'
      'Sir/ulIq/7taK/+7Yyv/vGss/7x0LP+9fC3/voQu/76NLv+/lS//v54v/8Cm'
      'L+m/rzBQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
      'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=='
   ) -join ''
   $memStream = $null
   try {
      $iconBytes = [Convert]::FromBase64String($iconBase64)
      $memStream = New-Object System.IO.MemoryStream($iconBytes, 0, $iconBytes.Length)
      return [System.Drawing.Icon]::new($memStream)
   }
   catch {
      Write-Host "$_.Exception.Message" @red
      return [System.Drawing.SystemIcons]::Application.Clone()
   }
   finally {
      if ($memStream) {$memStream.Dispose()}
   }
}

# Create icon tray
Function New-TrayIcon {
   try {
      Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
      Add-Type -AssemblyName System.Drawing  -ErrorAction Stop
      
      $icon = Extract-IconFromBase64
      $Script:TrayIcon = New-Object System.Windows.Forms.NotifyIcon
      $Script:TrayIcon.Icon          = $icon
      $Script:TrayIcon.Visible       = $true
      $Script:TrayIcon.Text          = "$BrowserName launcher"
      $Script:TrayIcon.BalloonTipTitle = $BrowserName
   } catch {
      Write-Host "$_.Exception.Message" @red
      return
   }
}

# Windows notifications
Function Show-Balloon {
   param(
      [string]$Message,
      [string]$MessageType = 'Info'
   )

   if (-not $Script:TrayIcon) {
      Write-Host "$Message" @yellow
      return
   }

   try {
      $Script:TrayIcon.BalloonTipIcon = [System.Windows.Forms.ToolTipIcon]$MessageType
      $Script:TrayIcon.BalloonTipText = $Message
      $Script:TrayIcon.ShowBalloonTip(10000)
   } catch {
      Write-Host "Balloon: $($_.Exception.Message)" @yellow
   }
}

# Move icon tray
Function Close-TrayIcon {
   if ($Script:TrayIcon) {
      try {
         $Script:TrayIcon.Visible = $false
         $Script:TrayIcon.Dispose()
      } catch {}
      $Script:TrayIcon = $null
   }
}

# Storing variable values within this file.
Function Set-FileVar {
   param(
      [string]$Name,
      [string]$Value
   )
   try {
      $content = Get-Content -LiteralPath $scriptName -Encoding UTF8
      $newContent = $content -replace "(?<=^\s*\x24$Name\s*=\s*\x22)[^\x22]*",$Value
      [System.IO.File]::WriteAllLines("$($scriptName).tmp", $newContent, (New-Object System.Text.UTF8Encoding $false))
      Move-Item -LiteralPath "$($scriptName).tmp" -Destination $scriptName -Force
   } catch {
      Write-Host "$_.Exception.Message" @red
   }
}

# Network check
Function Test-DNS {
   for ($i = 0; $i -lt 2; $i++) {
      try {[Net.Dns]::GetHostEntry('ya.ru') | Out-Null
         Write-Host "Test connection: OK" @green
         return $true
      } catch {
         Write-Host "No connection" @red
         Start-Sleep -Milliseconds 500
      }
   }
   Show-Balloon -Message "No connection" -MessageType "Error"
}

# HTTP client
Function Get-HttpClient {
   if (-not $Script:HttpClient) {
      try {
         Add-Type -AssemblyName System.Net.Http -ErrorAction Stop
         $Script:HttpClient = New-Object System.Net.Http.HttpClient
         $Script:HttpClient.Timeout = [TimeSpan]::FromSeconds(30)
         $Script:HttpClient.DefaultRequestHeaders.Add('User-Agent','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36')
      } catch {
         Write-Host "$_.Exception.Message" @red
      }
   }
   return $Script:HttpClient
}

# Network request
Function Make-NetRequest {
   param(
      [string]$Url,
      [int]$Timeout=10
   )

   $client = Get-HttpClient
   $cts = $null
   $task = $null
   $response = $null

   try {
      $uri = New-Object System.Uri $Url
      $cts = New-Object System.Threading.CancellationTokenSource
      $cts.CancelAfter([TimeSpan]::FromSeconds($Timeout))

      for ($i = 1; $i -le 3; $i++) {
         try {
            $task = $client.GetAsync($uri,[System.Net.Http.HttpCompletionOption]::ResponseHeadersRead,$cts.Token)
            $response = $task.GetAwaiter().GetResult()

            if ($response.IsSuccessStatusCode) {
               $result = $response
               $response = $null
               return $result
            }

            $statusCode = [int]$response.StatusCode
            $response.Dispose(); $response = $null
            throw "Bad StatusCode: $statusCode"
         } catch {
            Write-Host "$($_.Exception.Message)" @red
            Show-Balloon -Message "Failed response $($uri.Host), try again..." -MessageType "Warning"
            if ($i -lt 3) {Start-Sleep -Seconds $(3*$i)}
         } finally {
            if ($task) {$task.Dispose(); $task = $null}
         }
      }
   } catch {
      Write-Host "$($_.Exception.Message)" @red
   } finally {
      if ($cts) {$cts.Dispose()}
      if ($response) {
         try {$response.Dispose()} catch {}
         $response = $null
      }
   }
   return $null
}

# Obtaining the version number and the installer link
Function Get-LatestVersion {
   if (-not (Test-DNS)) {$Script:checkError = $true; return $false}
   Write-Host "Get-LatestVersion..."
   $Script:TrayIcon.Text = "Checking updates..."

   $url = 'https://api.github.com/repos/maxthon/Maxthon/releases'
   Write-Host "Request:   $url"

   try {
      $response = Make-NetRequest -Url $url
      if (-not $response) {throw 'HTTP-response is NULL'}
      $releases = $response.Content.ReadAsStringAsync().Result | ConvertFrom-Json
      if (-not $releases) {throw 'releases is NULL'}
      $links = $releases | Select-Object -ExpandProperty assets | Select-Object -ExpandProperty browser_download_url
   } catch {
      Write-Host "$_.Exception.Message" @red
      Show-Balloon -Message "Error check version" -MessageType "Error"
      $Script:checkError = $true
      return $false
   } finally {
      if ($response) {$response.Dispose()}
   }

   $beta = if ($Edition -ne 0) {'.+'} else {$null}

   try {
      $Script:distrLink = $links | Where-Object {
         $_ -match ".+?([\d\.]+)_$($beta)$($Bitness)\.zip"
      } | Select-Object -First 1
      if ($distrLink -match '.+/(\d+\.\d+\.\d+\.\d+)/.+') {
         $Script:latest = [version]$matches[1]
      }
      if (-not $latest) {throw 'latest is NULL'}
      if (-not $distrLink) {throw 'distrLink is NULL'}
   } catch {
      Write-Host "$_.Exception.Message" @red
      Show-Balloon -Message "Error parsing version" -MessageType "Error"
      $Script:checkError = $true
      return $false
   }

   Write-Host "Link:      $distrLink"
   Write-Host "Latest:    v$latest"

   return $true
}

# Version comparison
Function Check-NewVersion {
   if (-not (Get-LatestVersion)) {return $false}

   Set-FileVar -Name "lastcheck" -Value $(Get-Date -Format 'ddMMyyyy')

   try {
      $Script:current = [System.Diagnostics.FileVersionInfo]::GetVersionInfo("$AppPath\$ExeName").FileVersionRaw
   } catch {
      $Script:current = $null
   }

   if ($latest -le $current) {
      Write-Host "Installed: v$current - no update required"
      return $false
   } elseif ($current -ne $null) {
      Write-Host "Installed: v$current - update is available"
      $script:instmode = 'Update'
      if ($AskUpdate) {
         $query = "$BrowserName v$latest is new version, update?"; $title = "Current v$current"
         if ([System.Windows.Forms.MessageBox]::Show($query,$title,4,32) -like 'Yes') {
            return $true
         } else {
            $Script:checkError = $true
            return $false
         }
      } else {
         Show-Balloon -Message "v$latest is new version, start update..."
         return $true
      }
   } else {
      Write-Host "New install"
      Show-Balloon -Message "v$latest start install..."
      $script:instmode = 'Install'
      return $true
   }
}

# Form for the progress bar
Function Get-ProgressForm {
   param(
      [string]$Title
   )
   try {
      if (-not [System.Windows.Forms.SystemInformation]::UserInteractive) {throw}
      $progressForm = New-Object System.Windows.Forms.Form
      $progressForm.Size = New-Object System.Drawing.Size(317,150)
      $progressForm.StartPosition = 'CenterScreen'
      $progressForm.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedSingle
      $progressForm.BackColor = '#0B5162'
      $progressForm.TopMost = $True
      $progressForm.Text = "$Title"
      $icon = Extract-IconFromBase64
      $progressForm.Icon = $icon

      $progressBar = New-Object System.Windows.Forms.ProgressBar
      $progressBar.Location = New-Object System.Drawing.Point(10, 50)
      $progressBar.Size = New-Object System.Drawing.Size(280, 20)
      $progressForm.Controls.Add($progressBar)

      $progressLabel = New-Object System.Windows.Forms.Label
      $progressLabel.Location = New-Object System.Drawing.Point(10, 20)
      $progressLabel.Size = New-Object System.Drawing.Size(280, 20)
      $progressLabel.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
      $progressLabel.Font = New-Object System.Drawing.Font('Arial',9,[System.Drawing.FontStyle]::Bold)
      $progressLabel.ForeColor = '#D7E7F7'
      $progressForm.Controls.Add($progressLabel)

      return $progressForm,$progressBar,$progressLabel
   } catch {
      Write-Host "$_.Exception.Message" @red
      if ($icon) {$icon.Dispose()}
      return $null
   }
}

# Downloading files
Function Download-File {
   param(
      [string]$Source,
      [string]$Dest,
      [string]$Text,
      [boolean]$Pbar
   )

   try {
      $response = Make-NetRequest -Url $Source

      $progressForm,$progressBar,$progressLabel = Get-ProgressForm -Title $BrowserName
      $totalLength = $response.Content.Headers.ContentLength / 1MB
      if (-not $progressForm -or -not $totalLength) {$Pbar = $false}

      if ($Pbar) {

         $responseStream = $response.Content.ReadAsStreamAsync().Result

         $targetStream = New-Object -TypeName System.IO.FileStream -ArgumentList "$Dest", Create
         $buffer = New-Object byte[] 8192
         $count = $responseStream.Read($buffer,0,$buffer.length)
         $downloadedBytes = $count

         $progressForm.Show()
         Write-Host "Show ProgressBar"

         while ($count -gt 0 -and $progressForm.Visible) {
            $targetStream.Write($buffer, 0, $count)
            $count = $responseStream.Read($buffer,0,$buffer.length)
            $downloadedBytes = $downloadedBytes + $count
            $progressBar.Value = [Math]::Min(100, (($downloadedBytes / 1MB) / $totalLength) * 100)
            $progressLabel.Text = "$($Text):   $('{0:N2} MB' -f ($downloadedBytes / 1MB))   of   $('{0:N2} MB' -f ($totalLength))"
            [System.Windows.Forms.Application]::DoEvents()
         }

         if ($count -gt 0) {
            Show-Balloon -Message "Download canceled" -MessageType "Warning"
            throw 'usercanceled'
         }

      } else {
         $data = $response.Content.ReadAsByteArrayAsync().Result
         [System.IO.File]::WriteAllBytes($Dest,$data)
      }
      return $true
   } catch {
      Write-Host "$_.Exception.Message" @red
   } finally {
      if ($targetStream) {
         $targetStream.Flush()
         $targetStream.Close()
         $targetStream.Dispose()
         $targetStream = $null
      }
      if ($responseStream) {
         $responseStream.Dispose()
         $responseStream = $null
      }
      if ($response) {$response.Dispose()}
      if ($progressForm) {
          try {
              $progressForm.Close()
              if ($progressForm.Icon) {
                  $progressForm.Icon.Dispose()
              }
              $progressForm.Dispose()
          }
          catch {}
      }
   }
}

# Downloading, unpacking, copying
Function Update-Browser {
   if ($instmode -eq 'Update') {Write-Host "Update-Browser..."}
   try {
      Get-ChildItem -Path $scriptPath -Filter 'temp_*' -Directory -ea 0 | Remove-Item -Recurse -Force -ea 0
      $Script:tmpdir = Join-Path $scriptPath "temp_$([IO.Path]::GetRandomFileName())"
      [IO.Directory]::CreateDirectory($tmpdir) | Out-Null
      Write-Host "Create temporary $($tmpdir): OK" @green

      # Installer
      if (-not (Download-File -Source $distrLink -Dest "$tmpdir\maxthon.zip" -Text $Latest -Pbar $true)) {throw}
      Write-Host "Download installer: OK" @green

      # 7-Zip
      if (-not [IO.File]::Exists("$7zpath")) {
          $7zpath = "$tmpdir\7zr.exe"
          if (-not (Download-File -Source "https://github.com/ip7z/7zip/releases/latest/download/7zr.exe" -Dest $7zpath)) {throw}
          Write-Host "Download 7-zip: OK" @green
      }

      # setdll.7z, chrome-windows-x86/x64.zip
      if (-not [IO.File]::Exists("$DllPath")) {
         $DllPath,$dllUrl = if ($VersionDll -eq 0) {
            "$tmpdir\setdll.7z","https://github.com/Bush2021/chrome_plus/releases/latest/download/setdll.7z"
         } else {
            "$tmpdir\chrome-windows-$Bitness.zip","https://github.com/ca-x/vivaldi_plus/releases/latest/download/chrome-windows-$Bitness.zip"
         }
         if (-not (Download-File -Source $dllUrl -Dest $DllPath)) {throw}
         Write-Host "Download $($DllUrl.Split('/')[-1]): OK" @green
      }

      Show-Balloon -Message "Unpack and copy files..."

      # Unpacking
      try {
         Add-Type -Assembly System.IO.Compression.FileSystem -ErrorAction Stop
         [System.IO.Compression.ZipFile]::ExtractToDirectory("$tmpdir\maxthon.zip",$tmpdir)
      } catch {
         Show-Balloon -Message "Error unpack installer" -MessageType "Error"
         throw $_
      }
      Write-Host "Unpack installer: OK" @green

      $maindir = (Get-ChildItem $tmpdir -Recurse -Filter chrome.dll -ea 0 | Select-Object -First 1).Directory.Name
      if (-not $maindir) {
         Show-Balloon -Message "Error unpack files" -MessageType "Error"
         throw 'Not found chrome.dll'
      }

      if ($VersionDll -eq 0) {
         &($7zpath) e -t7z -aoa "$DllPath" $("version-"+$Bitness+".dll") -o"$tmpdir" | Out-Null
         if ($LASTEXITCODE -ne 0) {
            Show-Balloon -Message "Error unpack setdll.7z" -MessageType "Error"
            throw 'Error unpack setdll.7z'
         }
         Write-Host "Unpack setdll.7z: OK" @green
         Move-Item -Path "$tmpdir\$("version-"+$Bitness+".dll")" -Destination "$tmpdir\MaxthonPortable\$maindir\version.dll" -Force -ea 0
      } else {
         try {
            [System.IO.Compression.ZipFile]::ExtractToDirectory($DllPath, "$tmpdir\MaxthonPortable\$maindir")
            Write-Host "Unpack chrome-windows-$Bitness.zip: OK" @green
         } catch {
            Show-Balloon -Message "Error unpack chrome-windows-$Bitness.zip" -MessageType "Error"
            throw $_
         }
      }

      # List of files to save
      $nodel = @(
         (Split-Path $profilePath -Leaf)
         (Split-Path $ProxyPath -Leaf)
         'chrome++.ini'
         'config.ini'
         'debug.log'
      )

      if ($cachePath) {
         $nodel += @(
            (Split-Path $cachePath -Leaf)
         )
      }

      $excludeList = $SetupExclude + @(
         "$maindir\config.ini.example"
         "$maindir\config.ini.example.zh-CN"
      ) -replace 'numver',"$maindir"

      $excludeList | ForEach-Object {
         $excludePath = "$tmpdir\MaxthonPortable\$_"
         Get-Item -Path $excludePath -ea 0 | Remove-Item -Recurse -Force -ea 0
      }

      if (-not [IO.Directory]::Exists($AppPath)) {
         [IO.Directory]::CreateDirectory($AppPath) | Out-Null
         Write-Host "Create folder $($AppPath): OK" @green
      }

      Copy-Item -Path "$tmpdir\MaxthonPortable\*" -Destination $AppPath -Exclude $maindir -Recurse -Force
      Copy-Item -Path "$tmpdir\MaxthonPortable\$maindir\*" -Destination $AppPath -Recurse -Force

      Get-ChildItem -Path $AppPath -Force -ea 0 | Where-Object {
         ($nodel -notcontains $_.Name) -and
         -not (Test-Path -LiteralPath (Join-Path "$tmpdir\MaxthonPortable" $_.Name)) -and
         -not(Test-Path -LiteralPath (Join-Path "$tmpdir\MaxthonPortable\$maindir" $_.Name))
      } | Remove-Item -Recurse -Force -ea 0

      Write-Host "$instmode files in $($AppPath): OK" @green

      try {
         [System.IO.File]::Create("$AppPath\mxupdater.exe").Dispose()
         [System.IO.File]::SetAttributes("$AppPath\mxupdater.exe", [System.IO.FileAttributes]::ReadOnly)
      } catch {Write-Host "$_.Exception.Message" @red}

      Get-Item -Path "$scriptPath\*_backup_*.zip" -ea 0 |
         Sort-Object LastWriteTime -Descending |
         Select-Object -skip 2 | ForEach-Object {
         $_.Delete()
      }

      if ([IO.Directory]::Exists($profilePath)) {
         if ($Backup) {
            $backupName = "$current"+'_backup_'+"$(Get-Date -Format 'ddMMyyyy_HHmmss')"+'.zip'
            try {
               [System.IO.Compression.ZipFile]::CreateFromDirectory($profilePath,"$scriptPath\$backupName")
               Write-Host "Create backup: OK" @green
            } catch {
               Write-Host "$_.Exception.Message" @red
               Show-Balloon -Message "Error create backup" -MessageType "Error"
            }
         }
      }

      Show-Balloon -Message "$instmode v$latest is completed"

   } catch {

      Write-Host "$_.Exception.Message" @red
      $Script:updateError = $true

   } finally {

      if ($tmpdir -and (Test-Path -LiteralPath $tmpdir)) {
         try {[System.IO.Directory]::Delete($tmpdir, $true)}
         catch {Write-Host "$_.Exception.Message" @red}
      }

   }

}

# Proxy settings
Function Get-Proxy {
   if (-not $UseProxy) {return $false}

   if (-not $ProxyArg) {$Script:ProxyArg = '-'}

   try {[datetime]::parseexact($lastcheck, 'ddMMyyyy', $null)} catch {$lastcheck='18032026'}
   $daysCheckProxy = (New-TimeSpan -Start $([datetime]::parseexact($lastcheck, 'ddMMyyyy', $null))).Days

   if ($RunMode -eq 1 -or $daysCheckProxy -lt [int]$CheckInterval+99) {
      if ([IO.File]::Exists($ProxyPath)) {
         return $true
      }
   }

   try {
      $response = Make-NetRequest -Url 'https://github.com/Alexey71/opera-proxy/releases/latest'
      $lastproxy = [version]($response.RequestMessage.RequestUri.AbsoluteUri -Split 'tag/v')[1]
      if (-not $lastproxy) {throw 'lastproxy is NULL'}
      $urlproxy = 'https://github.com/Alexey71/opera-proxy/releases/latest/download/opera-proxy.windows-amd64.exe'
      Write-Host "Proxy latest: $lastproxy"
   } catch {
      Write-Host "$_.Exception.Message" @red
      Write-Host "Error check proxy latest" @red
      if ([IO.File]::Exists($ProxyPath)) {return $true} else {return $false}
   } finally {
      if ($response) {$response.Dispose()}
   }

   if ([IO.File]::Exists($ProxyPath)) {

      try {
         $proxyVersion = (&($ProxyPath) -version 2>$null) -Split 'v'
         if ($proxyVersion.Count -gt 1) {
            $currproxy = [version]$proxyVersion[1]
         } else {
            $currproxy = [version]"0.0.0"
         }
      } catch {
         Write-Host "Error check proxy current" @red
         $currproxy = [version]"0.0.0"
      }

      if ($lastproxy -gt $currproxy) {
         Write-Host "Proxy installed: $currproxy - update is available"
         Move-Item -LiteralPath $ProxyPath -Destination "$ProxyPath.old" -ErrorAction SilentlyContinue
         if (Download-File -Source $urlproxy -Dest $ProxyPath) {
            Write-Host "Proxy new v$lastproxy download: OK" @green
            try {[System.IO.File]::Delete("$ProxyPath.old")}
            catch {Write-Host "$_.Exception.Message" @red}
         } else {
            Move-Item -LiteralPath "$ProxyPath.old" -Destination $ProxyPath -Force -ErrorAction SilentlyContinue
         }
      }  else {
         Write-Host "Proxy installed: $currproxy - no update required"
      }
      return $true

   } else {

      try {
         $dirproxy = Split-Path -Path $ProxyPath -Parent
      } catch {
         Write-Host "$_.Exception.Message" @red
         Show-Balloon -Message "Error path opera-proxy" -MessageType "Error"
         return $false
      }

      if (-not [IO.Directory]::Exists($dirproxy)) {
         [IO.Directory]::CreateDirectory($dirproxy) | Out-Null
         Write-Host "Create folder $($dirproxy): OK" @green
      }
      if (Download-File -Source $urlproxy -Dest $ProxyPath) {
         Write-Host "Proxy v$lastproxy download: OK" @green
         return $true
      }
   }

   return $false
}

# Configuration of ini for version.dll
Function Check-IniFile {
   param(
       [string]$Dlldescr
   )

   Write-Host "Check-IniFile..."

   if ([string]::IsNullOrWhiteSpace($Dlldescr)) {
       Write-Host "FileDescription empty in version-$Bitness.dll" @yellow
   }

   if ($Dlldescr -like 'chrome++*') {
       $Script:baseini = 'chrome++.ini'
       $sect = '[general]'
       $keys = [ordered]@{data_dir = $ConfigData; cache_dir = $ConfigCache}
       $enc = [System.Text.Encoding]::Unicode
       $afterGeneral = $false
   } else {
       $Script:baseini = 'config.ini'
       $sect = '[dir_setting]'
       $keys = [ordered]@{data = $ConfigData; cache = $ConfigCache}
       $enc = New-Object System.Text.UTF8Encoding($false)
       $afterGeneral = $true
   }
   $ini = Join-Path $AppPath $Script:baseini

   try {
       $lines = @()
       if ([IO.File]::Exists($ini)) {
           $b = [IO.File]::ReadAllBytes($ini)
           $readEnc = 'UTF8'
           if ($b.Length -ge 2 -and $b[0] -eq 0xFF -and $b[1] -eq 0xFE) {$readEnc = 'Unicode'}
           elseif ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF) {$readEnc = 'UTF8'}
           $lines = @(Get-Content -LiteralPath $ini -Encoding $readEnc)
       }

       $bs = [char]92
       $lb = [char]91
       $rxSect    = '^' + $bs + 's*' + [regex]::Escape($sect)
       $rxAnySect = '^' + $bs + 's*' + $bs + $lb
       $rxComment = '^' + $bs + 's*' + [char]59

       $changed = $false

       $sectIdx = -1
       for ($i = 0; $i -lt $lines.Count; $i++) {
           if ($lines[$i] -match $rxSect) {$sectIdx = $i; break}
       }

       if ($sectIdx -eq -1) {
           if ($afterGeneral) {
               $genIdx = -1
               for ($i = 0; $i -lt $lines.Count; $i++) {
                   if ($lines[$i] -match ('^' + $bs + 's*' + $bs + $lb + 'general' + $bs + ']')) {$genIdx = $i; break}
               }
               $insertAt = if ($genIdx -eq -1) {$lines.Count} else {$genIdx + 1}
           } else {
               $insertAt = 0
           }
           $head = if ($insertAt -gt 0) {$lines[0..($insertAt - 1)]} else {@()}
           $tail = if ($insertAt -lt $lines.Count) {$lines[$insertAt..($lines.Count - 1)]} else {@()}
           $lines = @($head) + @($sect) + @($tail)
           $sectIdx = $insertAt
           $changed = $true
       }

       foreach ($k in $keys.Keys) {
           $want  = "$k=$($keys[$k])"
           $rxKey = '^' + $bs + 's*' + [regex]::Escape($k) + $bs + 's*='

           $inSection = $false
           for ($i = $sectIdx + 1; $i -lt $lines.Count; $i++) {
               if ($lines[$i] -match $rxAnySect -and $lines[$i] -notmatch $rxComment) {break}
               if ($lines[$i] -match $rxKey) {
                   if (($lines[$i] -split '=', 2)[1].Trim() -ne $keys[$k]) {
                       $inSection = $false; break
                   }
                   $inSection = $true
               }
           }
           if (-not $inSection) {
               $lines = @($lines | Where-Object {$_ -match $rxComment -or $_ -notmatch $rxKey})

               $sectIdx = -1
               for ($i = 0; $i -lt $lines.Count; $i++) {
                   if ($lines[$i] -match $rxSect) {$sectIdx = $i; break}
               }
               if ($sectIdx -eq -1) {
                   $lines = @($sect, $want)
                   [IO.File]::WriteAllLines($ini, [string[]]$lines, $enc)
                   Write-Host "File $Script:baseini recreated: OK" @green
                   return $true
               }

               $head = $lines[0..$sectIdx]
               $tail = @()
               if ($sectIdx -lt $lines.Count - 1) {
                   $tail = $lines[($sectIdx + 1)..($lines.Count - 1)]
               }
               $lines = @($head) + @($want) + @($tail)
               $changed = $true
           }
       }

       if ($changed) {
           [IO.File]::WriteAllLines($ini,[string[]]$lines,$enc)
           Write-Host "File $Script:baseini tuned: OK" @green
           return $true
       }

       return $false
   } catch {
       throw
   }
}

# Removing junk after closing the browser
Function Delete-Traces {
   $list = @($DelDirs+$DelFiles | ForEach-Object {
      Get-Item -Path "$profilePath\$_","$cachePath\$_" -ErrorAction SilentlyContinue
   })
   $list += @($DelReg | ForEach-Object {
      Get-Item -Path "Registry::$_" -ErrorAction SilentlyContinue
   })
   $items = $list | Select-Object -Unique | Sort-Object Mode

   ForEach ($item in $items) {
      try {
         if ($item.GetType().Name -ne 'RegistryKey') {
            $item.Attributes = [System.IO.FileAttributes]::Normal
         }

         switch ($item.GetType().Name) {
            'DirectoryInfo' {
                $item.Delete($true)
                $d += 1
                $msgok = "Deleted directory: $($item.FullName)"
                if ($MakeStub -and ($NoStub -notcontains $item.BaseName)) {
                   [System.IO.File]::Create($item.FullName).Dispose()
                   [System.IO.File]::SetAttributes($item.FullName, [System.IO.FileAttributes]::ReadOnly)
                   $msgok = "Deleted directory and create stub: $($item.FullName)"
                }
            }
            'FileInfo' {
                $escpath = $null; $escpath = [System.Management.Automation.WildcardPattern]::Escape($profilePath)
                $isStub = [bool](@($DelDirs | Where-Object {$item.FullName -like "$escpath\$_"}))
                if (-not ($isStub -and -not $item.length) -or -not $MakeStub) {
                   $item.Delete()
                   $f += 1
                   $msgok = "Deleted file$(if($isStub){'-stub'}): $($item.FullName)"
                }
            }
            'RegistryKey' {
                Remove-Item -Path "Registry::$item" -Recurse -Force -ErrorAction Stop
                $r += 1
                $msgok = "Deleted registry entry: $item"
            }
         }
         Write-Host "$msgok"
      } catch {
         Write-Host "Error deleted $item.FullName: $_.Exception.Message" @red
      }
   }
   Write-Host "Clean result: $([int]$f) files, $([int]$d) directories, $([int]$r) registry entries" @green
}

# ============================================================================
# MAIN CODE
# ============================================================================

if (-not (Enter-SingleInstance)) {exit}

if ($host.Version.Major -le 4) {Write-Host "PowerShell version is old" @red; exit}

New-TrayIcon

try {
   if ($ShowConsole) {Set-ConsoleWindow -State 'restore'} else {Set-ConsoleWindow -State 'hide'}
} catch {
   Write-Host "$_.Exception.Message" @red
}

if ($RunMode -eq 1) {
   Write-Host "Run mode: only start browser" @yellow
} elseif ($RunMode -eq 2) {
   Write-Host "Run mode: only check update" @yellow
}

Write-Host                  "Initialize variables..."
Write-Host                  "Script:    $scriptName"  @darkcyan
Write-Host                  "App:       $AppPath"     @darkcyan
Write-Host                  "Browser:   $BrowserName" @darkcyan
if ($UseProxy) {Write-Host  "Proxy:     $ProxyPath"   @darkcyan}
Write-Host                  "Profile:   $profilePath" @darkcyan
if ($cachePath) {Write-Host "Cache:     $cachePath"   @darkcyan}
if ($7zpath) {Write-Host    "7z:        $7zpath"      @darkcyan}
if ($DllPath) {Write-Host   "Dll:       $DllPath"     @darkcyan}
Write-Host                  "Mutex:     $MutexName"   @darkcyan

try {

   try {[datetime]::parseexact($lastcheck, 'ddMMyyyy', $null)} catch {$lastcheck='18032026'}
   $daysCheck = (New-TimeSpan -Start $([datetime]::parseexact($lastcheck, 'ddMMyyyy', $null))).Days

   # Update check conditions: special launch mode, exceeding the specified interval, absence of an executable file.
   if ($RunMode -eq 2 -or ($daysCheck -ge [int]$CheckInterval -and $RunMode -ne 1) -or -not [IO.File]::Exists("$AppPath\$ExeName")) {

      if ($UseProxy -eq 2) {
         if (Get-Proxy) {
            $proxypid = (Start-Process -FilePath $ProxyPath -ArgumentList $ProxyArg -NoNewWindow -PassThru).id
            if ($proxypid) {Write-Host "Proxy ID $proxypid start: OK" @green}
            [System.Net.WebRequest]::DefaultWebProxy = New-Object System.Net.WebProxy ($('http://'+($ProxyArg -Split " ")[1]), $true)
         } else {
            throw 'Error run proxy'
         }
      }

      if (Check-NewVersion) {
         Update-Browser
         if ($updateError) {
            if ($instmode -eq 'Install') {
               Set-FileVar -Name "lastcheck" -Value "18032026"
               Show-Balloon -Message "Installation fail" -MessageType "Error"
               throw 'Installation fail'
            } else {
               Show-Balloon -Message "Update fail, previous used" -MessageType "Error"
               Write-Host "Update fail" @red
               if ($RunMode -eq 2) {exit}
            }
         } else {
            Write-Host "$instmode $BrowserName is completed: OK" @green
            if ($RunMode -eq 2) {exit}
         }
      } else {
         if ($checkError) {
            if ($RunMode -eq 2 -or -not [IO.File]::Exists("$AppPath\$ExeName")) {exit}
         } elseif ($RunMode -eq 2) {
            Show-Balloon -Message "The installed v$latest is the latest one"
            exit
         }
      }

   }

   # Creating a shortcut
   if ($CreateShortcut) {
      if (-not [IO.File]::Exists("$env:USERPROFILE\Desktop\$BrowserName.lnk")) {

         $lnkpath = Get-Item -Path "$env:USERPROFILE\Desktop\*.lnk" -ErrorAction SilentlyContinue | ForEach-Object {
            try {
               (New-Object -COM WScript.Shell).CreateShortcut($_.FullName)
            } catch {$null}
         } | Where-Object {$_.TargetPath -eq $scriptName}

         if ([IO.File]::Exists("$AppPath\$ExeName") -and -not $lnkpath) {
            try {
               $shell = New-Object -ComObject WScript.Shell
               $shortcut = $shell.CreateShortcut("$env:USERPROFILE\Desktop\$BrowserName.lnk")
               $shortcut.TargetPath = $scriptName
               $shortcut.IconLocation = "$AppPath\$ExeName, 0"
               $shortcut.WindowStyle = 7
               $shortcut.WorkingDirectory = $scriptPath
               $shortcut.Description = $BrowserName
               $shortcut.Save()
               Write-Host "Create shortcut: OK" @green

               [System.Runtime.InteropServices.Marshal]::ReleaseComObject($shortcut) | Out-Null
               [System.Runtime.InteropServices.Marshal]::ReleaseComObject($shell) | Out-Null
            } catch {Write-Host "$_.Exception.Message" @red}
         }
      }
   }

   # The presence of an executable browser file
   if (-not [IO.File]::Exists("$AppPath\$ExeName")) {
      if ($RunMode -eq 1) {
         Show-Balloon -Message "Missed $ExeName" -MessageType "Error"
      }
      throw "Missed $ExeName"
   }

   # The presence of version.dll
   try {
      $dllInfo = [System.Diagnostics.FileVersionInfo]::GetVersionInfo("$AppPath\version.dll").FileDescription
      if (-not $dllInfo) {throw}
   } catch {
      if ($RunMode -eq 1) {
         Show-Balloon -Message "Missed version.dll" -MessageType "Error"
      }
      throw 'Missed version.dll'
   }

   # INI setting
   try {if (-not (Check-IniFile -Dlldescr $dllInfo)) {Write-Host "Not changed $baseini"}}
   catch {throw "Error tuned $($baseini): $_"}

   # Stub
   if (-not [IO.Directory]::Exists("$AppPath\debug.log")) {
      try {
         [System.IO.File]::Delete("$AppPath\debug.log")
         [IO.Directory]::CreateDirectory("$AppPath\debug.log") | Out-Null
         Set-ItemProperty -LiteralPath "$AppPath\debug.log" -Name Attributes -Value 'ReadOnly,Hidden' -ea 1
         Write-Host "Create ReadOnly,Hidden folder $AppDir\debug.log: OK" @green
      } catch {
         Write-Host "$_.Exception.Message" @red
      }
   }

   $mxupd = Get-Item -Path "$AppPath\mxupdater.exe" -ErrorAction SilentlyContinue
   if ($mxupd.length -ne 0) {
      try {
         [System.IO.File]::Create($mxupd.FullName).Dispose()
         [System.IO.File]::SetAttributes($mxupd.FullName, [System.IO.FileAttributes]::ReadOnly)
         Write-Host "Create null size ReadOnly $AppDir\mxupdater.exe: OK" @green
      } catch {Write-Host "$_.Exception.Message" @red}
   }

   # Empty Switches Filter
   if ($Switches.Count -eq 0) {$Switches = @('--no-first-run')}

   # Starting the proxy
   if (Get-Proxy) {
      if (-not $proxypid) {
         try {
            $proxypid = (Start-Process -FilePath $ProxyPath -ArgumentList $ProxyArg -NoNewWindow -PassThru).id
            if ($proxypid) {Write-Host "Proxy ID $proxypid start: OK" @green}
         } catch {
            Write-Host "$_.Exception.Message" @red
            $proxypid = $null
         }
      }
   }
   if (-not $proxypid) {$Switches = @($Switches | Where-Object {$_ -notlike "--proxy-server=*"})}

   # Launching the browser
   $browserProcessName = ($ExeName -replace '\.exe$','')

   $sameBrowser = {
      Get-Process -Name $browserProcessName -ErrorAction SilentlyContinue | Where-Object {
         try {$_.Path -eq "$AppPath\$ExeName"} catch {$true}
      }
   }

   $browserRunning = @(& $sameBrowser)

   if (-not $browserRunning) {
      Start-Process -FilePath "$AppPath\$ExeName" -ArgumentList $Switches -WorkingDirectory $AppPath

      for ($i = 0; $i -lt 6; $i++) {
         $browserRunning = @(& $sameBrowser)
         if ($browserRunning) {break}
         Start-Sleep -Seconds 5
      }
   } else {
      Write-Host "Browser already running - attaching to it" @yellow
   }

   Write-Host "Start browser..."

   # Monitoring with a timeout
   $maxWaitSeconds = 86400
   $waitStart = Get-Date

   while ($true) {
      if (((Get-Date) - $waitStart).TotalSeconds -gt $maxWaitSeconds) {$Script:timedOut = $true; break}

      $browserRunning = @(& $sameBrowser)
      if (-not $browserRunning) {break}
      $Script:TrayIcon.Text = "Browser running"
      if ($proxypid) {
         if (-not (Get-Process -Id $proxypid -ErrorAction SilentlyContinue)) {
            try {
               Write-Host "Proxy ID $proxypid is interrupted, try again run..." @red
               $proxypid = (Start-Process -FilePath $ProxyPath -ArgumentList $ProxyArg -NoNewWindow -PassThru).id
               if ($proxypid) {Write-Host "Proxy ID $proxypid start: OK" @green}
            } catch {$proxypid = $null}
         }
      }

      Start-Sleep -Seconds 5
   }

   # Profile cleaning
   try {[datetime]::parseexact($lastclean, 'ddMMyyyy', $null)} catch {$lastclean='18032026'}
   
   $sinceclean = (New-TimeSpan -Start $([datetime]::parseexact($lastclean, 'ddMMyyyy', $null))).Days

   if ($browserRunning -or $timedOut) {
      Write-Host "Browser still running - cleanup skipped" @yellow
   } elseif ($sinceclean -ge [int]$CleanInterval) {
      Write-Host "Start profile clean..."
      Delete-Traces
      Set-FileVar -Name "lastclean" -Value $(Get-Date -Format 'ddMMyyyy')
   }

   # Deletion according to the $Trash list
   $Trash | ForEach-Object {
      (Get-Item -Path $_ -ErrorAction SilentlyContinue).FullName
   } | Select-Object -Unique | ForEach-Object {
      try {
         Remove-Item -Path $_ -Recurse -Force -ErrorAction Stop
         Write-Host "Deleted trash: $_"
      } catch {
         Write-Host "$_.Exception.Message" @red
      }
   }

} catch {

   Write-Host $_ @red

} finally {

   if ($proxypid) {
      Write-Host "Kill proxy..."
      try {
         Stop-Process -Id $proxypid -Force -ErrorAction Stop
         Write-Host "Proxy ID $proxypid kill: OK" @green
      } catch {
         Write-Host "$_.Exception.Message" @red
      }
   }

   if ($Script:HttpClient) {
      try {$Script:HttpClient.Dispose()} catch {}
      $Script:HttpClient = $null
   }

   Close-TrayIcon
   Exit-SingleInstance
   if ($ShowConsole) {[void][Console]::ReadKey($true)}
}

