[CmdletBinding()]
param(
    [string]$Pak,
    [string]$Output
)
# ====================== НАСТРОЙКИ ======================
# Браузер: 'chromium' (обычный Chromium/Chrome), 'chromium-gost' (Chromium-Gost) или 'turbo' (портабельный Turbo).
# Для Turbo путь к resources.pak обычно: c:\progr\turbo\App\resources.pak
$Browser = 'turbo'
# Автоматически заменить resources.pak после создания патча:
# $false — только создать resources.patched.pak, без автоматической замены.
# $true  — оригинал станет resources.pak.bak, патч займёт его место.
# Перед запуском с $true полностью закройте браузер!
$InstallImmediately = $true

# Предпочтительная минимальная ширина карточки в CSS-пикселях.
# Меньше число — больше колонок; в очень узком окне карточка может сузиться.
$CardWidth = 350

# Максимальное количество колонок. На узком экране их будет меньше.
$MaxColumns = 4

# Расстояние между карточками по горизонтали и вертикали, в CSS-пикселях.
# 0 — без промежутков; например, 8 — компактнее, 16 — просторнее.
$RowGap = 10

# Отступ между краем страницы списка и карточками, в CSS-пикселях.
# 0 — без внешних полей; например, 8 — уже, 24 — шире.
$PagePadding = 16

# $true — при двух и более колонках карточки одинаковой высоты.
# В одной колонке каждая карточка имеет высоту по содержимому.
# $false — высота строк зависит от содержимого и при нескольких колонках.
# При $true длинное предупреждение может увеличить все карточки списка.
$EqualCardHeight = $true

# Минимальная высота карточки при 2 и более колонках, CSS-пиксели.
# В одной колонке минимум не применяется: высота определяется содержимым.
# Карточка может вырасти для предупреждений и кнопок. Допустимо 80–400.
$MinCardHeight = 160

# Расстояние между кнопками разработчика в верхней строке, CSS-пиксели.
$ToolbarButtonGap = 8

# Минимальная ширина окна в CSS-пикселях для кнопок в верхней строке.
# 0 — автоматически: 1200 для текста, около 550 для режима значков.
# Можно задать порог вручную: 1000–3000 для текста, 550–3000 для значков.
# Масштаб браузера и Windows влияет на соответствие физическим пикселям.
$ToolbarInlineMinWidth = 0

# Максимальная ширина раскрытого поиска в узком режиме, CSS-пиксели (200–1200).
# При меньшей доступной ширине поле занимает оставшееся место до переключателя.
$ToolbarSearchMaxWidth = 420

# Верхние кнопки разработчика: 0 — штатные названия, 1 — свои названия,
# 2 — значки. Для режима 1 введите свои строки в одинарных кавычках;
# одинарную кавычку внутри текста удваивайте: 'Загрузить'' ещё'.
$ToolbarButtonStyle = 2
$ToolbarLoadText = 'Загрузить'
$ToolbarPackText = 'Упаковать'
$ToolbarUpdateText = 'Обновить'

# Нижние кнопки «Сведения» / «Удалить»: 0 — текст, 1 — значки.
# При режиме 0 действует $DetailsRemoveAsLinks; при режиме 1 он игнорируется.
$CardButtonStyle = 1

# Штатная кнопка просмотра ошибок/предупреждений на карточке:
# 0 — штатная надпись «Ошибки» или «Предупреждения» в зависимости от данных;
# 1 — всегда надпись «Ошибки» (реальное содержимое при этом не меняется);
# 2 — свой значок $ErrorsIcon. В подсказке сохраняется штатный тип сообщения.
$ErrorsButtonStyle = 2

# Общий параметр для всех изменённых стандартных кнопок в режиме значков.
# $false — убрать рамку кнопок разработчика, «Сведения»/«Удалить» и кнопки
# ошибок/предупреждений (если для них включены значки); $true — оставить.
# Кольцо клавиатурного фокуса сохраняется.
$IconButtonsOutline = $false

# Рамка кнопки ошибок/предупреждений в текстовом режиме (ErrorsButtonStyle 0/1).
# В режиме значка используется общий параметр $IconButtonsOutline.
$ErrorsButtonOutline = $false

# Расстояние между «Удалить» и дополнительными действиями, а также между
# самими действиями (сайт, магазин/папка, настройки):
# 0 — области кнопок вплотную; 1 — использовать $QuickLinkGap.
$QuickLinkSpacingMode = 1
# Промежуток в CSS-пикселях при режиме 1. Допустимо 0–30.
# Между рисунками может быть больше: внутри кнопки остаётся область нажатия.
$QuickLinkGap = 4

# Размер значков: сведения, удаление, ошибки и 3 кнопки разработчика.
# Допустимо 12–48 CSS-пикселей. Область нажатия может быть больше значка.
$ActionIconSize = 24
# Быстрые действия: $true — показывать, $false — скрывать.
$ShowIncognito = $true       # Доступ в режиме инкогнито.
$ShowFileAccess = $true      # Доступ к локальным файлам.
$ShowErrorCollection = $false # Сбор ошибок.
$ShowOptionsLink = $true     # Значок настроек расширения (при наличии).
$ShowWebsiteLink = $true     # Значок сайта разработчика (при наличии).
$ShowStoreLink = $true       # Ссылка на магазин, когда браузер сообщил адрес.

# Распакованные расширения:
# 0 — скрыть источник; 1 — «Загружено из: путь»; 2 — значок папки.
$UnpackedSourceStyle = 2

# Магазин (если $ShowStoreLink = $true):
# 0 — скрыть; 1 — «Загружено из: магазина»; 2 — значок магазина.
# Адрес магазина берётся из данных браузера и может вести не в магазин Cent.
$StoreLinkStyle = 2

# $true — «Сведения» и «Удалить» выглядят как текстовые ссылки.
# $false — обычные компактные кнопки. Обработчики и подтверждение удаления сохраняются.
$DetailsRemoveAsLinks = $false

# Режим левого меню (кнопка видна в обоих режимах):
# 1 — боковое меню скрыто, кнопка открывает его поверх страницы.
# 2 — в широком окне панель открыта; кнопка скрывает / показывает её.
#     В узком окне автоматически используется выдвижное меню.
$SidebarMode = 1

# Идентификатор на карточке (как и раньше, в режиме разработчика):
# 0 — штатная надпись «Идентификатор: ...» без копирования;
# 1 — короткая надпись «ID: ...» без копирования;
# 2 — только ID, по клику копировать в буфер обмена (подсказка при наведении).
$IdDisplayMode = 2

# Размер значков сайта, папки, магазина и настроек в CSS-пикселях (12–48).
$IconSize = 24

# Дополнительная подстройка значков по горизонтали в CSS-пикселях.
# 0 — автоматическое выравнивание по центру чекбокса;
# отрицательное число сдвигает влево, положительное — вправо (для LTR).
$IconOffsetAdjustment = 0

# Значки можно заменить: вставьте между строками @' и '@ полный SVG или
# одну строку вида data:image/png;base64,... / data:image/svg+xml;base64,...
# Используйте только доверенные изображения. Для изменения цвета вместе с темой
# у SVG укажите stroke="currentColor" или fill="currentColor".
# Эти SVG используются как значки кнопок в выбранных режимах.
# Их можно заменить полным SVG или одной строкой data:image/...;base64,...
# Значок кнопки ошибок/предупреждений для $ErrorsButtonStyle = 2.
$ErrorsIcon = @'
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" stroke-linecap="round" stroke-linejoin="round">
  <style>
    @keyframes alert-wiggle {
      0%, 100% { transform: rotate(0deg); }
      20% { transform: rotate(-9deg); }
      40% { transform: rotate(9deg); }
      60% { transform: rotate(-5deg); }
      80% { transform: rotate(5deg); }
    }
    .warning-sign {
      transform-origin: 12px 18px;
    }
    svg:hover .warning-sign {
      animation: alert-wiggle 0.5s ease-in-out;
    }
  </style>
  <g class="warning-sign">
    <path d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z" />
    <line x1="12" y1="9" x2="12" y2="13" />
    <line x1="12" y1="17" x2="12.01" y2="17" />
  </g>
</svg>
'@
$DetailsIcon = @'
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" stroke-linecap="round" stroke-linejoin="round">
  <style>
    @keyframes dot-jump {
      0%, 100% { transform: translateY(0); }
      40% { transform: translateY(-3px); }
    }
    svg:hover .info-dot {
      animation: dot-jump 0.35s ease-out;
    }
  </style>
  <circle cx="12" cy="12" r="10" />
  <line x1="12" y1="16" x2="12" y2="12" />
  <line class="info-dot" x1="12" y1="8" x2="12.01" y2="8" />
</svg>
'@
$RemoveIcon = @'
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" stroke-linecap="round" stroke-linejoin="round">
  <style>
    .trash-lid {
      transform-origin: 4px 6px;
      transition: transform 0.25s cubic-bezier(0.34, 1.56, 0.64, 1);
    }
    svg:hover .trash-lid {
      transform: rotate(-22deg);
    }
  </style>
  <g class="trash-lid">
    <line x1="3" y1="6" x2="21" y2="6" />
    <path d="M8 6V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2" />
  </g>
  <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6" />
  <line x1="10" y1="11" x2="10" y2="17" />
  <line x1="14" y1="11" x2="14" y2="17" />
</svg>
'@
$ToolbarLoadIcon = @'
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" stroke-linecap="round" stroke-linejoin="round">
  <style>
    .upload-arrow {
      transition: transform 0.25s ease-out;
    }
    svg:hover .upload-arrow {
      transform: translateY(-2px);
    }
  </style>
  <path d="M4 20h16a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2h-7.93a2 2 0 0 1-1.66-.9l-.82-1.2A2 2 0 0 0 7.93 3H4a2 2 0 0 0-2 2v13c0 1.1.9 2 2 2Z" />
  <g class="upload-arrow">
    <line x1="12" y1="16" x2="12" y2="11" />
    <polyline points="9 13 12 10 15 13" />
  </g>
</svg>
'@
$ToolbarPackIcon = @'
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" stroke-linecap="round" stroke-linejoin="round">
  <style>
    .box-lid {
      transition: transform 0.25s cubic-bezier(0.34, 1.56, 0.64, 1);
    }
    svg:hover .box-lid {
      transform: translateY(-2px);
    }
  </style>
  <path class="box-lid" d="M3 5a1 1 0 0 1 1-1h16a1 1 0 0 1 1 1v2a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V5Z" />
  <path d="M5 8v10a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8" />
  <line x1="10" y1="12" x2="14" y2="12" />
