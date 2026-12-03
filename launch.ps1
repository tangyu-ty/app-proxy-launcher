$ErrorActionPreference = 'Stop'
$apps = @(foreach ($line in Get-Content -LiteralPath (Join-Path $PSScriptRoot 'apps.conf') -Encoding UTF8) {
    $line = $line.Trim()
    if (!$line -or $line.StartsWith('#')) { continue }
    if ($line -match '^\[([^\]]+)\]$') {
        $item = @{ name = $Matches[1] }
        $item
    } elseif ($item -and $line -match '^(windows|macos|mode)\s*=\s*(.*)$') {
        $item[$Matches[1]] = $Matches[2]
    } elseif ($line.Split('|').Count -eq 4) {
        $label,$win,$mac,$kind = $line.Split('|')
        @{ name=$label; windows=$win; macos=$mac; mode=$kind }
    } else { throw "Invalid apps.conf line: $line" }
})
if (!$apps.Count) { throw 'Add an app to apps.conf first.' }
$i = 1
if ($apps.Count -gt 1) {
    for ($n=0; $n -lt $apps.Count; $n++) { Write-Host ($n+1) ($apps[$n].name) }
    $i = Read-Host 'Choose apps (e.g. 1,3)'
}
$choice = "$i".Trim()
if ($apps.Count -lt 10 -and $choice -match '^[1-9]{2,}$') { $choice = ($choice.ToCharArray() -join ',') }
if ($choice -notmatch '^[1-9][0-9]*(\s*,\s*[1-9][0-9]*)*$') { throw 'Invalid selection.' }
$indices = @($choice.Split(',') | ForEach-Object { [int]$_ } | Select-Object -Unique)
foreach ($i in $indices) { if ($i -gt $apps.Count) { throw 'Invalid selection.' } }
foreach ($i in $indices) {
$selected = $apps[$i-1]
$name,$path,$mode = $selected.name,$selected.windows,$selected.mode
$exe = Get-Item -LiteralPath ([Environment]::ExpandEnvironmentVariables($path))
if ($mode -notin 'electron','env') { throw 'Unknown launch mode.' }
if (Get-Process -Name $exe.BaseName -ErrorAction SilentlyContinue | Where-Object Path -eq $exe.FullName) {
    Add-Type -AssemblyName System.Windows.Forms
    $message = "$name 已经运行。要使用本次代理设置，请先完全退出该应用，再重新启动。`r`n`r`n$name is already running. Quit it completely, then launch it again to use these proxy settings."
    [void][System.Windows.Forms.MessageBox]::Show($message, '应用已经运行 / App already running', 'OK', 'Information')
    continue
}
if (!$launchMode) {
    $p = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
    if (!$p.ProxyEnable) {
        Add-Type -AssemblyName System.Windows.Forms
        $answer = [System.Windows.Forms.MessageBox]::Show("当前系统代理未开启。是否不走代理启动所选软件？选择否退出。`r`n`r`nSystem proxy is off. Launch without a proxy? Select No to exit.", '启动方式 / Launch mode', 'YesNo', 'Question', 'Button2')
        if ($answer -ne 'Yes') { return }
        foreach ($key in 'HTTP_PROXY','HTTPS_PROXY','ALL_PROXY') { Remove-Item "Env:$key" -ErrorAction SilentlyContinue }
        $env:NO_PROXY = '*'
        $launchMode = '--no-proxy-server'
    } elseif ($p.ProxyServer -match '^(?:http://)?([a-zA-Z0-9.-]+:[0-9]+)$') {
        $proxy = 'http://' + $Matches[1]
        $env:HTTP_PROXY = $proxy
        $env:HTTPS_PROXY = $proxy
        $env:NO_PROXY = 'localhost,127.0.0.1,::1'
        $launchMode = "--proxy-server=$proxy"
    } else { throw 'Configure a single HTTP or mixed system proxy endpoint.' }
}
if ($mode -eq 'electron') { Start-Process $exe.FullName -ArgumentList $launchMode } else { Start-Process $exe.FullName }
}

