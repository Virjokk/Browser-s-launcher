<# :
:: The script creates a portable, self updating build of the MSEdge browser from scratch and then works as a launcher.
:: It checks for updates at a specified interval; after closing, it cleans the profile and the registry.
:: To use it, simply place the batch file in any empty folder (except for root, system, and restricted access folders)
:: and run it. The latest version is downloaded immediately, unpacked into the folder next to the batch file, and
:: the browser is launched. Updates are downloaded from the official website to a subfolder within the batch file
:: folder when they are released, and they are deleted after installation.
:: You can select the edition (Stable, Beta, Dev, Canary) and the bitness (x64/x86) by specifying the required value
:: in $Edition and $Bitness. Portability is ensured by version.dll from ca-x (https://github.com/ca-x/vivaldi_plus/) or
:: from Bush2021 (https://github.com/Bush2021/chrome_plus), depending on the choice, which is configurable in the
:: $VersionDll variable. The version.dll configurations are set here, in the $ConfigData and $ConfigCache variables,
:: regarding the name and location of the profile folders and cache, so there’s no point in specifying them directly in
:: chrome++.ini/config.ini. To make version.dll work, it is injected into the opera.exe file using
:: setdll (https://github.com/Bush2021/setdll). To check/download updates and for the browser, you can use
:: opera-proxy (https://github.com/Alexey71/opera-proxy), which will be downloaded and launched with the specified
:: parameters; it will auto update when new versions are released.
:: If the profile folder exists and the path to it is specified in $ConfigData, the browser will launch with this profile.
:: If not, a new one is created with pre-settings
:: from Insorg (https://forum.ru-board.com/topic.cgi?forum=2&bm=1&topic=5915&start=60#14).
:: A folder called App (the name is customizable) is created next to the script, and the build will be located in it.
:: The folders, files, and launch keys to be deleted are added as a separate line in double quotes; anything
:: unnecessary is commented out/deleted. In the $SetupExclude variable, you can specify files and folders that
:: should be excluded from the browser during installation/update.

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
$Edition = 0 # 0 - Stable, 1 - Beta, 2 - Dev, 3 - Canary
$Bitness = "x64" # For the 32-bit version, specify "x86".
$VersionDll = 0 # 0 - version.dll the Bush2021, 1 - the ca-x (czyt.tech)
$AppDir = "App" # The build folder is created in the same folder as the script.
$7zpath = "" # The local path to 7zr.exe or 7z.exe; if left empty, it will be downloaded from github.com.
$DllPath = "" # The local path to chrome-windows-x86/x64.zip or setdll.7z; if left empty, it will be downloaded from github.com.
$SetDllPath = "" # The local path to setdll.7z; if left empty, it will be downloaded from github.com.
$UseProxy = 0 # 0 - do not include, 1 - only for the browser, 2 - for the browser and for checking/downloading updates
$ProxyPath = "" # The local path to the Opera Proxy; if left empty, it will be downloaded from github.com (if $UseProxy <> 0)
$ProxyArg = "-bind-address 127.0.0.1:18086","-verbosity 30" # Proxy parameters
$ShowConsole = $false # Show the console at startup to monitor errors.

$Switches = @( # browser launch keys
   "--no-default-browser-check"
   "--no-first-run"
   "--disable-breakpad"
   "--disable-crash-reporter"
   "--disable-logging"
#   "--disable-component-update" # Uncomment this and the following keys to disable automatic extension updates.
#   "--disable-background-networking"
#   "--force-device-scale-factor=1.25"
#   "--disable-gpu-program-cache"
#   "--disable-gpu-shader-disk-cache"
#   "--disk-cache-size=1"
   "--show-component-extension-options"
   "--proxy-server=$(($ProxyArg -Split " ")[1])"
   "--disable-features=PrintCompositorLPAC"
   "--allow-legacy-mv2-extensions"
   "--disable-features=ExtensionManifestV2Unsupported,ExtensionManifestV2Disabled"
)

$DelDirs = @( # Profile folders that are deleted after the browser is closed.
   "ActorSafetyLists"
   "Ad Blocking"
   "AmountExtractionHeuristicRegexes"
   "Autofill*"
   "AutoLaunchProtocolsComponent"
   "BrowserMetrics*"
   "Cache"
   "CertificateRevocation"
   "component_crx_cache"
   "CookieReadinessList"
   "Crashpad"
   "DawnCache"
   "DawnGraphiteCache"
   "DawnWebGPUCache"
   "Domain Actions"
   "EADPData Component"
   "Edge *"
   "extensions_crx_cache"
   "FirstPartySetsPreloaded"
   "GPUCache"
   "GPUPersistentCache"
   "GraphiteDawnCache"
   "GrShaderCache"
   "hyphen-data"
   "MEIPreload"
   "Nurturing"
   "OpenCookieDatabase"
   "OriginTrials"
   "PKIMetadata"
   "ProbabilisticRevealTokenRegistry"
   "Provenance*"
   "RecoveryImproved"
   "SafetyTips"
   "Safe Browsing*"
   "ShaderCache"
   "SmartScreen"
   "Speech Recognition"
   "Subresource Filter"
   "SwiftShader"
   "SwReporter"
   "Trust Protection Lists"
   "TrustTokenKeyCommitments"
   "Typosquatting"
   "VisualCompanion"
   "Webstore Downloads"
   "Web Notifications Deny List"
   "Well Known Domains"
   "WidevineCDM"
   "WorkspacesNavigationComponent"
   "ZxcvbnData"
   "Default\Asset Store"
   "Default\AutofillAiModelCache"
   "Default\AutofillStrikeDatabase"
   "Default\blob_storage"
   "Default\BudgetDatabase"
   "Default\Cache"
   "Default\ClientCertificates"
   "Default\Collections"
   "Default\commerce_subscription_db"
   "Default\Continuous Migration"
   "Default\DawnGraphiteCache"
   "Default\DawnWebGPUCache"
   "Default\discount*"
   "Default\Download Service"
   "Default\DualEngine"
   "Default\EdgeCoupons"
   "Default\EdgeEDrop"
   "Default\EdgeHubAppUsage"
   "Default\EdgeJourneys"
   "Default\EdgePushStorageWithConnectTokenAndKey"
   "Default\EdgeWallet"
   "Default\EntityExtraction"
   "Default\Feature Engagement Tracker"
   "Default\GPUCache"
   "Default\GraphiteDawnCache"
   "Default\GrShaderCache"
   "Default\JumpListIcons*"
   "Default\Nurturing"
   "Default\optimization_guide*"
   "Default\parcel_tracking_db"
   "Default\pdf*"
   "Default\PersistentOriginTrials"
   "Default\Platform Notifications"
   "Default\Safe Browsing*"
   "Default\Segmentation Platform"
   "Default\Service Worker\Cache*"
   "Default\ShaderCache"
   "Default\Site Characteristics Database"
   "Default\Sync App Settings"
   "Default\VideoDecodeStats"
   "Default\Workspaces"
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
   "*.db*"
   "*.json"
   "*.tmp"
   "BrowserMetrics*"
   "CrashpadMetrics*"
   "edge_shutdown_ms*"
   "FirstLaunchAfterInstallation"
   "RevisitationBloomfilter"
   "Safe Browsing *"
   "Variations"
   "Default\*.bak"
   "Default\*.json"
   "Default\*.old"
   "Default\*.tmp"
   "Default\BookmarkMergedSurfaceOrdering"
   "Default\BrowsingTopic*"
   "Default\DashTrackerDatabase"
   "Default\DIPS*"
   "Default\ExtensionActivity*"
   "Default\favorites_diagnostic.log"
   "Default\heavy_ad_intervention_opt_out.db*"
   "Default\HubApps*"
   "Default\InterestGroups"
   "Default\load_statistics.db*"
   "Default\MediaDeviceSalts"
   "Default\Network\Reporting and NEL"
   "Default\Network\SCT Auditing Pending Reports"
   "Default\Network\Sdch Dictionaries"
   "Default\PreferredApps"
   "Default\PrivateAggregation"
   "Default\Reporting and NEL"
   "Default\SCT Auditing Pending Reports"
   "Default\Sdch Dictionaries"
   "Default\Shared*"
   "Default\SiteList.xml"
   "Default\uu_host_config"
   "Default\WebAssistDatabase"
#  The browser’s functionality breaks down in many ways; uncomment it if privacy is more important than data loss.
#   "*-journal"
#   "Last *"
#   "Default\*.db"
#   "Default\*.ldb"
#   "Default\*-journal"
#   "Default\Affiliation Database"
#   "Default\Device Bound Sessions"
#   "Default\Extension State\*.log"
#   "Default\Extension State\*.ldb"
#   "Default\File System\Origins\*.log"
#   "Default\Last Session*"
#   "Default\Last Tabs*"
#   "Default\Login Data For Account"
#   "Default\Local Storage\leveldb\*.ldb"
#   "Default\LOCK*"
#   "Default\log"
#   "Default\log.old"
#   "Default\MANIFEST-*"
#   "Default\Network *"
#   "Default\Network\*-journal"
#   "Default\Network\Network*"
#   "Default\Network\Trust Tokens"
#   "Default\Network\TransportSecurity"
#   "Default\ServerCertificate"
#   "Default\Session Storage\*"
#   "Default\TransportSecurity"
#   "Default\trust*"
#   "Default\Shortcuts"
#   "Default\Top Sites*"
#   "Default\Visited Links*"
#   "Default\Vpn Tokens*"
#   "Default\WebStorage\*-journal"
#   "Default\WebStorage\QuotaManager*"
)

$DelReg = @( # Registry data that is deleted after the browser is closed.
   "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Edge"
   "HKEY_CURRENT_USER\SOFTWARE\Microsoft\EdgeUpdate"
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
   "AdSelectionAttestationsPreloaded"
   "BHO"
   "Dictionaries"
   "EBWebView"
   "edge_feedback"
   "edge_game_assist"
   "identity_proxy"
   "Installer"
   "MEIPreload"
   "PdfPreview"
   "Trust Protection Lists"
   "WidevineCdm"
   "VisualElements"
   "concrt140.dll"
   "cookie_exporter.exe"
   "Copilot.dat"
   "copilot*.pak"
   "delegatedWebFeatures.sccd"
   "dual_engine_adapter_x64.dll"
   "dual_engine_adapter_x86.dll"
   "dxcompiler.dll"
   "dxil.dll"
   "Edge.dat"
   "EdgeWebView.dat"
   "elevated_tracing_service.exe"
   "elevation_service.exe"
   "eventlog_provider.dll"
   "identity_helper.exe"
#   "learning_tools.dll"
   "microsoft_shell_integration.dll"
   "mip_core.dll"
   "mip_core_gn.dll"
   "mip_protection_sdk.dll"
   "mscopilot.exe"
   "msedge.dll.sig"
   "msedge.exe.sig"
   "msedge_proxy.exe"
   "msedge_pwa_launcher.exe"
   "msedge_wer.dll"
   "msedgewebview2.exe"
   "msedgewebview2.exe.sig"
   "msvcp140.dll"
   "msvcp140_codecvt_ids.dll"
   "notification_helper.exe"
   "oneauth.dll"
   "oneds.dll"
   "onnxruntime.dll"
   "onramp.dll"
   "prefs_enclave_x64.dll"
   "pwahelper.exe"
   "show_third_party_software_licenses.bat"
   "telclient.dll"
   "textInputMethod.sccd"
   "uc_connector.exe"
   "vccorlib140.dll"
   "vcruntime140.dll"
   "vcruntime140_1.dll"
   "wdag.dll"
   "webview2_integration.dll"
   "wns_push_client.dll"
   "Locales\*FEMININE.pak"
   "Locales\*MASCULINE.pak"
   "Locales\*NEUTER.pak"
   "Locales\copilot*.pak"
   "Locales\af.pak"
   "Locales\am.pak"
   "Locales\ar.pak"
   "Locales\as.pak"
   "Locales\az.pak"
   "Locales\bg.pak"
   "Locales\bn-IN.pak"
   "Locales\bs.pak"
   "Locales\ca.pak"
   "Locales\ca-Es-VALENCIA.pak"
   "Locales\cs.pak"
   "Locales\cy.pak"
   "Locales\da.pak"
   "Locales\de.pak"
   "Locales\el.pak"
   "Locales\en-GB.pak"
   "Locales\es.pak"
   "Locales\es-419.pak"
   "Locales\et.pak"
   "Locales\eu.pak"
   "Locales\fa.pak"
   "Locales\fi.pak"
   "Locales\fil.pak"
   "Locales\fr.pak"
   "Locales\fr-CA.pak"
   "Locales\ga.pak"
   "Locales\gd.pak"
   "Locales\gl.pak"
   "Locales\gu.pak"
   "Locales\he.pak"
   "Locales\hi.pak"
   "Locales\hr.pak"
   "Locales\hu.pak"
   "Locales\id.pak"
   "Locales\is.pak"
   "Locales\it.pak"
   "Locales\ja.pak"
   "Locales\ka.pak"
   "Locales\kk.pak"
   "Locales\km.pak"
   "Locales\kn.pak"
   "Locales\ko.pak"
   "Locales\kok.pak"
   "Locales\lb.pak"
   "Locales\lo.pak"
   "Locales\lt.pak"
   "Locales\lv.pak"
   "Locales\mi.pak"
   "Locales\mk.pak"
   "Locales\ml.pak"
   "Locales\mr.pak"
   "Locales\ms.pak"
   "Locales\mt.pak"
   "Locales\nb.pak"
   "Locales\ne.pak"
   "Locales\nl.pak"
   "Locales\nn.pak"
   "Locales\or.pak"
   "Locales\pa.pak"
   "Locales\pl.pak"
   "Locales\pt-BR.pak"
   "Locales\pt-PT.pak"
   "Locales\qu.pak"
   "Locales\ro.pak"
   "Locales\sk.pak"
   "Locales\sl.pak"
   "Locales\sq.pak"
   "Locales\sr.pak"
   "Locales\sr-Cyrl-BA.pak"
   "Locales\sr-Latn-RS.pak"
   "Locales\sv.pak"
   "Locales\ta.pak"
   "Locales\te.pak"
   "Locales\th.pak"
   "Locales\tr.pak"
   "Locales\tt.pak"
   "Locales\ug.pak"
   "Locales\uk.pak"
   "Locales\ur.pak"
   "Locales\vi.pak"
   "Locales\zh-CN.pak"
   "Locales\zh-TW.pak"
)

$Trash = @( # Folders and files outside the profile that should be deleted after closing the browser.
   "$env:AppData\Edge*"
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

if ($Bitness -ne 'x86') {$Bitness = 'x64'}

$BrowserName = $(switch ($Edition) {
   1 {'MSEdge Beta'; $product = 'Beta'}
   2 {'MSEdge Dev'; $product = 'Dev'}
   3 {'MSEdge Canary'; $product = 'Canary'}
   default {'MSEdge'; $product = 'Stable'}
})+" $Bitness"

$ExeName = 'msedge.exe'

if (-not $ProxyPath) {$ProxyPath = "$scriptPath\opera-proxy.windows-amd64.exe"}

if (-not $ConfigData) {$ConfigData = "%app%\..\Profile"}
$profilePath = [IO.Path]::GetFullPath([IO.Path]::Combine($AppPath, $($ConfigData -replace '%app%','.')))

if ($ConfigCache -ne 'nul') {
   if (-not $ConfigCache) {$ConfigCache = "%app%\..\Cache"}
   $cachePath = [IO.Path]::GetFullPath([IO.Path]::Combine($AppPath, $($ConfigCache -replace '%app%','.')))
}

if ($VersionDll -eq 0) {
   $DllPath = $SetDllPath
} elseif ($DllPath -and "$(Split-Path -Parent $DllPath)\chrome-windows-$Bitness.zip" -ne $DllPath) {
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
$Script:MutexName = "Global\MsedgePortable_$hash"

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
      'AAABAAEAECAAAAEAIABoBAAAFgAAACgAAAAQAAAAIAAAAAEAIAAAAAAAQAQA'
      'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA1HgAnNN5BPTTeQP/'
      'zHYF/7tqCP+tYwv/o10S+ZJOD50AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADU'
      'eAA81HgA9tR5Af/SeAP/qV0K/5RQDP+QTQ3/kE4N/5JOD/+STg//kE0Q9o9M'
      'EDwAAAAAAAAAAAAAAADUeAA81HgA/tR5Af/VewL/p10K/5RQDP+STwz/lVEO'
      '/5hSDv+WUA//lE8P/5FOEP+PTBD+jUsRPAAAAAAAAAAA1HgA9tR5Af/VewL/'
      'xHAF/5VQDP+UUAz/llEM/5pTDv+YUg77llAP3JRPD8CRThDvj0wQ+41LEfYA'
      'AAAA1HgAnNV5Af/VewL/1nwD/7dpB/+WUQz/lFAM/5xUDf6aUw6cAAAAAAAA'
      'AAAAAAAAAAAAAAAAAACNSxFXAAAAANV5Ae/VewL/1n0D/9d/Bf+tYwr/llEM'
      '/5dSDP6dVQ1XAAAAAIW+NjyGvzevacE/51fDRe9NyEyvQM5UPAAAAADVewL/'
      '1n0E/9d/Bf/XgQf/u24J/5RQDP+ZUw3CAAAAAAAAAACavzPniL83/4DCO/9m'
      'w0L/UM1Q/0XRVv461FtX1X0E/9d/Bf/XgQf/2IQI/9aDCv+TUAv/mFINcwAA'
      'AAAAAAAAm78znJLBN/+Nxjz/Z8pI/2PRT/9S11n/QNdd79uMD//WgAf/2IQJ'
      '/9mGCv/aiQz/wHUO/4tLC8cAAAAAAAAAAMWxN92XxDj/jck//4XORf9v1E//'
      'VdZX/0zdX//fnB3/0X8J/9mHC//biQ3/3IwP/92PEf/OhRP/0o4fodyXGMHI'
      'rCT/pcc3/5HLQP+H00r/b9RP/2LgXf9M5Gb/6q8s/cWDEP/Vhg3/24wP/92P'
      'Ef/ekhP/35YW/92XGP/JlRv/0cIq/7/EMP+qyzv/jtVK/4DcU/9o4V3/WOZl'
      '//e8MJzzvTD/15we/8mHE//QiRL/0YsV/8eOGP/NpyH/0cIq/9HCKv/BxzL/'
      'tM08/5rUR/+M21D/aetn/1rubdwAAAAA9r0x9vO+Mv/svzD/58Aw/+DBLv/X'
      'wSv/0sIq/9HCKv/LxzH/vsw4/6rUQ/+a203/fuZe/23qZf9h7208AAAAAPi+'
      'MzzzvjL+778y/+jAMf/hwS//28It/9bELv/SxC3/z8Yw/8bKNv+r1kb/qdlJ'
      '/4jmXf926mScAAAAAAAAAAAAAAAA+L40PPW/NPbwwDT/5cEx/97DMf/WxC7/'
      '0sYw/8/GMP/DzTr/utJA/6TbTP6W4lacAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
      'AAAA8sA1nOvCNO/lwjP/18Yy/9XHNP/OzDn/wtE/9rbVRMCp20wfAAAAAAAA'
      'AAAAAAAA8A8AAMADAACAAQAAgAEAAAB9AAAAgQAAAYAAAAGAAAABgAAAAAAA'
      'AAAAAAAAAAAAgAAAAIABAADAAwAA8AcAAA=='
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
      [string]$Method,
      [int]$Timeout = 10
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
            $task = if ($Method -eq 'POST') {
               $client.PostAsync($uri,$null)
            } else {
               $client.GetAsync($uri,[System.Net.Http.HttpCompletionOption]::ResponseHeadersRead,$cts.Token)
            }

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
            Write-Host "$_.Exception.Message" @red
            Show-Balloon -Message "Failed response $($uri.Host), try again..." -MessageType "Warning"
            if ($i -lt 3) {Start-Sleep -Seconds $(3*$i)}
         } finally {
            if ($task) {$task.Dispose(); $task = $null}
         }
      }
   } catch {
      Write-Host "$_.Exception.Message" @red
   } finally {
      if ($cts) {$cts.Dispose()}
      if ($response) {
         try {$response.Dispose()} catch {}
         $response = $null
      }
   }
   return $null
}

# Obtaining the version number
Function Get-LatestVersion {
   if (-not (Test-DNS)) {$Script:checkError = $true; return $false}
   Write-Host "Get-LatestVersion..."
   $Script:TrayIcon.Text = "Checking updates..."

   $api = 'https://edgeupdates.microsoft.com/api/products'
   Write-Host "Request GET:  $api"

   try {
      $response = Make-NetRequest -Url $api
      if (-not $response) {throw 'HTTP-response is NULL'}
      $jsonProducts = $response.Content.ReadAsStringAsync().Result | ConvertFrom-Json
      $Script:latest = (
         ($jsonProducts | Where-Object Product -eq $product).releases |
         Where-Object Platform -eq 'Windows' | Where-Object Architecture -eq $Bitness
      ).ProductVersion | ForEach-Object {[version]$_} | Sort-Object | Select-Object -Last 1
      if (-not $latest) {throw 'latest is NULL'}
   } catch {
      Write-Host "$_.Exception.Message" @red
      Show-Balloon -Message "Error check version" -MessageType "Error"
      $Script:checkError = $true
      return $false
   } finally {
      if ($response) {$response.Dispose()}
   }

   Write-Host "Latest:       v$latest"
   return $true
}

# Version comparison, download link
Function Check-NewVersion {
   if (-not (Get-LatestVersion)) {return $false}

   Set-FileVar -Name "lastcheck" -Value $(Get-Date -Format 'ddMMyyyy')

   try {
      $Script:current = [System.Diagnostics.FileVersionInfo]::GetVersionInfo("$AppPath\$ExeName").FileVersionRaw
   } catch {
      $Script:current = $null
   }

   if ($latest -le $current) {
      Write-Host "Installed:    v$current - no update required"
      return $false
   } elseif ($current -ne $null) {
      Write-Host "Installed:    v$current - update is available"
      $script:instmode = 'Update'
   } else {
      Write-Host "New install"
      $script:instmode = 'Install'
   }

   $url = 'https://msedge.api.cdp.microsoft.com/api/v1.1/internal/contents/Browser/namespaces/Default/names/'
   $url = $url+'msedge-'+$product+'-win-'+$Bitness+'/versions/'+$latest+'/files?action=GenerateDownloadInfo&foregroundPriority=true'

   Write-Host "Request POST: $url"
   try {
      $response = Make-NetRequest -Url $url -Method POST
      if (-not $response) {throw 'HTTP-response is NULL'}
      $jsonLinks = $response.Content.ReadAsStringAsync().Result | ConvertFrom-Json
      $Script:distrLink = ($jsonLinks | Where-Object FileId -eq "MicrosoftEdge_$($Bitness)_$($latest).exe").Url
      if (-not $distrLink) {throw 'distrLink is NULL'}
   } catch {
      Write-Host "$_.Exception.Message" @red
      Show-Balloon -Message "Error parsing link to download" -MessageType "Error"
      $Script:checkError = $true
      return $false
   } finally {
      if ($response) {$response.Dispose()}
   }
   Write-Host "Link:         $distrLink"

   if ($instmode -eq 'update') {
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
      Show-Balloon -Message "v$latest start install..."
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
      if (-not (Download-File -Source $distrLink -Dest "$tmpdir\edge.exe" -Text $Latest -Pbar $true)) {throw}
      Write-Host "Download installer: OK" @green

      # 7-Zip
      if (-not [IO.File]::Exists("$7zpath")) {
          $7zpath = "$tmpdir\7zr.exe"
          if (-not (Download-File -Source "https://github.com/ip7z/7zip/releases/latest/download/7zr.exe" -Dest $7zpath)) {throw}
          Write-Host "Download 7-zip: OK" @green
      }

      # setdll.7z
      if (-not [IO.File]::Exists("$SetDllPath")) {
          $SetDllPath = "$tmpdir\setdll.7z"
          $setdllUrl = "https://github.com/Bush2021/chrome_plus/releases/latest/download/setdll.7z"
          if (-not (Download-File -Source $setdllUrl -Dest $SetDllPath)) {throw}
          Write-Host "Download setdll.7z: OK" @green
      }

      # chrome-windows-x86/x64.zip
      if (-not [IO.File]::Exists("$DllPath")) {
         if ($VersionDll -eq 0) {
            $DllPath = $SetDllPath
         } else {
            $DllPath = "$tmpdir\version.zip"
            $dllUrl = "https://github.com/ca-x/vivaldi_plus/releases/latest/download/chrome-windows-$Bitness.zip"
            if (-not (Download-File -Source $dllUrl -Dest $DllPath)) {throw}
            Write-Host "Download chrome-windows-$Bitness.zip: OK" @green
         }
      }

      Show-Balloon -Message "Unpack and copy files..."

      # Unpacking
      &($7zpath) e -aoa "$tmpdir\edge.exe" "MSEDGE.7z" -o"$tmpdir" | Out-Null
      if ($LASTEXITCODE -ne 0) {
         Show-Balloon -Message "Error unpack installer" -MessageType "Error"
         throw 'Error unpack installer'
      }
      Write-Host "Unpack installer: OK" @green

      &($7zpath) x -t7z -aoa "$tmpdir\MSEDGE.7z" "Chrome-bin\" -o"$tmpdir" | Out-Null
      if ($LASTEXITCODE -ne 0) {
         Show-Balloon -Message "Error unpack MSEDGE.7z" -MessageType "Error"
         throw 'Error unpack MSEDGE.7z'
      }
      Write-Host "Unpack MSEDGE.7z: OK" @green

      &($7zpath) e -t7z -aoa "$SetDllPath" $("setdll-"+$Bitness+".exe") -o"$tmpdir" | Out-Null
      if ($LASTEXITCODE -ne 0) {
         Show-Balloon -Message "Error unpack setdll.7z" -MessageType "Error"
         throw 'Error unpack setdll.7z'
      }
      Write-Host "Unpack setdll.7z: OK" @green

      $maindir = (Get-ChildItem $tmpdir -Recurse -Filter msedge.dll -ea 0 | Select-Object -First 1).Directory.Name
      if (-not $maindir) {
         Show-Balloon -Message "Error unpack files" -MessageType "Error"
         throw 'Not found msedge.dll'
      }

      if ($VersionDll -eq 0) {
         &($7zpath) e -t7z -aoa "$DllPath" $("version-"+$Bitness+".dll") -o"$tmpdir\Chrome-bin\$maindir" | Out-Null
         if ($LASTEXITCODE -ne 0) {
            Show-Balloon -Message "Error unpack setdll.7z" -MessageType "Error"
            throw 'Error unpack setdll.7z'
         }
         Write-Host "Unpack setdll.7z: OK" @green
      } else {
         try {
            Add-Type -Assembly System.IO.Compression.FileSystem -ErrorAction Stop
            [System.IO.Compression.ZipFile]::ExtractToDirectory($DllPath, "$tmpdir\Chrome-bin\$maindir")
            Rename-Item -Path "$tmpdir\Chrome-bin\$maindir\version.dll" -newName $('version-'+$Bitness+'.dll')
            Write-Host "Unpack chrome-windows-$Bitness.zip: OK" @green
         } catch {
            Show-Balloon -Message "Error unpack chrome-windows-$Bitness.zip" -MessageType "Error"
            throw $_
         }
      }

      # Inject
      $setdll = $tmpdir+'\setdll-'+$Bitness+'.exe'
      $setdllarg = '/d:version-'+$Bitness+'.dll',$ExeName
      Start-Process -FilePath $setdll -ArgumentList $setdllarg -NoNewWindow -WorkingDirectory "$tmpdir\Chrome-bin\$maindir" -Wait -ea 1
      if ([IO.File]::Exists("$tmpdir\Chrome-bin\$maindir\$ExeName#")) {
         Show-Balloon -Message "Error inject version.dll" -MessageType "Error"
         throw 'Error inject version.dll'
      }
      Write-Host "Inject version.dll: OK" @green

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
         "$ExeName~"
         'config.ini.example'
         'config.ini.example.zh-CN'
      )

      $excludeList | ForEach-Object {
         $excludePath = "$tmpdir\Chrome-bin\$maindir\$_"
         Get-Item -Path $excludePath -ea 0 | Remove-Item -Recurse -Force -ea 0
      }

      if (-not [IO.Directory]::Exists($AppPath)) {
         [IO.Directory]::CreateDirectory($AppPath) | Out-Null
         Write-Host "Create folder $($AppPath): OK" @green
      }

      Copy-Item -Path "$tmpdir\Chrome-bin\$maindir\*" -Destination $AppPath -Recurse -Force

      Get-ChildItem -Path $AppPath -Force -ea 0 | Where-Object {
         ($nodel -notcontains $_.Name) -and
         -not (Test-Path -LiteralPath (Join-Path "$tmpdir\Chrome-bin\$maindir" $_.Name))
      } | Remove-Item -Recurse -Force -ea 0

      Write-Host "$instmode files in $($AppPath): OK" @green

      Get-Item -Path "$scriptPath\*_backup_*.zip" -ea 0 |
         Sort-Object LastWriteTime -Descending |
         Select-Object -skip 2 | ForEach-Object {
         $_.Delete()
      }

      if ([IO.Directory]::Exists($profilePath)) {
         if ($Backup) {
            $backupName = "$current"+'_backup_'+"$(Get-Date -Format 'ddMMyyyy_HHmmss')"+'.zip'
            try {
               Add-Type -Assembly System.IO.Compression.FileSystem -ErrorAction Stop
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

# New profile
Function Create-Profile {
   Write-Host "Create-Profile..."

   $localStateContent = @(
     '{"background_mode":{"enabled":false},"browser":{"enabled_labs_experiments":["edge-autoplay-user-setting-block-o'
     'ption@1","ignore-gpu-blocklist","smooth-scrolling@2"]},"edge":{"perf_center":{"efficiency_mode_v2_is_active":fa'
     'lse,"perf_game_mode":true,"performance_mode":0,"performance_mode_is_on":true,"performance_mode_toggled":true}},'
     '"experimentation_and_configuration_service_control":2,"fire_local_softlanding_notification":false,"fre":{"has_u'
     'ser_committed_selection_to_import_during_fre":false,"has_user_completed_fre":true,"has_user_seen_fre":true,"oem'
     '_bookmarks_set":true,"screens":["Microsoft.NewProfileFRE.ScreenId.SyncSignin"],"soft_landing_bubble":{"bubble_r'
     'esponse":0,"has_user_seen_bubble":true,"is_bubble_triggered":0}},"hardware_acceleration_mode_previous":true,"is'
     '_dsp_recommended":false,"phoenix":{"rounded_frame_enabled":false},"profile":{"info_cache":{"Default":{"avatar_i'
     'con":"chrome://theme/IDR_PROFILE_AVATAR_20","background_apps":false,"edge_account_first_name":"","edge_account_'
     'last_name":"","edge_account_oid":"","edge_account_tenant_id":"","edge_account_type":0,"edge_kids_mode":false,"e'
     'dge_test_on_premises":false,"edge_wam_aad_for_app_account_type":0,"force_signin_profile_locked":false,"gaia_giv'
     'en_name":"","gaia_id":"","gaia_name":"","hosted_domain":"","is_consented_primary_account":false,"is_ephemeral":'
     'false,"is_omitted_from_profile_list":false,"is_using_default_avatar":true,"is_using_default_name":true,"local_a'
     'uth_credentials":"","managed_user_id":"","metrics_bucket_index":1,"name":"Default","shortcut_name":"Profile 1",'
     '"signin.with_credential_provider":false,"user_name":""}},"last_active_profiles":[],"metrics":{"next_bucket_inde'
     'x":2}},"profile_network_context_service":{"http_cache_finch_experiment_groups":"None None None"},"site_safety_s'
     'ervices":{"enabled":false},"smartscreen":{"enabled":true,"pua_protection_enabled":false},"startup_boost":{"defa'
     'ult_last_launch":true,"enabled":false},"subresource_filter":{"ruleset_version":{"checksum":0,"content":"","form'
     'at":0}}}'
   ) -join ''

   $preferencesContent = @(
     '{"alternate_error_pages":{"backup":true,"enabled":false},"autocomplete":{"retention_policy_last_version":114},"'
     'autofill":{"autostuff_enabled":false,"credit_card_enabled":false,"custom_data_enabled":false,"orphan_rows_remov'
     'ed":true,"profile_enabled":false},"bookmark_bar":{"show_on_all_tabs":false,"show_only_on_ntp":true},"browser":{'
     '"available_dark_theme_options":"All","clear_data":{"download_history":true,"edge_uwp_browsing_data":true,"form_'
     'data":true,"mf_protected_media_data":true,"on_exit_succeeded":true,"passwords":true,"site_settings":true,"time_'
     'period":4},"clear_data_on_exit":{"cache":true,"download_history":true,"form_data":true,"hosted_apps_data":false'
     ',"passwords":false},"enable_text_prediction_v2":false,"has_seen_welcome_page":false,"should_reset_check_default'
     '_browser":false,"show_discover_toolbar_button":false,"show_hub_app_in_sidebar_buttons":{"0c835d2d-9592-4c7a-8d0'
     'a-0e283c9ad3cd":3,"2354565a-f412-4654-b89c-f92eaa9dbd20":0,"523b5ef3-0b10-4154-8b62-10b2ebd00921":3,"64be4f9b-3'
     'b81-4b6e-b354-0ba00d6ba485":3,"8682d0fa-50b3-4ece-aa5b-e0b33f9919e2":3,"8ac719c5-140b-4bf2-a0b7-c71617f1f377":3'
     ',"92f1b743-e26b-433b-a1ec-912d1f0ad1fa":3,"96defd79-4015-4a32-bd09-794ff72183ef":3,"9ce3c9c2-462f-4cc9-bbd7-57d'
     '656445be0":3,"cd4688a9-e888-48ea-ad81-76193d56b1be":0},"show_hub_apps_tower":false,"show_hub_popup_on_download_'
     'start":true,"show_hubapps_personalization":false,"show_sidebar_notification":false,"show_sidebar_notification_p'
     'referred":false,"show_tab_preview":false,"show_text_in_pill":false,"show_toolbar_bookmarks_button":false,"show_'
     'toolbar_browser_essentials_button":0,"show_toolbar_citations_button":false,"show_toolbar_collections_button":fa'
     'lse,"show_toolbar_downloads_button":true,"show_toolbar_performance_button":0,"show_toolbar_share_button":false,'
     '"show_toolbar_vertical_tabs_button":false,"toolbar_browser_essentials_button_pinned":false,"toolbar_extensions_'
     'hub_button_visibility":0,"underside_chat_bing_signed_in_status":false,"window_placement":{"bottom":640,"left":3'
     '2,"maximized":true,"right":1024,"top":32}},"browser_essentials":{"show_hub_fre":false,"show_safety_fre":false},'
     '"caretbrowsing":{"enabled":false},"collections":{"fre_seen":true},"credentials_enable_autofill_passwords":false'
     ',"credentials_enable_autosignin":false,"credentials_enable_service":false,"download":{"allow_office_viewer_for_'
     'download":false,"default_directory":"C:\\Downloads","directory_upgrade":true,"prompt_for_download":true},"dual_'
     'engine":{"shared_cookie_data":{},"sitelist_data":{},"sitelist_location":"","sitelist_version":""},"edge":{"show'
     '_minimised_pip_overlay":true,"vertical_tabs":{"feedback_do_not_show":true,"first_opened2":true,"hide_titlebar":'
     'false,"opened":false}},"edge_enhance_images_enabled":false,"edge_follow_enabled":false,"edge_follow_notificatio'
     'n_enabled":false,"edge_quick_search":{"show_mini_menu":false,"show_smart_actions_in_full_menu":true},"edge_rewa'
     'rds":{"opened_via_prototocol_launch":false,"show":false},"edge_shopping_assistant_enabled":false,"edge_tab_serv'
     'ices_enabled":false,"edge_underside_triggering_enabled":false,"extensions":{"ui":{"developer_mode":true}},"fami'
     'ly_safety":{"activity_reporting_enabled":false,"web_filtering_enabled":false},"localsuggest":{"enabled":false},'
     '"media":{"edge_autoplay_behavior":2,"engagement":{"schema_version":4}},"ntp":{"background_image_type":"off","en'
     'able_prerender":false,"hide_default_top_sites":true,"layout_mode":3,"news_feed_display":"off","num_personal_sug'
     'gestions":1,"quick_links_options":0,"show_greeting":false,"show_image_of_day":false,"show_settings":false,"show'
     '_top_sites":false,"user_nurturing":[{"key":"campaigns","value":[]},{"key":"meta","value":{"campaignsDataMigrati'
     'onDoneTs":1613484653685}}]},"payments":{"can_make_payment_enabled":false},"previews":{"litepage":{"user-needs-n'
     'otification":false},"offline_helper":{"available_pages":{}}},"profile":{"avatar_bubble_tutorial_shown":2,"avata'
     'r_index":20,"content_settings":{"exceptions":{},"pref_version":1},"exit_type":"Normal","exited_cleanly":true,"h'
     'as_seen_signin_fre":true,"icon_version":15,"managed_user_id":"","name":"1","password_manager_onboarding_state":'
     '1,"were_old_google_logins_removed":true},"reset_prepopulated_engines":false,"signin":{"DiceMigrationComplete":t'
     'rue,"allowed":true},"translate":{"enabled":false},"try_collections_first_time":true,"unified_consent":{"migrati'
     'on_state":10},"user_experience_metrics":{"personalization_data_consent_enabled":false,"personalization_data_con'
     'sent_enabled_last_known_value":false}}'
   ) -join ''

   try {
      [IO.Directory]::CreateDirectory("$profilePath\Default") | Out-Null
      Write-Host " ---> $($profilePath.Split('\')[-1])\Default"

      # Saving Preferences and Local State data in UTF-8 encoding without BOM and without a newline at the end.
      $localState = Join-Path $profilePath "Local State"
      [System.IO.File]::WriteAllText($localState, $localStateContent, (New-Object System.Text.UTF8Encoding $false))
      Write-Host " ---> $($profilePath.Split('\')[-1])\Local State"

      $preferences = Join-Path "$profilePath\Default" "Preferences"
      [System.IO.File]::WriteAllText($preferences, $preferencesContent, (New-Object System.Text.UTF8Encoding $false))
      Write-Host " ---> $($profilePath.Split('\')[-1])\Default\Preferences"
      Write-Host "New profile: Done" @green
   } catch {
      Write-Host "$_.Exception.Message" @red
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
   if ($ShowConsole) {Set-ConsoleWindow -State 'Restore'} else {Set-ConsoleWindow -State 'Hide'}
} catch {
   Write-Host "$_.Exception.Message" @red
}

if ($RunMode -eq 1) {
   Write-Host "Run mode: only start browser" @yellow
} elseif ($RunMode -eq 2) {
   Write-Host "Run mode: only check update" @yellow
}

Write-Host                   "Initialize variables..."
Write-Host                   "Script:       $scriptName"  @darkcyan
Write-Host                   "App:          $AppPath"     @darkcyan
Write-Host                   "Browser:      $BrowserName" @darkcyan
if ($UseProxy) {Write-Host   "Proxy:        $ProxyPath"   @darkcyan}
Write-Host                   "Profile:      $profilePath" @darkcyan
if ($cachePath) {Write-Host  "Cache:        $cachePath"   @darkcyan}
if ($7zpath) {Write-Host     "7z:           $7zpath"      @darkcyan}
if ($DllPath) {Write-Host    "Dll:          $DllPath"     @darkcyan}
if ($SetDllPath) {Write-Host "SetDll:       $SetDllPath"  @darkcyan}
Write-Host                   "Mutex:        $MutexName"   @darkcyan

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
      $dllInfo = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($($AppPath+'\version-'+$Bitness+'.dll')).FileDescription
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