</svg>
'@
$ToolbarUpdateIcon = @'
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" stroke-linecap="round" stroke-linejoin="round">
  <style>
    .refresh-icon {
      transform-origin: 12px 12px;
      transition: transform 0.5s cubic-bezier(0.4, 0, 0.2, 1);
    }
    svg:hover .refresh-icon {
      transform: rotate(180deg);
    }
  </style>
  <g class="refresh-icon">
    <path d="M21 12a9 9 0 0 0-9-9 9.75 9.75 0 0 0-6.74 2.74L3 8" />
    <polyline points="3 3 3 8 8 8" />
    <path d="M3 12a9 9 0 0 0 9 9 9.75 9.75 0 0 0 6.74-2.74L21 16" />
    <polyline points="16 16 21 16 21 21" />
  </g>
</svg>
'@

$WebsiteIcon = @'
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" stroke-linecap="round" stroke-linejoin="round">
  <style>
    .ext-arrow {
      transition: transform 0.25s cubic-bezier(0.4, 0, 0.2, 1);
    }
    svg:hover .ext-arrow {
      transform: translate(2px, -2px);
    }
  </style>
  <path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6" />
  <g class="ext-arrow">
    <polyline points="15 3 21 3 21 9" />
    <line x1="10" y1="14" x2="21" y2="3" />
  </g>
</svg>
'@
$FolderIcon = @'
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" stroke-linecap="round" stroke-linejoin="round">
  <style>
    .folder-arrow {
      transition: transform 0.25s ease-out;
    }
    svg:hover .folder-arrow {
      transform: translateY(2px);
    }
  </style>
  <path d="M4 20h16a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2h-7.93a2 2 0 0 1-1.66-.9l-.82-1.2A2 2 0 0 0 7.93 3H4a2 2 0 0 0-2 2v13c0 1.1.9 2 2 2Z" />
  <g class="folder-arrow">
    <line x1="12" y1="10" x2="12" y2="15" />
    <polyline points="9 12 12 15 15 12" />
  </g>
</svg>
'@
$StoreIcon = @'
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" stroke-linecap="round" stroke-linejoin="round">
  <style>
    .chrome-spin {
      transform-origin: 12px 12px;
      transition: transform 0.5s cubic-bezier(0.4, 0, 0.2, 1);
    }
    svg:hover .chrome-spin {
      transform: rotate(120deg);
    }
  </style>
  <circle cx="12" cy="12" r="10" />
  <g class="chrome-spin">
    <circle cx="12" cy="12" r="4" />
    <line x1="21.17" y1="8" x2="12" y2="8" />
    <line x1="3.95" y1="6.06" x2="8.54" y2="14" />
    <line x1="10.88" y1="21.94" x2="15.46" y2="14" />
  </g>
</svg>
'@
$OptionsIcon = @'
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" stroke-linecap="round" stroke-linejoin="round">
  <style>
    .gear-spin {
      transform-origin: 12px 12px;
      transition: transform 0.4s cubic-bezier(0.34, 1.56, 0.64, 1);
    }
    svg:hover .gear-spin {
      transform: rotate(60deg);
    }
  </style>
  <g class="gear-spin">
    <path d="M12.22 2h-.44a2 2 0 0 0-2 2v.18a2 2 0 0 1-1 1.73l-.43.25a2 2 0 0 1-2 0l-.15-.08a2 2 0 0 0-2.73.73l-.22.38a2 2 0 0 0 .73 2.73l.15.1a2 2 0 0 1 1 1.72v.51a2 2 0 0 1-1 1.74l-.15.09a2 2 0 0 0-.73 2.73l.22.38a2 2 0 0 0 2.73.73l.15-.08a2 2 0 0 1 2 0l.43.25a2 2 0 0 1 1 1.73V20a2 2 0 0 0 2 2h.44a2 2 0 0 0 2-2v-.18a2 2 0 0 1 1-1.73l.43-.25a2 2 0 0 1 2 0l.15.08a2 2 0 0 0 2.73-.73l.22-.39a2 2 0 0 0-.73-2.73l-.15-.08a2 2 0 0 1-1-1.74v-.5a2 2 0 0 1 1-1.74l.15-.09a2 2 0 0 0 .73-2.73l-.22-.38a2 2 0 0 0-2.73-.73l-.15.08a2 2 0 0 1-2 0l-.43-.25a2 2 0 0 1-1-1.73V4a2 2 0 0 0-2-2z" />
    <circle cx="12" cy="12" r="3" />
  </g>
</svg>
'@

# ==================== КОНЕЦ НАСТРОЕК ====================

# Это не настройка оформления: остановить выполнение при ошибке PowerShell.
$ErrorActionPreference = 'Stop'

function Expand-Resource([byte[]]$Raw) {
    if ($Raw.Length -ge 2 -and $Raw[0] -eq 0x1f -and $Raw[1] -eq 0x8b) {
        $src = New-Object System.IO.MemoryStream(,$Raw)
        $gz = New-Object System.IO.Compression.GZipStream($src, [System.IO.Compression.CompressionMode]::Decompress)
        $out = New-Object System.IO.MemoryStream
        try { $gz.CopyTo($out); return ,$out.ToArray() }
        finally { $gz.Dispose(); $src.Dispose(); $out.Dispose() }
    }
    return ,$Raw
}
function Compress-Resource([byte[]]$Raw, [byte[]]$OriginalGzip) {
    if ($null -eq $OriginalGzip -or $OriginalGzip.Length -lt 10 -or $OriginalGzip[0] -ne 0x1f -or $OriginalGzip[1] -ne 0x8b) {
        throw 'Не удалось сохранить поля XFL/OS исходного заголовка gzip.'
    }
    $out = New-Object System.IO.MemoryStream
    $gz = New-Object System.IO.Compression.GZipStream($out, [System.IO.Compression.CompressionMode]::Compress, $true)
    try { $gz.Write($Raw,0,$Raw.Length) } finally { $gz.Dispose() }
    try {
        [byte[]]$compressed = $out.ToArray()
        if ($compressed.Length -lt 10 -or $compressed[0] -ne 0x1f -or $compressed[1] -ne 0x8b) {
            throw 'Перепаковщик создал некорректный заголовок gzip.'
        }
        # XFL и OS — байты 8 и 9 заголовка. Тело сжатия и trailer (CRC/ISIZE)
        # пересоздаются для нового содержимого; сохраняем только исходные метаданные.
        $compressed[8] = $OriginalGzip[8]
        $compressed[9] = $OriginalGzip[9]
        return ,$compressed
    } finally { $out.Dispose() }
}
function U16([byte[]]$b,[int]$p) { [BitConverter]::ToUInt16($b,$p) }
function U32([byte[]]$b,[int]$p) { [BitConverter]::ToUInt32($b,$p) }
function Sha256([byte[]]$b) {
    $sha = [Security.Cryptography.SHA256]::Create()
    try { return ([BitConverter]::ToString($sha.ComputeHash($b))).Replace('-','').ToLowerInvariant() }
    finally { $sha.Dispose() }
}

if (-not $Pak -and $PSScriptRoot) {
    $parentDir = if ([IO.Directory]::Exists("$PSScriptRoot\App")) {$PSScriptRoot} else {Split-Path $PSScriptRoot -Parent}
    if ($parentDir -and (Test-Path -LiteralPath $parentDir)) {
        $foundPak = Get-ChildItem -LiteralPath $parentDir -Recurse -Filter 'resources.pak' -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending |
            Select-Object -First 1
        if ($foundPak) { $Pak = $foundPak.FullName }
    }
}

# Для Turbo ищем resources.pak в каталоге установки, если не задан явно.
if (-not $Pak -and $Browser -eq 'turbo') {
    $turboCandidates = @(
        'c:\progr\turbo\App',
        "$PSScriptRoot\App",
        "$env:LOCALAPPDATA\Turbo",
        "$env:ProgramFiles\Turbo",
        "${env:ProgramFiles(x86)}\Turbo"
    )
    foreach ($base in $turboCandidates) {
        if (Test-Path -LiteralPath $base) {
            $found = Get-ChildItem -LiteralPath $base -Recurse -Filter 'resources.pak' -ErrorAction SilentlyContinue |
                Sort-Object LastWriteTime -Descending | Select-Object -First 1
            if ($found) { $Pak = $found.FullName; break }
        }
    }
    if (-not $Pak) {
        Write-Host "Не найден resources.pak для Turbo в стандартных каталогах. Укажите путь явно: -Pak 'c:\progr\turbo\App\resources.pak'"
    }
}

