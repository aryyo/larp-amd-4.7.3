# Replaces this package's program files with those of a release zip. Started by the launcher's
# "Check for updates" from a copy in the temp folder (the files it replaces include itself), in a
# window of its own that says what it does.
#   -Root     the package's folder (where launcher.cmd is)
#   -Url      the release's zip
#   -Sha256   the zip's SHA-256 where the release names one: the download is checked against it
#   -Tag      the release's version, for the messages
#   -NoLaunch does not open the launcher again (for tests)
# Kept as they are: options.ini, launcher.ini, game-dir.txt, controls.ini, bindings.ini, data\ (saves and
# settings), cache\ (shaders), logs\. The program folder of before is kept once as bin.before-update.
param([Parameter(Mandatory = $true)][string]$Root, [Parameter(Mandatory = $true)][string]$Url, [string]$Sha256 = '', [string]$Tag = '', [switch]$NoLaunch)
$ErrorActionPreference = 'Stop'
$keep = 'options.ini', 'launcher.ini', 'game-dir.txt', 'controls.ini', 'bindings.ini', 'data', 'cache', 'logs'
$tmp = Join-Path $env:TEMP "larp-update-$(Get-Random)"
try {
    if (-not (Test-Path (Join-Path $Root 'bin'))) { throw "$Root is not a larp-amd folder" }
    if (Get-Process larp -ErrorAction SilentlyContinue) { throw 'the game is running: close it and press "Check for updates" again' }
    New-Item -ItemType Directory -Force $tmp | Out-Null
    $zip = Join-Path $tmp 'release.zip'
    Write-Host "larp-amd: downloading release $Tag ..."
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    # Windows' own transfer service shows its progress; where it is not there, a plain download
    try { Start-BitsTransfer -Source $Url -Destination $zip -DisplayName "larp-amd $Tag" -ErrorAction Stop }
    catch { (New-Object Net.WebClient).DownloadFile($Url, $zip) }
    if ($Sha256) {
        if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $Sha256.ToUpperInvariant()) { throw 'the download is not the release''s file (its checksum differs); nothing was changed' }
        Write-Host 'checksum: as the release names it'
    } else { Write-Host 'checksum: the release names none' }
    Write-Host 'unpacking ...'
    Expand-Archive -LiteralPath $zip -DestinationPath (Join-Path $tmp 'x')
    # the package: the folder that holds bin\larp.exe (at the zip's top, or one folder down)
    $exe = Get-ChildItem (Join-Path $tmp 'x') -Recurse -Filter larp.exe | Where-Object { $_.Directory.Name -eq 'bin' } | Select-Object -First 1
    if (-not $exe) { throw 'there is no bin\larp.exe in the download; nothing was changed' }
    $from = $exe.Directory.Parent.FullName
    # the program folder of now, kept once: to go back, close everything and put it in place of bin
    $old = Join-Path $Root 'bin.before-update'
    if (Test-Path $old) { Remove-Item -LiteralPath $old -Recurse -Force }
    Write-Host 'keeping the program folder of before as bin.before-update ...'
    Copy-Item -LiteralPath (Join-Path $Root 'bin') -Destination $old -Recurse
    Write-Host 'putting the new files in place ...'
    foreach ($item in Get-ChildItem -LiteralPath $from -Force) {
        if (($keep -contains $item.Name) -and (Test-Path (Join-Path $Root $item.Name))) { Write-Host "  kept: $($item.Name)"; continue }
        Copy-Item -LiteralPath $item.FullName -Destination $Root -Recurse -Force
    }
    Write-Host "Updated to $Tag. Settings, saves, shader cache and logs are as they were."
    Write-Host 'If the release notes say so, the first start builds the shaders again (about 20 minutes).'
} catch {
    Write-Host "NOT updated: $($_.Exception.Message)" -ForegroundColor Yellow
    if (-not $NoLaunch) { [void](Read-Host 'Press Enter to close') }
    exit 1
} finally {
    if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}
if (-not $NoLaunch) {
    $launcher = Join-Path $Root 'bin\launcher2.ps1'
    if (-not (Test-Path $launcher)) { $launcher = Join-Path $Root 'bin\launcher.ps1' }
    Start-Sleep -Seconds 2
    Start-Process powershell -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-STA', '-File', "`"$launcher`"" -WorkingDirectory $Root
}