try {
    if (-not $Pak) {
        Add-Type -AssemblyName System.Windows.Forms
        $dlg = New-Object System.Windows.Forms.OpenFileDialog
        $dlg.Title = 'Выберите исходный resources.pak'
        $dlg.Filter = 'PAK files (*.pak)|*.pak|All files (*.*)|*.*'
        if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { Write-Host 'Отменено.'; exit 0 }
        $Pak = $dlg.FileName
    }
    $src = (Resolve-Path -LiteralPath $Pak).ProviderPath
    if (-not $Output) { $Output = Join-Path ([IO.Path]::GetDirectoryName($src)) (([IO.Path]::GetFileNameWithoutExtension($src)) + '.patched.pak') }
    $dst = [IO.Path]::GetFullPath($Output)
    if ([string]::Equals($src,$dst,[StringComparison]::OrdinalIgnoreCase)) { throw 'Исходный файл нельзя перезаписать.' }
    if ([IO.File]::Exists($dst)) { throw "Файл результата уже существует: $dst" }
    # Для Turbo — допускаем любое имя файла при автозамене (портабельные сборки).
    if ($InstallImmediately) {
        if ($Browser -ne 'turbo' -and [IO.Path]::GetFileName($src) -ine 'resources.pak') { throw 'Автозамена поддерживает только файл с именем resources.pak.' }
        $backup = $src + '.bak'
        if ([IO.File]::Exists($backup)) { throw "Резервная копия уже существует: $backup. Переместите её в другое место; она не будет перезаписана." }
        # Проверяем, что файл не заблокирован браузером.
        try {
            $file = [IO.File]::Open($src, 'Open', 'ReadWrite', 'None')
            $file.Close()
        } catch {
            throw "Файл resources.pak заблокирован. Закройте браузер и повторите. $($_.Exception.Message)"
        }
    }
    [byte[]]$data = [IO.File]::ReadAllBytes($src)
    if ($data.Length -lt 12) { throw 'Файл слишком короткий.' }
    $version = U32 $data 0
    if ($version -eq 5) { $h=12; $n=U16 $data 8; $na=U16 $data 10 }
    elseif ($version -eq 4) { $h=9; $n=U32 $data 4; $na=0 }
    else { throw "Неподдерживаемый формат PAK: $version (поддерживаются 4 и 5)." }
    if ($n -eq 0 -or $n -gt 65536 -or ($h + ($n+1)*6 + $na*4) -gt $data.Length) { throw 'Некорректная таблица ресурсов.' }
    $ids = New-Object 'int[]' ($n+1)
    $offs = New-Object 'long[]' ($n+1)
    for ($i=0; $i -le $n; $i++) {
        $ids[$i] = U16 $data ($h+$i*6)
        $offs[$i] = U32 $data ($h+$i*6+2)
        if ($i -gt 0 -and $offs[$i] -lt $offs[$i-1]) { throw 'Неверный порядок смещений.' }
        if ($i -gt 0 -and $i -lt $n -and $ids[$i] -le $ids[$i-1]) { throw 'Неверный порядок ID.' }
    }
    if ($offs[0] -lt ($h+($n+1)*6+$na*4) -or $offs[$n] -ne $data.Length) { throw 'Неверные границы данных.' }
    $utf8 = New-Object System.Text.UTF8Encoding($false,$true)
    $candidates = New-Object System.Collections.ArrayList
    $skippedBr=0
    $totalText=0
    for ($i=0; $i -lt $n; $i++) {
        $len = [int]($offs[$i+1]-$offs[$i])
        if ($len -lt 2) { continue }
        $start = [int]$offs[$i]
        if ($data[$start] -eq 0x1e -and $data[$start+1] -eq 0x9b) { $skippedBr++; continue }
        [byte[]]$raw = New-Object byte[] $len
        [Array]::Copy($data,$start,$raw,0,$len)
        try { [byte[]]$plain = Expand-Resource $raw } catch { continue }
        try { $textCandidate = $utf8.GetString($plain) } catch { continue }
        $totalText++
        # В Turbo (Chromium 158) страница chrome://extensions лежит в сжатом
        # gzip-ресурсе resources.pak с неизвестным заранее индексом и ID;
        # ищем её по всей таблице ресурсов, а не по фиксированной позиции.
        $isExtensionPage = $textCandidate.Contains('extensions-item-list') -and
            $textCandidate.Contains('--extensions-card-width') -and
            $textCandidate.Contains('toolbarDevMode') -and
            $textCandidate.Contains('extensions-section') -and
            $textCandidate.Contains('computeFilter_') -and
            $textCandidate.Contains('toolbarLoadUnpacked')
        if ($isExtensionPage) {
            [void]$candidates.Add(@{ Index=$i; Id=$ids[$i]; Text=$textCandidate; Gzip=($raw[0] -eq 0x1f -and $raw[1] -eq 0x8b); Raw=$raw; Length=$plain.Length })
        }
    }
    Write-Host "Проверено текстовых ресурсов: $totalText, Brotli пропущено: $skippedBr."
    if ($candidates.Count -eq 0) {
        throw "Ресурс chrome://extensions не найден среди $totalText текстовых ресурсов (Brotli пропущено: $skippedBr). Структура этой версии Turbo может отличаться."
    }
    if ($candidates.Count -gt 1) {
        $candidateList = ($candidates | ForEach-Object { "ID $($_.Id), индекс $($_.Index), $($_.Length) байт" }) -join '; '
        throw "Найдено несколько кандидатов страницы расширений: $candidateList. Безопасная замена отменена."
    }
    $found = $candidates[0]; $idx=[int]$found.Index; $text=$found.Text
    Write-Host "Ресурс chrome://extensions: ID $($found.Id), индекс $idx, распакованный размер $($found.Length) байт, gzip: $($found.Gzip)."
    for ($j=0; $j -lt $na; $j++) {
        $ap=$h+($n+1)*6+$j*4
        $target=U16 $data ($ap+2)
        if ($target -ge $n) { throw 'Некорректный alias.' }
    }
    # (?=[\s>]) не даёт \b совпасть с <cr-toolbar-search-field и другими тегами.
    $menu = '(<cr-toolbar(?=[\s>])(?:(?!</cr-toolbar>).)*?menu-label="\$i18n\{mainMenu\}"(?:(?!</cr-toolbar>).)*?narrow-threshold=")\d+("(?:(?!</cr-toolbar>).)*?\?show-menu="\$\{this\.narrow\}")'
    $rx = New-Object System.Text.RegularExpressions.Regex($menu,[Text.RegularExpressions.RegexOptions]::Singleline)
    if ($rx.Matches($text).Count -ne 1) { throw 'Шаблон кнопки меню не распознан однозначно.' }
    if ($SidebarMode -eq 1) {
        $text = $rx.Replace($text, '${1}100000${2}')
    } elseif ($SidebarMode -eq 2) {
        # Сохраняем штатный порог узкого окна, но показываем кнопку меню всегда.
        $oldMenu = '?show-menu="${this.narrow}"'
        $newMenu = '?show-menu="${true}"'
        if (([regex]::Matches($text,[regex]::Escape($oldMenu))).Count -ne 1) { throw 'Не распознан переключатель видимости кнопки меню.' }
        $text = $text.Replace($oldMenu, $newMenu)
        # В широком окне кнопка переключает левую колонку; на узком экране
        # штатный обработчик продолжает открывать выдвижное меню.
        $oldHandler = 'onCrToolbarMenuClick_(){this.showDrawer_=true;setTimeout((()=>{this.shadowRoot.querySelector("cr-drawer").openDrawer()}),0)}'
        $newHandler = 'onCrToolbarMenuClick_(){if(!this.narrow_){const left=this.shadowRoot.querySelector("#left");const right=this.shadowRoot.querySelector("#right");if(left){left.hidden=!left.hidden;if(right)right.hidden=left.hidden;return}}this.showDrawer_=true;setTimeout((()=>{this.shadowRoot.querySelector("cr-drawer").openDrawer()}),0)}'
        if (([regex]::Matches($text,[regex]::Escape($oldHandler))).Count -ne 1) { throw 'Не распознан обработчик бокового меню: выберите режим меню 1 или другую версию скрипта.' }
        $text = $text.Replace($oldHandler,$newHandler)
    } else { throw "SidebarMode должен быть 1 или 2." }
    if ($UnpackedSourceStyle -notin @(0,1,2)) { throw "UnpackedSourceStyle должен быть 0, 1 или 2." }
    if ($StoreLinkStyle -notin @(0,1,2)) { throw "StoreLinkStyle должен быть 0, 1 или 2." }
    # Патч только для распознанных компонентов; оригинальный PAK не изменяется.
    if ($text.Contains('/* ADAPTIVE_EXTENSION_GRID_V1 */') -or $text.Contains('/* COMPACT_EXTENSION_LIST_PATCH */')) {
        throw 'Ресурс уже содержит патч страницы. Выберите оригинальный resources.pak.'
    }
    if ($CardWidth -lt 220 -or $CardWidth -gt 800 -or $MaxColumns -lt 1 -or $MaxColumns -gt 12 -or $RowGap -lt 0 -or $RowGap -gt 40 -or $PagePadding -lt 0 -or $PagePadding -gt 100 -or $MinCardHeight -lt 80 -or $MinCardHeight -gt 400 -or $ToolbarButtonGap -lt 0 -or $ToolbarButtonGap -gt 40 -or $EqualCardHeight -isnot [bool]) {
        throw 'Допустимо: CardWidth 220–800, MaxColumns 1–12, RowGap 0–40, PagePadding 0–100, MinCardHeight 80–400, ToolbarButtonGap 0–40, EqualCardHeight true/false.'
    }
    function Append-Css([string]$source, [string]$pattern, [string]$extra, [string]$label) {
        $rxCss = New-Object System.Text.RegularExpressions.Regex($pattern)
        $m = $rxCss.Matches($source)
        if ($m.Count -ne 1) { throw "Не найден однозначный блок CSS: $label ($($m.Count))." }
        return $source.Insert($m[0].Index + $m[0].Length - 1, $extra)
    }
    # auto-fill уменьшает число колонок, min(100%,...) позволяет единственной
    # карточке вписаться в очень узкое окно; max-width ограничивает их число.
    $maxGridWidth = $MaxColumns * $CardWidth + ($MaxColumns - 1) * $RowGap
    $listCss = '/* ADAPTIVE_EXTENSION_GRID_V1 */#content-wrapper{min-width:0;padding:' + $PagePadding + 'px;box-sizing:border-box;container-type:inline-size;--adaptive-min-card-height:0px}.items-container{--extensions-card-width:' + $CardWidth + 'px;display:grid;grid-template-columns:repeat(auto-fill,minmax(min(100%,var(--extensions-card-width)),1fr));gap:' + $RowGap + 'px;max-width:' + $maxGridWidth + 'px;width:100%;margin:auto}.items-container.panel :first-child{max-width:100%}'
    # Одна колонка должна растягиваться на всю ширину, а не на CardWidth.
    if ($MaxColumns -eq 1) { $listCss += '.items-container{grid-template-columns:minmax(0,1fr);max-width:none}' }
    # Запрос ширины контейнера, а не экрана: две колонки реально помещаются
    # при ширине 2 * CardWidth + RowGap. При MaxColumns=1 — всегда список.
    if ($MaxColumns -ge 2) {
        $twoColumns = 2 * $CardWidth + $RowGap
        $multiCss = '#extensions-section,#chrome-apps-section{--adaptive-min-card-height:' + $MinCardHeight + 'px}'
        if ($EqualCardHeight) {
            $multiCss += '#extensions-section>div.items-container,#chrome-apps-section>div.items-container{grid-auto-rows:1fr}'
        }
        $listCss += '@container (min-width:' + $twoColumns + 'px){' + $multiCss + '}'
    }
    if ($EqualCardHeight) {
        # При одной колонке каждая строка имеет свою естественную высоту.
        $listCss += 'extensions-item{display:block;height:100%;min-width:0}'
    }
    # В Turbo заголовок секции содержит переключатель «Закреплять новые
    # расширения», поэтому не скрываем его целиком, а сохраняем на месте
    # и выравниваем по той же сетке, что и карточки (сортировка идёт выше).
    $listCss += '#extensions-section>.section-header,#chrome-apps-section>.section-header{margin:8px auto 12px;padding-top:8px;padding-bottom:4px}'
    $listCss += '#extension-sort-controls{display:flex;align-items:center;flex-wrap:wrap;gap:8px;margin:0 0 12px}#extension-sort-controls label{font-size:13px;font-weight:500}#extension-sort-controls select,#extension-sort-controls button{box-sizing:border-box;min-height:32px;max-width:100%;padding:4px 10px;border:1px solid var(--cr-separator-color,var(--cr-fallback-color-divider,#dadce0));border-radius:6px;background:var(--cr-card-background-color,white);color:var(--cr-primary-text-color);font:inherit}#extension-sort-controls button{cursor:pointer}#extension-sort-controls button:hover{background:var(--cr-hover-background-color)}#extension-sort-status,#extension-sort-hint{flex-basis:100%;font-size:12px;color:var(--cr-secondary-text-color,var(--cr-primary-text-color))}#extensions-section extensions-item.sort-drop-target{outline:2px dashed var(--cr-focus-ring-color,#1a73e8);outline-offset:2px}#extensions-section extensions-item.sort-dragging{opacity:.55}#extension-sort-import-file{display:none!important}'
    # В Turbo заголовок секции обёрнут в .section-header-contents и содержит
    # переключатель закрепления новых расширений, поэтому вставляем панель
    # сортировки перед заголовком, не заменяя и не теряя его содержимое.
    $sortHeaderAnchor = '      <h2 class="section-header items-container">' + "`n" + '        <span class="section-header-contents">' + "`n" + '          <span>$i18n{extensionsSectionHeader}</span>'
    if (([regex]::Matches($text,[regex]::Escape($sortHeaderAnchor))).Count -ne 1) { throw 'Не найден однозначный заголовок списка для сортировки.' }
$sortControlsMarkup = @'
      <div id="extension-sort-controls">
        <label for="extension-sort-mode">Сортировка</label>
        <select id="extension-sort-mode" .value="${this.sortMode_}"
            @change="${this.onSortModeChange_}">
          <option value="browser">Как в браузере</option>
          <option value="name-asc">Имя: А–Я</option>
          <option value="name-desc">Имя: Я–А</option>
          <option value="enabled-first">Включённые сверху</option>
          <option value="disabled-first">Отключённые сверху</option>
          <option value="manual">Вручную</option>
        </select>
        <button id="extension-sort-export" type="button"
            @click="${this.exportSortState_}">Экспорт JSON</button>
        <button id="extension-sort-import" type="button"
            @click="${this.openSortImport_}">Импорт JSON</button>
        <input id="extension-sort-import-file" type="file"
            accept=".json,application/json" hidden
            @change="${this.importSortState_}">
        <span id="extension-sort-status" role="status" aria-live="polite">${this.sortStatus_}</span>
        <span id="extension-sort-hint" ?hidden="${this.sortMode_!=='manual'}">
          ${String(this.filter||'').trim()?'Очистите поиск, чтобы перетаскивать карточки.':'Перетаскивайте карточки мышью для изменения порядка.'}
        </span>
      </div>
'@
    $sortControlsMarkup = $sortControlsMarkup.Replace("`r`n","`n").TrimEnd()
    $text = $text.Replace($sortHeaderAnchor, $sortControlsMarkup + "`n" + $sortHeaderAnchor)
    $extensionDragAnchor = '              ?safety-check-showing="${this.hasSafetyCheckTriggeringExtension_()}"' + "`n" + '              .delegate="${this.delegate}"' + "`n" + '              ?in-dev-mode="${this.inDevMode}">'
    if (([regex]::Matches($text,[regex]::Escape($extensionDragAnchor))).Count -ne 1) { throw 'Не найден однозначный шаблон карточки для ручной сортировки.' }
$extensionDragAttributes = @'
              ?safety-check-showing="${this.hasSafetyCheckTriggeringExtension_()}"
              .delegate="${this.delegate}"
              ?in-dev-mode="${this.inDevMode}"
              .draggable="${this.sortMode_==='manual'&&!(this.filter||'').trim()}"
              @dragstart="${this.onExtensionDragStart_}"
              @dragover="${this.onExtensionDragOver_}"
              @drop="${this.onExtensionDrop_}"
              @dragend="${this.onExtensionDragEnd_}">
'@
    $extensionDragAttributes = $extensionDragAttributes.Replace("`r`n","`n").TrimEnd()
    $text = $text.Replace($extensionDragAnchor,$extensionDragAttributes)
    $sortClassAnchor = 'willUpdate(changedProperties){super.willUpdate(changedProperties);if(changedProperties.has("filter")){this.computedFilter_=this.computeFilter_()}'
    if (([regex]::Matches($text,[regex]::Escape($sortClassAnchor))).Count -ne 1) { throw 'Не найден компонент списка расширений для настройки сортировки.' }
    $sortClassReplacement = 'sortMode_="browser";manualOrder_=[];sortStatus_="";draggedExtensionId_="";sortStateLoaded_=false;willUpdate(changedProperties){super.willUpdate(changedProperties);this.loadSortState_();if(changedProperties.has("filter")){this.computedFilter_=this.computeFilter_()}'
    $text = $text.Replace($sortClassAnchor,$sortClassReplacement)
    $oldFilteredExtensions = 'this.filteredExtensions_=this.computedFilter_?this.extensions.filter((extension=>this.computedFilter_(extension))):this.extensions;this.shownExtensionsCount_=this.filteredExtensions_.length'
    if (([regex]::Matches($text,[regex]::Escape($oldFilteredExtensions))).Count -ne 1) { throw 'Не найден однозначный участок формирования списка расширений.' }
    $newFilteredExtensions = 'const filtered=this.computedFilter_?this.extensions.filter((extension=>this.computedFilter_(extension))):this.extensions;this.filteredExtensions_=this.sortExtensions_(filtered);this.shownExtensionsCount_=this.filteredExtensions_.length'
    $text = $text.Replace($oldFilteredExtensions,$newFilteredExtensions)
    $sortMethodAnchor = 'computeFilter_(){const formattedFilter=this.filter.trim().toLowerCase();if(!formattedFilter){return null}return i=>[i.name,i.id].some((s=>s.toLowerCase().includes(formattedFilter)))}'
    if (([regex]::Matches($text,[regex]::Escape($sortMethodAnchor))).Count -ne 1) { throw 'Не найден компонентный метод фильтра расширений.' }
$sortMethods = @'
isSortModeValid_(mode){return["browser","name-asc","name-desc","enabled-first","disabled-first","manual"].includes(mode)}loadSortState_(){if(this.sortStateLoaded_)return;this.sortStateLoaded_=true;try{const raw=window.localStorage.getItem("extensions-page-sort-state-v1");if(!raw)return;const data=JSON.parse(raw);if(data&&data.version===1){if(this.isSortModeValid_(data.mode))this.sortMode_=data.mode;if(Array.isArray(data.order))this.manualOrder_=[...new Set(data.order.filter(id=>typeof id==="string"&&id.length>0&&id.length<=256))]}}catch(e){this.sortStatus_="Не удалось прочитать сортировку; используется порядок браузера."}}saveSortState_(){try{window.localStorage.setItem("extensions-page-sort-state-v1",JSON.stringify({version:1,mode:this.sortMode_,order:this.manualOrder_}));return true}catch(e){this.sortStatus_="Не удалось сохранить localStorage. Экспортируйте JSON.";return false}}ensureManualOrder_(){const current=Array.isArray(this.manualOrder_)?[...new Set(this.manualOrder_.filter(id=>typeof id==="string"&&id.length>0))]:[];const all=Array.isArray(this.extensions)?this.extensions:[];if(!all.length){this.manualOrder_=current;return current}const ids=all.map(item=>item&&item.id).filter(id=>typeof id==="string"&&id.length>0);const known=new Set(ids);const next=current.filter(id=>known.has(id));for(const id of ids){if(!next.includes(id))next.push(id)}const changed=current.length!==next.length||current.some((id,index)=>id!==next[index]);this.manualOrder_=next;if(changed&&this.sortStateLoaded_)this.saveSortState_();return next}compareExtensionNames_(a,b,collator){return collator.compare(String(a.name||""),String(b.name||""))||String(a.id||"").localeCompare(String(b.id||""))}sortExtensions_(items){const list=Array.from(items||[]);if(this.sortMode_==="browser")return list;const collator=new Intl.Collator(undefined,{numeric:true,sensitivity:"base"});const byName=(a,b)=>this.compareExtensionNames_(a,b,collator);if(this.sortMode_==="name-asc")return list.sort(byName);if(this.sortMode_==="name-desc")return list.sort((a,b)=>byName(b,a));if(this.sortMode_==="enabled-first"||this.sortMode_==="disabled-first"){const enabledFirst=this.sortMode_==="enabled-first";return list.sort((a,b)=>{const aEnabled=isEnabled$1(a.state);const bEnabled=isEnabled$1(b.state);return aEnabled===bEnabled?byName(a,b):aEnabled===enabledFirst?-1:1})}if(this.sortMode_==="manual"){const order=this.ensureManualOrder_();const rank=new Map(order.map((id,index)=>[id,index]));return list.sort((a,b)=>(rank.get(a.id)??Number.MAX_SAFE_INTEGER)-(rank.get(b.id)??Number.MAX_SAFE_INTEGER))}return list}refreshSortedExtensions_(){const all=Array.isArray(this.extensions)?this.extensions:[];const filtered=this.computedFilter_?all.filter(extension=>this.computedFilter_(extension)):all;this.filteredExtensions_=this.sortExtensions_(filtered);this.shownExtensionsCount_=this.filteredExtensions_.length;this.requestUpdate()}onSortModeChange_(event){const mode=event.currentTarget.value;if(!this.isSortModeValid_(mode))return;const previous=this.sortMode_;if(mode==="manual"&&!this.manualOrder_.length){const all=Array.isArray(this.extensions)?this.extensions:[];this.manualOrder_=this.sortExtensions_(all).map(item=>item.id).filter(id=>typeof id==="string"&&id.length>0)}this.sortMode_=mode;this.sortStatus_="";if(mode==="manual")this.ensureManualOrder_();this.saveSortState_();this.refreshSortedExtensions_()}openSortImport_(){const input=this.shadowRoot.querySelector("#extension-sort-import-file");if(input)input.click()}exportSortState_(){try{this.ensureManualOrder_();const payload={format:"extensions-page-sort",version:1,mode:this.sortMode_,order:this.manualOrder_,exportedAt:new Date().toISOString()};const blob=new Blob([JSON.stringify(payload,null,2)],{type:"application/json"});const url=URL.createObjectURL(blob);const link=document.createElement("a");link.href=url;link.download="extensions-sort-order.json";link.style.display="none";document.body.appendChild(link);link.click();link.remove();setTimeout(()=>URL.revokeObjectURL(url),1000);this.sortStatus_="JSON-файл скачан."}catch(e){this.sortStatus_="Не удалось экспортировать JSON."}this.requestUpdate()}async importSortState_(event){const input=event.currentTarget;const file=input&&input.files&&input.files[0];if(!file)return;try{const data=JSON.parse(await file.text());const order=Array.isArray(data)?data:data&&data.order;if(!Array.isArray(order))throw new Error("Нет массива order");this.manualOrder_=[...new Set(order.filter(id=>typeof id==="string"&&id.length>0&&id.length<=256))];this.sortMode_=Array.isArray(data)?"manual":this.isSortModeValid_(data.mode)?data.mode:"manual";this.sortStateLoaded_=true;this.ensureManualOrder_();const saved=this.saveSortState_();this.sortStatus_=saved?"Порядок импортирован.":"Импортирован, но localStorage недоступен; сохраните JSON.";this.refreshSortedExtensions_()}catch(e){this.sortStatus_="Не удалось импортировать JSON сортировки.";this.requestUpdate()}finally{if(input)input.value=""}}onExtensionDragStart_(event){if(this.sortMode_!=="manual"||String(this.filter||"").trim()){event.preventDefault();return}const path=event.composedPath?event.composedPath():[];const blocked=path.some(node=>node instanceof Element&&node.matches("button,cr-button,cr-icon-button,cr-toggle,input,select,textarea,a,[role=button]"));if(blocked){event.preventDefault();return}const id=event.currentTarget&&event.currentTarget.id;if(!id){event.preventDefault();return}this.draggedExtensionId_=id;event.currentTarget.classList.add("sort-dragging");if(event.dataTransfer){event.dataTransfer.effectAllowed="move";event.dataTransfer.setData("text/plain",id)}}onExtensionDragOver_(event){if(!this.draggedExtensionId_||this.sortMode_!=="manual"||String(this.filter||"").trim())return;event.preventDefault();if(event.dataTransfer)event.dataTransfer.dropEffect="move";for(const item of this.shadowRoot.querySelectorAll("#extensions-section extensions-item.sort-drop-target")){if(item!==event.currentTarget)item.classList.remove("sort-drop-target")}event.currentTarget.classList.add("sort-drop-target")}onExtensionDrop_(event){if(!this.draggedExtensionId_||this.sortMode_!=="manual"||String(this.filter||"").trim())return;event.preventDefault();const from=this.draggedExtensionId_;const target=event.currentTarget&&event.currentTarget.id;if(!target||from===target)return;const order=this.ensureManualOrder_();const fromIndex=order.indexOf(from);const targetIndex=order.indexOf(target);if(fromIndex<0||targetIndex<0)return;const next=order.slice();const moved=next.splice(fromIndex,1)[0];let insertIndex=next.indexOf(target);if(fromIndex<targetIndex)insertIndex++;next.splice(insertIndex,0,moved);this.manualOrder_=next;this.draggedExtensionId_="";const saved=this.saveSortState_();if(saved)this.sortStatus_="Порядок изменён.";this.refreshSortedExtensions_()}onExtensionDragEnd_(){const items=this.shadowRoot.querySelectorAll("#extensions-section extensions-item");for(const item of items)item.classList.remove("sort-dragging","sort-drop-target");this.draggedExtensionId_=""}
'@
    $sortMethods = $sortMethods.Trim()
    $text = $text.Replace($sortMethodAnchor,$sortMethods+$sortMethodAnchor)
    $text = Append-Css $text 'css`[^`]*\.items-container,#content-wrapper\{--extensions-card-width:[^`]*`' $listCss 'сетка'
    # Стандартные кнопки снизу; содержимое и предупреждения не прячутся.
    $itemCss = '#card,#card.dev-mode{height:auto;min-height:var(--adaptive-min-card-height,0px);box-sizing:border-box}#main{flex:1 1 auto;min-width:0;padding:12px 16px}#content{min-width:0;margin-inline-start:12px}#description,#warnings{flex:0 0 auto}#description{white-space:normal;overflow:visible}#button-strip{height:auto;min-height:var(--cr-section-min-height);flex-wrap:wrap}#button-strip>div{min-width:0;flex-wrap:wrap}@media(max-width:550px){#main{padding:10px 12px}#button-strip{padding-inline-end:12px}}'
    $itemCss += '#description{display:block!important;white-space:nowrap!important;overflow:hidden!important;text-overflow:ellipsis!important;-webkit-line-clamp:unset!important}#description[hidden]{display:none!important}'
    $itemCss += ':host([draggable="true"]){cursor:grab}:host([draggable="true"]:active){cursor:grabbing}'
    if ($EqualCardHeight) { $itemCss += '#card,#card.dev-mode{height:100%}' }
    $text = Append-Css $text 'css`[^`]*#card\{background-color:var\(--cr-card-background-color\)[^`]*`' $itemCss 'карточка'
    # Полная ширина доступной области вместо ограничения на 2–3 колонки.
    $managerCss = '#viewManager:has(extensions-item-list.active){flex:1 1 100%;min-width:0}'
    $text = Append-Css $text 'css`[^`]*#viewManager:has\(extensions-item-list\.active\)[^`]*`' $managerCss 'страница'
    # Сохраняем отдельную строку, но без внутренней прокрутки: при недостатке
    # ширины кнопки переносятся, а высота автоматически подстраивается.
    $toolbarCss = '#devDrawer[expanded]{height:auto;overflow:visible}#devDrawer[expanded] #buttonStrip{position:static;display:flex;flex-wrap:wrap;gap:' + $ToolbarButtonGap + 'px;box-sizing:border-box;width:100%;margin:0;padding:8px 16px}#devDrawer[expanded] #buttonStrip cr-button{margin:0}'
    # Сохраняем панель разработчика отдельным блоком в обычном потоке.
    # В широком окне выделяем ей место в верхней панели перед поиском;
    # в узком она занимает столько строк, сколько нужно для переноса кнопок.
    $labelBefore = '<span id="devModeLabel">$i18n{toolbarDevMode}</span>'
    $labelAfter = '<span id="devModeLabel" @click="${()=>{const t=this.shadowRoot.querySelector(''#devMode'');if(t&&!t.disabled)t.click()}}">$i18n{toolbarDevMode}</span>'
    if (([regex]::Matches($text,[regex]::Escape($labelBefore))).Count -ne 1) { throw 'Не найдена подпись режима разработчика.' }
    $text = $text.Replace($labelBefore,$labelAfter)
    if ($ToolbarButtonStyle -notin @(0,1,2)) { throw 'ToolbarButtonStyle должен быть 0, 1 или 2.' }
    if ($ToolbarSearchMaxWidth -lt 200 -or $ToolbarSearchMaxWidth -gt 1200) { throw 'ToolbarSearchMaxWidth должен быть от 200 до 1200 CSS-пикселей.' }
    $toolbarPanelStart = 220
    $toolbarPanelWidth = 620
    $toolbarLeftSpacerWidth = 860
    if ($ToolbarButtonStyle -eq 2) {
        # Компактная область в шапке: резервируем только место, нужное значкам.
        $toolbarIconBoxSize = [Math]::Max(32, $ActionIconSize + 8)
        $toolbarPanelWidth = 3 * $toolbarIconBoxSize + 2 * $ToolbarButtonGap
        $toolbarLeftSpacerWidth = $toolbarPanelStart + $toolbarPanelWidth
    }
    if ($ToolbarInlineMinWidth -eq 0) {
        if ($ToolbarButtonStyle -eq 2) {
            # Повышаем автопорог, если увеличены иконки или промежутки.
            $effectiveToolbarInlineMinWidth = [Math]::Max(550, 550 + ($toolbarPanelWidth - 112))
        } else {
            $effectiveToolbarInlineMinWidth = 1200
        }
    } else {
        $minimumInlineWidth = if ($ToolbarButtonStyle -eq 2) { 550 } else { 1000 }
        if ($ToolbarInlineMinWidth -lt $minimumInlineWidth -or $ToolbarInlineMinWidth -gt 3000) {
            throw "ToolbarInlineMinWidth должен быть от $minimumInlineWidth до 3000 CSS-пикселей; 0 включает автоматический порог."
        }
        $effectiveToolbarInlineMinWidth = $ToolbarInlineMinWidth
    }
    $toolbarCss = ':host{position:relative}cr-toolbar{--cr-toolbar-center-basis:100px;--cr-toolbar-field-max-width:100px;--cr-toolbar-search-expanded-max-width:' + $ToolbarSearchMaxWidth + 'px;--cr-toolbar-search-expanded-gap:8px}.more-actions{border-radius:20px;background:var(--cr-hover-background-color);padding:4px 8px;gap:8px}.more-actions span{margin:0;cursor:pointer}#devDrawer{height:0;overflow:hidden;transition:none}#devDrawer[expanded]{height:auto;overflow:visible}#devDrawer[expanded] #buttonStrip{display:flex;align-items:center;flex-wrap:wrap;gap:' + $ToolbarButtonGap + 'px;position:static;top:auto;width:100%;margin:0;padding:8px 16px;box-sizing:border-box}#devDrawer[expanded] #buttonStrip cr-button{margin:0}@media(min-width:' + $effectiveToolbarInlineMinWidth + 'px){:host([in-dev-mode]) cr-toolbar{--cr-toolbar-left-spacer-width:' + $toolbarLeftSpacerWidth + 'px}#devDrawer[expanded]{position:absolute;z-index:1;top:0;inset-inline-start:' + $toolbarPanelStart + 'px;width:' + $toolbarPanelWidth + 'px;height:var(--cr-toolbar-height,56px);border:0;background:transparent;display:flex;align-items:center}#devDrawer[expanded] #buttonStrip{padding:0;flex-wrap:nowrap}#devDrawer[expanded] #buttonStrip cr-button{white-space:nowrap}}'
    if ($ToolbarButtonStyle -eq 2) {
        $toolbarCss += '#buttonStrip cr-button{min-width:32px;height:32px;padding:4px}#buttonStrip cr-button svg,#buttonStrip cr-button img{display:block;width:' + $ActionIconSize + 'px;height:' + $ActionIconSize + 'px;object-fit:contain}'
        if (-not $IconButtonsOutline) { $toolbarCss += '#buttonStrip cr-button{--cr-button-border:none;--cr-button-disabled-border:none}' }
    }
    # Уменьшаем резервируемую слева область по мере сужения окна:
    # действия разработчика скрываются первыми, затем заголовок, затем меню.
    # Все пороги рассчитываются от ширины поиска и резервов остальных элементов.
    $toolbarSearchGap = 8
    $toolbarRightControlsReserve = 180
    $toolbarTitleAndMenuReserve = 220
    $toolbarMenuOnlyReserve = 50
    $toolbarActionsHideAt = $ToolbarSearchMaxWidth + $toolbarSearchGap + $toolbarRightControlsReserve + $toolbarLeftSpacerWidth + 20
    $toolbarTitleHideAt = $ToolbarSearchMaxWidth + $toolbarSearchGap + $toolbarRightControlsReserve + $toolbarTitleAndMenuReserve
    $toolbarMenuHideAt = $ToolbarSearchMaxWidth + $toolbarSearchGap + $toolbarRightControlsReserve + $toolbarMenuOnlyReserve
    $toolbarCss += '@media(max-width:' + $toolbarActionsHideAt + 'px){cr-toolbar[showing-search_]~#devDrawer{display:none} :host([in-dev-mode]) cr-toolbar[showing-search_]{--cr-toolbar-left-spacer-width:' + $toolbarTitleAndMenuReserve + 'px}}'
    $toolbarCss += '@media(max-width:' + $toolbarTitleHideAt + 'px){:host([in-dev-mode]) cr-toolbar[showing-search_]{--cr-toolbar-left-spacer-width:' + $toolbarMenuOnlyReserve + 'px}}'
    $toolbarCss += '@media(max-width:' + $toolbarMenuHideAt + 'px){:host([in-dev-mode]) cr-toolbar[showing-search_]{--cr-toolbar-left-spacer-width:0px}}'
    $searchExpandedAnchor = ':host([narrow][showing-search]){width:100%}'
    if (([regex]::Matches($text,[regex]::Escape($searchExpandedAnchor))).Count -ne 1) { throw 'Не найден однозначный стиль раскрытого поля поиска.' }
    $searchExpandedRule = ':host([narrow][showing-search]){width:calc(100% - var(--cr-toolbar-search-expanded-gap,8px));max-width:var(--cr-toolbar-search-expanded-max-width,none);margin-inline-end:var(--cr-toolbar-search-expanded-gap,8px);box-sizing:border-box;background:var(--cr-toolbar-search-field-background,var(--color-toolbar-search-field-background,var(--cr-fallback-color-base-container,rgba(0,0,0,0.22))));border-radius:var(--cr-toolbar-search-expanded-border-radius,100px)}:host([narrow]:not([showing-search])){transition:none!important}:host([narrow]:not([showing-search])) #icon,:host([narrow]:not([showing-search])) #prompt{transition:none!important}'
    $text = $text.Replace($searchExpandedAnchor, $searchExpandedAnchor + $searchExpandedRule)
    $leftSearchAnchor = ':host([narrow][showing-search_]) #leftContent{opacity:0;position:absolute}'
    if (([regex]::Matches($text,[regex]::Escape($leftSearchAnchor))).Count -ne 1) { throw 'Не найден однозначный стиль левой области поиска.' }
    $leftSearchRules = ':host([narrow][showing-search_]) #leftContent{opacity:1;position:relative}:host([narrow][showing-search_]) #leftContent h1{cursor:default;user-select:none}@media(max-width:' + $toolbarTitleHideAt + 'px){:host([narrow][showing-search_]) #leftContent h1{display:none}}@media(max-width:' + $toolbarMenuHideAt + 'px){:host([narrow][showing-search_]) #leftContent #menuButton{display:none}}'
    $text = $text.Replace($leftSearchAnchor, $leftSearchRules)
    $text = Append-Css $text 'css`[^`]*#devDrawer\[expanded\][^`]*`' $toolbarCss 'панель разработчика' 
    if ($CardButtonStyle -notin @(0,1)) { throw 'CardButtonStyle должен быть 0 или 1.' }
    if ($ErrorsButtonStyle -notin @(0,1,2)) { throw 'ErrorsButtonStyle должен быть 0, 1 или 2.' }
    if ($ErrorsButtonOutline -isnot [bool]) { throw 'ErrorsButtonOutline должен быть true или false.' }
    if ($IconButtonsOutline -isnot [bool]) { throw 'IconButtonsOutline должен быть true или false.' }
    if ($QuickLinkSpacingMode -notin @(0,1)) { throw 'QuickLinkSpacingMode должен быть 0 или 1.' }
    if ($QuickLinkGap -lt 0 -or $QuickLinkGap -gt 30) { throw 'QuickLinkGap должен быть от 0 до 30.' }
    if ($ActionIconSize -lt 12 -or $ActionIconSize -gt 48) { throw 'ActionIconSize должен быть от 12 до 48.' }
    if ($IdDisplayMode -notin @(0,1,2)) { throw 'IdDisplayMode должен быть 0, 1 или 2.' }
    if ($IdDisplayMode -ne 0) {
        $oldId = @'
<div id="extension-id" class="bounded-text cr-secondary-text">
          ${this.getIdElementText_()}
        </div>
'@
        if (([regex]::Matches($text,[regex]::Escape($oldId))).Count -ne 1) { throw 'Не найден однозначный шаблон идентификатора.' }
        if ($IdDisplayMode -eq 1) {
            $newId = @'
<div id="extension-id" class="bounded-text cr-secondary-text" title="${this.data.id}">
          ID: ${this.data.id}
        </div>
'@
        } else {
            $newId = @'
<div id="copy-id-row"><button id="extension-id" type="button" class="bounded-text cr-secondary-text"
  title="Нажмите, чтобы скопировать ID: ${this.data.id}"
  aria-label="Нажмите, чтобы скопировать ID ${this.data.id}"
  @click="${async e=>{
    const button=e.currentTarget;
    try {
      if (!navigator.clipboard || !navigator.clipboard.writeText) throw new Error('Clipboard API недоступен');
      await navigator.clipboard.writeText(this.data.id);
      const status=button.nextElementSibling;
      if(status){status.textContent='Скопировано';status.hidden=false;clearTimeout(button._copyMessageTimer);button._copyMessageTimer=setTimeout(()=>{status.hidden=true},2500)}
    } catch (error) {
      console.error('Не удалось скопировать ID:',error);
      button.title='Не удалось скопировать ID: '+this.data.id;
      alert('Не удалось скопировать ID. Откройте «Сведения», чтобы скопировать его вручную.');
    }
  }}">${this.data.id}</button><span id="copy-id-status" role="status" aria-live="polite" hidden></span></div>
'@
        }
        $text = $text.Replace($oldId,$newId)
    }

    # Эксперимент: вставляем управление только в единственный шаблон карточки.
    # Для расширений под политикой настройки отключены: пользуйтесь Сведениями.
    $extraControls = @'
<div id="quick-controls" aria-label="Быстрые настройки расширения">
  ${this.data.incognitoAccess?.isEnabled && document.querySelector('extensions-manager')?.incognitoAvailable_ ? html`
    <label id="quick-incognito" class="quick-check" title="$i18n{incognitoInfoWarning}">
      <input type="checkbox" .checked="${this.data.incognitoAccess.isActive}"
        ?disabled="${!!this.data.controlledInfo}"
        @change="${e=>this.delegate.setItemAllowedIncognito(this.data.id,e.currentTarget.checked)}">
      <span>$i18n{itemAllowIncognito}</span>
    </label>` : ''}
  ${this.data.fileAccess?.isEnabled ? html`
    <label id="quick-files" class="quick-check">
      <input type="checkbox" .checked="${this.data.fileAccess.isActive}"
        ?disabled="${!!this.data.controlledInfo}"
        @change="${e=>this.delegate.setItemAllowedOnFileUrls(this.data.id,e.currentTarget.checked)}">
      <span>$i18n{itemAllowOnFileUrls}</span>
    </label>` : ''}
  ${this.data.errorCollection?.isEnabled ? html`
    <label id="quick-errors" class="quick-check">
      <input type="checkbox" .checked="${this.data.errorCollection.isActive}"
        ?disabled="${!!this.data.controlledInfo}"
        @change="${e=>this.delegate.setItemCollectsErrors(this.data.id,e.currentTarget.checked)}">
      <span>$i18n{itemCollectErrors}</span>
    </label>` : ''}
  <div class="quick-links">
    ${this.data.manifestHomePageUrl ? html`
      <button type="button" id="quick-website" class="quick-icon" title="$i18n{extensionWebsite}"
        aria-label="$i18n{extensionWebsite}"
        @click="${()=>this.delegate.openUrl(this.data.manifestHomePageUrl)}">__WEBSITE_ICON__</button>` : ''}
    ${this.data.location === chrome.developerPrivate.Location.UNPACKED && this.data.prettifiedPath ? html`
      <span id="quick-unpacked-path" class="quick-path">
        <span>$i18n{itemExtensionPath}</span>
        <button type="button" class="quick-path-link"
          @click="${()=>this.delegate.showInFolder(this.data.id)}">${this.data.prettifiedPath}</button>
      </span>
      <button type="button" id="quick-unpacked-icon" class="quick-icon"
        title="$i18n{itemExtensionPath}" aria-label="$i18n{itemExtensionPath}"
        @click="${()=>this.delegate.showInFolder(this.data.id)}">__FOLDER_ICON__</button>` : ''}
    ${this.data.location !== chrome.developerPrivate.Location.UNPACKED && this.data.webStoreUrl ? html`
      <button type="button" id="quick-store" class="quick-icon" title="$i18n{viewInStore}"
        aria-label="$i18n{viewInStore}"
        @click="${()=>this.delegate.openUrl(this.data.webStoreUrl)}">__STORE_ICON__</button>
      <span id="quick-store-text" class="quick-path">
        <span>$i18n{itemExtensionPath}</span>
        <button type="button" class="quick-path-link"
          @click="${()=>this.delegate.openUrl(this.data.webStoreUrl)}">магазина</button>
      </span>` : ''}
    ${this.data.optionsPage ? html`
      <button type="button" id="quick-options" class="quick-icon" title="$i18n{itemOptions}"
        aria-label="$i18n{itemOptions}" ?disabled="${!this.isEnabled_()}"
        @click="${()=>this.delegate.showItemOptionsPage(this.data)}">__OPTIONS_ICON__</button>` : ''}
  </div>
</div>
'@
    if ($IconSize -lt 12 -or $IconSize -gt 48) { throw 'IconSize должен быть от 12 до 48.' }
    if ($IconOffsetAdjustment -lt -20 -or $IconOffsetAdjustment -gt 20) { throw 'IconOffsetAdjustment должен быть от -20 до 20.' }
    function Icon-ToHtml([string]$icon, [string]$name) {
        $icon = $icon.Trim()
        if ($icon -match '^data:image/(png|jpeg|gif|webp|svg\+xml);base64,[A-Za-z0-9+/=]+$') {
            return '<img alt="" aria-hidden="true" src="' + $icon + '">'
        }
        # Это вставка в JS-шаблон: опасные для синтаксиса символы недопустимы.
        if ($icon -match '(?is)^<svg\b.*</svg>$' -and
            -not $icon.Contains('`') -and -not $icon.Contains('${') -and
            $icon -notmatch '(?i)<script|</script|\son\w+\s*=|javascript:|\b(?:href|src)\s*=|<!') {
            return $icon
        }
        throw "Значок ${name}: нужен полный безопасный SVG или data:image/...;base64, в одной строке. В SVG нельзя использовать скрипты, внешние ссылки, обратные кавычки и интерполяцию."
    }
    foreach ($iconEntry in @(
        @('__WEBSITE_ICON__',$WebsiteIcon,'WebsiteIcon'),
        @('__FOLDER_ICON__',$FolderIcon,'FolderIcon'),
        @('__STORE_ICON__',$StoreIcon,'StoreIcon'),
        @('__OPTIONS_ICON__',$OptionsIcon,'OptionsIcon')
    )) {
        if (([regex]::Matches($extraControls,[regex]::Escape($iconEntry[0]))).Count -ne 1) { throw "Ошибка шаблона значка $($iconEntry[2])." }
        $extraControls = $extraControls.Replace($iconEntry[0], (Icon-ToHtml $iconEntry[1] $iconEntry[2]))
    }
    # Подменяем только содержимое и подсказки cr-button, обработчики, условия
    # скрытия и подтверждение удаления остаются штатными.
    function Convert-ButtonText([string]$value, [string]$name) {
        if ([string]::IsNullOrWhiteSpace($value) -or $value.Length -gt 80 -or $value -match '[\r\n\x00-\x1f]') {
            throw "${name}: введите непустую строку до 80 символов без переносов."
        }
        # Защищаем и HTML, и шаблонную строку JavaScript с Lit-интерполяцией.
        return [System.Net.WebUtility]::HtmlEncode($value).Replace('`','&#96;').Replace('$','&#36;')
    }
    function Replace-ButtonBody([string]$source, [string]$id, [string]$labelToken, [string]$body, [bool]$addTitle) {
        $pattern = '(?s)<cr-button\b(?:(?!</cr-button>).)*?\bid="' + [regex]::Escape($id) + '"(?:(?!</cr-button>).)*?</cr-button>'
        $matches = [regex]::Matches($source, $pattern)
        if ($matches.Count -ne 1) { throw "Не найден однозначный шаблон кнопки $id." }
        $before = $matches[0].Value
        if (([regex]::Matches($before,[regex]::Escape($labelToken))).Count -ne 1) { throw "Не найдена подпись кнопки $id." }
        $after = $before.Replace($labelToken,$body)
        $attributes = ' aria-label="' + $labelToken + '"'
        if ($addTitle -and $before -notmatch '\btitle=') { $attributes += ' title="' + $labelToken + '"' }
        $after = $after.Replace('<cr-button','<cr-button' + $attributes)
        return $source.Replace($before,$after)
    }
    if ($ToolbarButtonStyle -eq 1) {
        $text = Replace-ButtonBody $text 'loadUnpacked' '$i18n{toolbarLoadUnpacked}' (Convert-ButtonText $ToolbarLoadText 'ToolbarLoadText') $true
        $text = Replace-ButtonBody $text 'packExtensions' '$i18n{toolbarPack}' (Convert-ButtonText $ToolbarPackText 'ToolbarPackText') $true
        $text = Replace-ButtonBody $text 'updateNow' '$i18n{toolbarUpdateNow}' (Convert-ButtonText $ToolbarUpdateText 'ToolbarUpdateText') $true
    } elseif ($ToolbarButtonStyle -eq 2) {
        $text = Replace-ButtonBody $text 'loadUnpacked' '$i18n{toolbarLoadUnpacked}' (Icon-ToHtml $ToolbarLoadIcon 'ToolbarLoadIcon') $true
        $text = Replace-ButtonBody $text 'packExtensions' '$i18n{toolbarPack}' (Icon-ToHtml $ToolbarPackIcon 'ToolbarPackIcon') $true
        $text = Replace-ButtonBody $text 'updateNow' '$i18n{toolbarUpdateNow}' (Icon-ToHtml $ToolbarUpdateIcon 'ToolbarUpdateIcon') $true
    }

    # Быстрые чекбоксы остаются выше, ссылки переносятся в нижний ряд.
    $linksStart = $extraControls.IndexOf('  <div class="quick-links">')
    $linksEnd = $extraControls.LastIndexOf("`n  </div>`n</div>")
    if ($linksStart -lt 0 -or $linksEnd -le $linksStart) { throw 'Не найден блок быстрых ссылок.' }
    $extraLinks = $extraControls.Substring($linksStart, $linksEnd - $linksStart + "`n  </div>".Length)
    $extraControls = $extraControls.Substring(0,$linksStart) + '</div>'
    $removeAnchor = @'
      <cr-button id="removeButton" @click="${this.onRemoveClick_}"
          aria-describedby="a11yAssociation"
          ?hidden="${this.data.mustRemainInstalled}">
        $i18n{remove}
      </cr-button>
'@
    if (([regex]::Matches($text,[regex]::Escape($removeAnchor))).Count -ne 1) { throw 'Не найдена кнопка удаления.' }
    $text = $text.Replace($removeAnchor,$removeAnchor + "`n" + $extraLinks)
    if ($CardButtonStyle -eq 1) {
        $text = Replace-ButtonBody $text 'detailsButton' '$i18n{itemDetails}' (Icon-ToHtml $DetailsIcon 'DetailsIcon') $true
        $text = Replace-ButtonBody $text 'removeButton' '$i18n{remove}' (Icon-ToHtml $RemoveIcon 'RemoveIcon') $true
    }

    # Кнопку ошибок не скрываем и не меняем её действие или тип уведомления.
    # Даже при принудительной подписи сохраняем штатный тип в title/aria-label.
    if ($ErrorsButtonStyle -ne 0) {
        # В Turbo кнопка ошибок обёрнута в условный html`...`-блок и записана
        # в одну строку атрибутов, поэтому находим её целиком регулярным выражением.
        $errorsLabel = '${this.showErrorsAsWarningsButtonLabel_()?"$i18n{itemWarnings}":"$i18n{itemErrors}"}'
        $errorsRx = [regex]'(?s)<cr-button id="errors-button"(?:(?!</cr-button>).)*?</cr-button>'
        $errorsMatches = $errorsRx.Matches($text)
        if ($errorsMatches.Count -ne 1) { throw 'Не найден однозначный шаблон кнопки ошибок/предупреждений.' }
        $errorsBefore = $errorsMatches[0].Value
        if (([regex]::Matches($errorsBefore,[regex]::Escape($errorsLabel))).Count -ne 1) { throw 'Не найдена подпись кнопки ошибок/предупреждений.' }
        $errorsBody = if ($ErrorsButtonStyle -eq 1) { '$i18n{itemErrors}' } else { Icon-ToHtml $ErrorsIcon 'ErrorsIcon' }
        # Сначала заменяем подпись в теле кнопки, затем добавляем title/aria-label
        # со штатной подписью, чтобы значок не попал в атрибуты.
        $errorsAfter = $errorsBefore.Replace($errorsLabel,$errorsBody)
        if ($errorsBefore -notmatch '\btitle=') {
            $errorsAfter = $errorsAfter.Replace('<cr-button id="errors-button"','<cr-button id="errors-button" title="' + $errorsLabel + '" aria-label="' + $errorsLabel + '"')
        }
        $text = $text.Replace($errorsBefore,$errorsAfter)
    }

    $cardAnchor = '<div id="button-strip" class="layout-horizontal-center cr-secondary-text">'
    if (([regex]::Matches($text,[regex]::Escape($cardAnchor))).Count -ne 1) { throw 'Не найден однозначный шаблон кнопок карточки.' }
    $text = $text.Replace($cardAnchor, $extraControls + "`n" + $cardAnchor)
    # Выравнивание относительно левого края значка: 16px у #main + 6px у рамки значка.
    # cr-button задаёт padding напрямую в :host: переменная --cr-button-padding не действует.
    $quickCss = '#quick-controls{padding:0 16px 4px 22px;display:flex;flex-direction:column;gap:4px}#quick-controls .quick-check{display:flex;align-items:flex-start;gap:6px;cursor:pointer}#quick-controls input{flex:none;margin:2px 0 0}.quick-links{display:flex;gap:8px;align-items:center;flex-wrap:wrap;min-width:0}.quick-icon{border:0;background:transparent;color:inherit;cursor:pointer;font-size:16px;line-height:20px;min-width:20px;min-height:24px;padding:2px 0;border-radius:4px}.quick-icon:hover{background:var(--cr-hover-background-color)}.quick-icon:disabled{opacity:.5;cursor:default}#button-strip{padding-inline-start:18px}#detailsButton,#removeButton{padding:2px 6px;min-width:0;height:auto;min-height:28px;margin-inline-start:4px}#dev-reload-button{margin-inline-start:8px}@media(max-width:550px){#quick-controls{padding-inline-start:18px}#button-strip{padding-inline-start:14px}}'
    # Единый размер SVG и изображений data URI; кнопка остаётся удобной для нажатия.
    $quickCss += '.quick-icon svg,.quick-icon img{display:block;width:' + $IconSize + 'px;height:' + $IconSize + 'px;object-fit:contain}.quick-icon{display:inline-flex;align-items:center;justify-content:center;min-width:24px;min-height:24px}'
    # Положение всей кнопки вместе с областью клика. Закрепляем размер именно
    # чекбокса, чтобы выровнять центры независимо от размера SVG или масштаба.
    $checkboxWidth = 13
    $buttonWidth = [Math]::Max(24, $IconSize)
    $iconShift = ($checkboxWidth - $buttonWidth) / 2 + $IconOffsetAdjustment
    $shiftText = $iconShift.ToString('0.##',[Globalization.CultureInfo]::InvariantCulture)
    $quickCss += '#quick-controls input[type="checkbox"]{width:' + $checkboxWidth + 'px;height:' + $checkboxWidth + 'px}.quick-links .quick-icon{position:relative;inset-inline-start:' + $shiftText + 'px}'
    if (-not ($ShowIncognito -or $ShowFileAccess -or $ShowErrorCollection -or $ShowOptionsLink -or $ShowWebsiteLink -or ($ShowStoreLink -and $StoreLinkStyle -ne 0) -or $UnpackedSourceStyle -ne 0)) { $quickCss += '#quick-controls{display:none}' }
    if ($IdDisplayMode -eq 2) { $quickCss += '#copy-id-row{display:flex;align-items:center;gap:6px;min-width:0;max-width:100%}#copy-id-row #extension-id{flex:0 1 auto}#copy-id-status{flex:none;white-space:nowrap;font-size:11px;line-height:1;color:var(--cr-secondary-text-color)}#copy-id-status[hidden]{display:none!important}#extension-id{display:block;box-sizing:border-box;max-width:100%;min-width:0;border:0;background:transparent;color:var(--cr-secondary-text-color);font:inherit;font-size:11px;text-align:start;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;padding:0;cursor:pointer}#extension-id:hover{text-decoration:underline}#extension-id:focus-visible{outline:2px solid var(--cr-focus-outline-color);outline-offset:2px}' }
    if (-not $ShowIncognito) { $quickCss += '#quick-incognito{display:none!important}' }
    if (-not $ShowFileAccess) { $quickCss += '#quick-files{display:none!important}' }
    if (-not $ShowErrorCollection) { $quickCss += '#quick-errors{display:none!important}' }
    if (-not $ShowOptionsLink) { $quickCss += '#quick-options{display:none!important}' }
    if (-not $ShowWebsiteLink) { $quickCss += '#quick-website{display:none!important}' }
    $quickCss += '.quick-path{display:inline-flex;align-items:baseline;gap:4px;flex-wrap:wrap;min-width:0;max-width:100%}.quick-path-link{display:inline;min-width:0;max-width:100%;border:0;background:transparent;color:var(--cr-link-color);font:inherit;text-align:start;text-decoration:underline;cursor:pointer;padding:0;overflow-wrap:anywhere}'
    if ($UnpackedSourceStyle -ne 1) { $quickCss += '#quick-unpacked-path{display:none!important}' }
    if ($UnpackedSourceStyle -ne 2) { $quickCss += '#quick-unpacked-icon{display:none!important}' }
    if (-not $ShowStoreLink -or $StoreLinkStyle -ne 2) { $quickCss += '#quick-store{display:none!important}' }
    if (-not $ShowStoreLink -or $StoreLinkStyle -ne 1) { $quickCss += '#quick-store-text{display:none!important}' }
    if ($DetailsRemoveAsLinks -and $CardButtonStyle -eq 0) { $quickCss += '#detailsButton,#removeButton{--cr-button-border:none;--cr-button-background-color:transparent;min-width:0;height:auto;min-height:28px;padding:2px 4px;text-decoration:underline;border-radius:4px}' }
    $quickCss += '#main{flex:0 0 auto}#button-strip{margin-top:auto;gap:6px;padding:4px 12px 8px;min-height:36px}#button-strip>div.flex{display:flex;align-items:center;gap:0;flex-wrap:wrap}#button-strip #detailsButton{margin-inline-end:1px}#button-strip .quick-links:empty{display:none}#button-strip .quick-links .quick-icon{position:static}#button-strip #detailsButton,#button-strip #removeButton{margin:0;padding:2px 8px;min-height:28px}#quick-controls:not(:has(.quick-check:not([hidden]))){padding-top:0}#extension-id{width:fit-content;margin:4px 0;padding:4px 7px!important;border-radius:8px;background:var(--cr-hover-background-color)!important;max-width:100%}'
    $actualQuickLinkGap = if ($QuickLinkSpacingMode -eq 0) { 0 } else { $QuickLinkGap }
    $quickCss += '#button-strip .quick-links{margin-inline-start:' + $actualQuickLinkGap + 'px;gap:' + $actualQuickLinkGap + 'px}'
    if ($CardButtonStyle -eq 1) {
        $actionBoxSize = [Math]::Max(28, $ActionIconSize + 8)
        $quickCss += '#button-strip #detailsButton,#button-strip #removeButton{min-width:' + $actionBoxSize + 'px;width:' + $actionBoxSize + 'px;height:' + $actionBoxSize + 'px;padding:3px}#detailsButton svg,#detailsButton img,#removeButton svg,#removeButton img{display:block;width:' + $ActionIconSize + 'px;height:' + $ActionIconSize + 'px;object-fit:contain}'
        if (-not $IconButtonsOutline) { $quickCss += '#button-strip #detailsButton,#button-strip #removeButton{--cr-button-border:none;--cr-button-disabled-border:none}' }
    }
    if ($ErrorsButtonStyle -eq 2) {
        $errorBoxSize = [Math]::Max(28, $ActionIconSize + 8)
        $quickCss += '#button-strip #errors-button{min-width:' + $errorBoxSize + 'px;width:' + $errorBoxSize + 'px;height:' + $errorBoxSize + 'px;padding:3px}#errors-button svg,#errors-button img{display:block;width:' + $ActionIconSize + 'px;height:' + $ActionIconSize + 'px;object-fit:contain}'
        if (-not $IconButtonsOutline) { $quickCss += '#button-strip #errors-button{--cr-button-border:none;--cr-button-disabled-border:none}' }
    } elseif (-not $ErrorsButtonOutline) {
        $quickCss += '#button-strip #errors-button{--cr-button-border:none;--cr-button-disabled-border:none}'
    }
    $text = Append-Css $text 'css`[^`]*#card\{background-color:var\(--cr-card-background-color\)[^`]*`' $quickCss 'дополнительные кнопки'

    [byte[]]$updated = $utf8.GetBytes($text)
    if ($found.Gzip) { [byte[]]$updated = Compress-Resource -Raw $updated -OriginalGzip ([byte[]]$found.Raw) }
    [byte[]]$check = Expand-Resource $updated
    if ($utf8.GetString($check) -cne $text) { throw 'Ошибка проверки сжатия.' }
    $first=[int]$offs[$idx]; $end=[int]$offs[$idx+1]
    $delta=[long]$updated.Length-($end-$first)
    $newLen=[long]$data.Length+$delta
    if ($newLen -gt [int]::MaxValue -or $newLen -le 0) { throw 'Недопустимый размер результата.' }
    [byte[]]$result = New-Object byte[] ([int]$newLen)
    [Array]::Copy($data,0,$result,0,$first)
    [Array]::Copy($updated,0,$result,$first,$updated.Length)
    [Array]::Copy($data,$end,$result,($first+$updated.Length),($data.Length-$end))
    for ($k=$idx+1; $k -le $n; $k++) {
        $offset=$offs[$k]+$delta
        if ($offset -lt 0 -or $offset -gt [uint32]::MaxValue) { throw 'Переполнение смещения.' }
        [byte[]]$v=[BitConverter]::GetBytes([uint32]$offset)
        [Array]::Copy($v,0,$result,($h+$k*6+2),4)
    }
    # До и после изменённого ресурса данные скопированы побайтово без изменений;
    # в заголовке изменены только необходимые смещения. Alias сохранены.
    $f = New-Object System.IO.FileStream($dst,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
    try { $f.Write($result,0,$result.Length) } finally { $f.Dispose() }
    Write-Host "Готово. PAK v$version, ресурс $($ids[$idx]), адаптивная сетка до $MaxColumns колонок, ширина $CardWidth px."
    Write-Host "Оригинал SHA256: $(Sha256 $data)"
    Write-Host "Результат SHA256: $(Sha256 $result)"
    Write-Host "Создан: $dst"
    Write-Host "Brotli-ресурсов пропущено: $skippedBr."
    if ($InstallImmediately) {
        # Проверяем, что оригинал не изменился с момента чтения.
        if ((Sha256 ([IO.File]::ReadAllBytes($src))) -ne (Sha256 $data)) {
            throw "Исходный файл изменился во время обработки. Автозамена отменена; результат сохранён: $dst"
        }
        # File.Move не перезаписывает существующие файлы. В случае сбоя второй
        # операции пытаемся вернуть оригинал; результат остаётся отдельно.
        try {
            [IO.File]::Move($src, $backup)
        } catch {
            throw "Не удалось создать резервную копию. Закройте браузер и проверьте права. Оригинал не переименован; результат: $dst. $($_.Exception.Message)"
        }
        try {
            [IO.File]::Move($dst, $src)
        } catch {
            $reason = $_.Exception.Message
            try {
                [IO.File]::Move($backup, $src)
                throw "Не удалось установить патч: $reason. Оригинал восстановлен; результат остался: $dst"
            } catch {
                if ([IO.File]::Exists($backup)) {
                    throw "Не удалось установить патч или автоматически восстановить оригинал. Вручную верните $backup как $src. Результат: $dst. Причина: $reason"
                }
                throw
            }
        }
        Write-Host "Установлен: $src"
        Write-Host "Резервная копия оригинала: $backup"
    } else {
        Write-Host 'Оригинал не изменён. Закройте браузер, сохраните резервную копию и замените файл вручную.'
    }
} catch {
    Write-Host "ОШИБКА: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
