<#
.SYNOPSIS
    自动检测本机 VPN / 代理地址，并通过它把本仓库推送到 GitHub。

.DESCRIPTION
    适用场景：VPN 开着、浏览器能打开 GitHub，但 git push 直连失败。
    原因：git 不读取 Windows 的"系统代理"设置，必须显式告诉它代理地址。

    本脚本按以下顺序寻找可用线路，第一条能连通 GitHub 的即被采用：
      1. 命令行 -Proxy 参数
      2. 仓库 / 全局 git 配置里的代理（remote.<名称>.proxy、http.<url>.proxy、http.proxy）
      3. 环境变量 HTTPS_PROXY / HTTP_PROXY / ALL_PROXY
      4. Windows 系统代理（VPN 软件开启"系统代理"时写入的地址，最常见）
      5. 扫描本机常见代理端口（7897、7890、1080、10808 等），逐个实测
      6. 以上都不通则直连
    代理参数只通过 -c 传给本次 git 命令，不会修改任何 git 配置。

.PARAMETER RepoPath
    仓库路径。默认取脚本所在目录；若那里不是 git 仓库，则取当前目录。
.PARAMETER Branch
    要推送的分支。默认为仓库当前所在分支。
.PARAMETER RemoteName
    远程名称，默认 origin。若其地址与 RemoteUrl 不一致，会在所有远程中查找匹配项；
    都不匹配时直接按 RemoteUrl 推送。
.PARAMETER RemoteUrl
    目标仓库地址。默认 https://github.com/whybe1231/opencv-learning.git
.PARAMETER Proxy
    手动指定代理地址，例如 http://127.0.0.1:7897。指定后跳过自动检测。
.PARAMETER NoProxy
    强制直连，不使用任何代理。
.PARAMETER TestOnly
    只检测哪条线路能连通 GitHub、显示待推送的提交，不真正推送。
.PARAMETER TimeoutSeconds
    每条线路的连通性测试超时秒数，默认 30。

.EXAMPLE
    .\push-github.ps1
    自动寻找可用代理并推送当前分支。
.EXAMPLE
    .\push-github.ps1 -TestOnly
    只检测线路、查看有几个提交待推送。
.EXAMPLE
    .\push-github.ps1 -Proxy http://127.0.0.1:7897
    手动指定代理。
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\push-github.ps1
    新机器上若提示"此系统上禁止运行脚本"，改用这种方式启动。

.NOTES
    退出码：0 成功或无需推送；1 仓库状态异常或推送失败；2 没有任何线路能连通 GitHub。
#>
[CmdletBinding()]
param(
    [string]$RepoPath,
    [string]$Branch,
    [string]$RemoteName = 'origin',
    [string]$RemoteUrl = 'https://github.com/whybe1231/opencv-learning.git',
    [string]$Proxy,
    [switch]$NoProxy,
    [switch]$TestOnly,
    [int]$TimeoutSeconds = 30
)

$ErrorActionPreference = 'Continue'
# 让 git 输出的中文（提交信息、文件名等）在控制台正确显示而不是乱码
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

# ---------------- 输出辅助 ----------------
function Write-Step { param([string]$Message) Write-Host "==> $Message" -ForegroundColor Cyan }
function Write-Ok   { param([string]$Message) Write-Host "[OK]   $Message" -ForegroundColor Green }
function Write-Note { param([string]$Message) Write-Host "[注意] $Message" -ForegroundColor Yellow }
function Write-Bad  { param([string]$Message) Write-Host "[失败] $Message" -ForegroundColor Red }

# ---------------- 调用 git（捕获输出，带超时）----------------
function ConvertTo-QuotedArg {
    param([string]$Argument)
    if ($Argument -match '[\s"]') { '"' + $Argument.Replace('"', '\"') + '"' } else { $Argument }
}

function Invoke-GitCapture {
    param(
        [string]$WorkDir,
        [string[]]$GitArgs,
        [int]$Timeout = 30,
        # 测试阶段禁止 git 在终端里弹出账号密码提示（提示会被捕获而用户看不到，导致干等超时）
        [switch]$NoTerminalPrompt
    )
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = 'git'
    $psi.Arguments = (($GitArgs | ForEach-Object { ConvertTo-QuotedArg $_ }) -join ' ')
    $psi.WorkingDirectory = $WorkDir
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
    $psi.StandardErrorEncoding = [System.Text.Encoding]::UTF8
    if ($NoTerminalPrompt) { $psi.EnvironmentVariables['GIT_TERMINAL_PROMPT'] = '0' }

    $p = New-Object System.Diagnostics.Process
    $p.StartInfo = $psi
    [void]$p.Start()
    $outTask = $p.StandardOutput.ReadToEndAsync()
    $errTask = $p.StandardError.ReadToEndAsync()
    $timedOut = -not $p.WaitForExit($Timeout * 1000)
    if ($timedOut) {
        try { $p.Kill() } catch { }
        $p.WaitForExit()
    }
    $result = [pscustomobject]@{ ExitCode = -1; StdOut = ''; StdErr = ''; TimedOut = $timedOut }
    try { $result.ExitCode = $p.ExitCode } catch { }
    try { $result.StdOut = $outTask.Result } catch { }
    try { $result.StdErr = $errTask.Result } catch { }
    $p.Dispose()
    return $result
}

function Get-LastLine {
    param([string]$Text)
    $lines = @($Text -split '\r?\n' | Where-Object { $_.Trim() })
    if ($lines.Count -eq 0) { return '' }
    $last = $lines[$lines.Count - 1].Trim()
    if ($last.Length -gt 160) { $last = $last.Substring(0, 160) + '...' }
    return $last
}

# ---------------- 代理地址解析 ----------------
# 统一成 git 能用的形式：http://host:port 或 socks5h://host:port（h 表示域名交给代理解析，可绕过 DNS 污染）
function ConvertTo-ProxyUrl {
    param([string]$Raw)
    if (-not $Raw) { return $null }
    $v = $Raw.Trim()
    $scheme = ''
    if ($v -match '^([a-zA-Z][a-zA-Z0-9+.-]*)://') {
        $scheme = $Matches[1].ToLower()
        $v = $v.Substring($Matches[0].Length)
    }
    if ($scheme -eq 'https')     { return "https://$v" }
    if ($scheme -like 'socks*')  { return "socks5h://$v" }
    return "http://$v"
}

# Windows 系统代理的 ProxyServer 有两种写法：
#   127.0.0.1:7897
#   http=127.0.0.1:7897;https=127.0.0.1:7897;socks=127.0.0.1:7897
function Parse-ProxyServer {
    param([string]$Server)
    if (-not $Server) { return $null }
    $entries = @{}
    $single = $null
    foreach ($part in ($Server -split ';')) {
        $p = $part.Trim()
        if (-not $p) { continue }
        if ($p -match '^([^=]+)=(.+)$') { $entries[$Matches[1].Trim().ToLower()] = $Matches[2].Trim() } else { $single = $p }
    }
    if ($entries.Count -gt 0) {
        foreach ($k in 'https', 'http', 'socks', 'socks5') {
            if ($entries.ContainsKey($k)) {
                $v = $entries[$k]
                if ($k -like 'socks*' -and $v -notmatch '://') { $v = "socks5h://$v" }
                return (ConvertTo-ProxyUrl $v)
            }
        }
    }
    if ($single) { return (ConvertTo-ProxyUrl $single) }
    return $null
}

# ---------------- 本机正在监听的端口 ----------------
function Get-ListeningPorts {
    $ports = @()
    try {
        $ports = @(Get-NetTCPConnection -State Listen -ErrorAction Stop |
            Where-Object { $_.LocalAddress -in @('127.0.0.1', '0.0.0.0', '::', '::1') } |
            ForEach-Object { [int]$_.LocalPort } | Sort-Object -Unique)
    } catch { }
    if ($ports.Count -eq 0) {
        try {
            $ports = @(netstat -ano -p TCP 2>$null | ForEach-Object {
                if ($_ -match '^\s*TCP\s+\S+:(\d+)\s+\S+\s+LISTENING') { [int]$Matches[1] }
            } | Sort-Object -Unique)
        } catch { }
    }
    return ,$ports
}

function Add-ProxyCandidate {
    param($List, [string]$Url, [string]$Source)
    if (-not $Url) { return }
    foreach ($c in $List) { if ($c.Url -eq $Url) { return } }
    $List.Add([pscustomobject]@{ Url = $Url; Source = $Source; GitArgs = @('-c', "http.proxy=$Url") })
}

function Normalize-RepoUrl {
    param([string]$Url)
    if (-not $Url) { return '' }
    return (($Url.Trim().ToLower() -replace '/+$', '') -replace '\.git$', '')
}

# ================= 0. 前置检查：git、仓库、分支 =================
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Bad '未找到 git 命令，请先安装 Git for Windows（安装时勾选加入 PATH）。'
    exit 1
}

$repoCandidates = @()
if ($RepoPath) { $repoCandidates += $RepoPath }
if ($PSScriptRoot) { $repoCandidates += $PSScriptRoot }
$repoCandidates += (Get-Location).Path
$repoDir = $null
foreach ($c in $repoCandidates) {
    if (-not $c -or -not (Test-Path -LiteralPath $c)) { continue }
    try { $abs = (Resolve-Path -LiteralPath $c).ProviderPath } catch { continue }
    $r = Invoke-GitCapture -WorkDir $abs -GitArgs @('rev-parse', '--show-toplevel') -Timeout 20
    if ($r.ExitCode -eq 0 -and $r.StdOut.Trim()) { $repoDir = $r.StdOut.Trim(); break }
}
if (-not $repoDir) {
    Write-Bad "在 $($repoCandidates -join ' ; ') 下都没有找到 git 仓库，请用 -RepoPath 指定仓库目录。"
    exit 1
}

if (-not $Branch) {
    $r = Invoke-GitCapture -WorkDir $repoDir -GitArgs @('rev-parse', '--abbrev-ref', 'HEAD') -Timeout 20
    $Branch = $r.StdOut.Trim()
    if (-not $Branch -or $Branch -eq 'HEAD') {
        Write-Bad '仓库处于游离 HEAD 状态（detached HEAD），请用 -Branch 指定要推送的分支。'
        exit 1
    }
}

# ================= 1. 确定推送目标：优先用已配置的同名远程，这样本地跟踪引用会随推送更新 =================
$target = $null
$targetUrl = $RemoteUrl
$targetIsUrl = $false
$remoteNames = @((Invoke-GitCapture -WorkDir $repoDir -GitArgs @('remote') -Timeout 20).StdOut -split '\r?\n' |
    ForEach-Object { $_.Trim() } | Where-Object { $_ })
$wanted = Normalize-RepoUrl $RemoteUrl
foreach ($n in $remoteNames) {
    $u = (Invoke-GitCapture -WorkDir $repoDir -GitArgs @('remote', 'get-url', '--push', $n) -Timeout 20).StdOut.Trim()
    if ((Normalize-RepoUrl $u) -eq $wanted) { $target = $n; $targetUrl = $u; break }
}
if (-not $target) {
    $target = $RemoteUrl
    $targetIsUrl = $true
    if ($remoteNames -contains $RemoteName) {
        Write-Note "远程 '$RemoteName' 的地址与目标不一致，本次直接按地址推送。如需固定，可执行：git remote set-url $RemoteName $RemoteUrl"
    } else {
        Write-Note "本仓库尚未配置指向该地址的远程，本次直接按地址推送。如需固定，可执行：git remote add $RemoteName $RemoteUrl"
    }
}
$isHttp = $targetUrl -match '^https?://'

Write-Step '推送准备'
Write-Host "  仓库：$repoDir"
Write-Host "  分支：$Branch"
Write-Host "  目标：$target  ($targetUrl)"

# ================= 2. 收集候选线路 =================
$lines = New-Object System.Collections.Generic.List[object]
# 直连：显式把代理置空，连环境变量里可能残留的代理也一并屏蔽
$directArgs = @('-c', 'http.proxy=')
if (-not $targetIsUrl) { $directArgs += @('-c', "remote.$target.proxy=") }

if ($NoProxy -or -not $isHttp) {
    if (-not $isHttp) { Write-Note '远程不是 http(s) 地址，代理设置对 SSH 不生效，将直接推送。' }
    if ($NoProxy) { Write-Note '指定了 -NoProxy，跳过代理检测。' }
}
elseif ($Proxy) {
    Add-ProxyCandidate -List $lines -Url (ConvertTo-ProxyUrl $Proxy) -Source '命令行 -Proxy'
}
else {
    # 2a. git 自身配置
    $cfgQueries = @(
        @('config', '--get-urlmatch', 'http.proxy', 'https://github.com'),
        @('config', '--get', 'http.proxy')
    )
    if (-not $targetIsUrl) { $cfgQueries = @(@('config', '--get', "remote.$target.proxy")) + $cfgQueries }
    foreach ($q in $cfgQueries) {
        $r = Invoke-GitCapture -WorkDir $repoDir -GitArgs $q -Timeout 15
        if ($r.ExitCode -eq 0 -and $r.StdOut.Trim()) {
            Add-ProxyCandidate -List $lines -Url (ConvertTo-ProxyUrl $r.StdOut.Trim()) -Source 'git 配置'
            break
        }
    }
    # 2b. 环境变量
    foreach ($name in 'HTTPS_PROXY', 'HTTP_PROXY', 'ALL_PROXY') {
        $v = [Environment]::GetEnvironmentVariable($name)
        if ($v) { Add-ProxyCandidate -List $lines -Url (ConvertTo-ProxyUrl $v) -Source "环境变量 $name" }
    }
    # 2c. Windows 系统代理（VPN 软件开"系统代理"时写在这里）
    $reg = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings' -ErrorAction SilentlyContinue
    if ($reg -and $reg.ProxyEnable -eq 1) {
        $bypassAll = @($reg.ProxyOverride -split ';') -contains '*'
        $sp = $null
        if (-not $bypassAll) { $sp = Parse-ProxyServer $reg.ProxyServer }
        if ($sp) {
            Write-Note "检测到 Windows 系统代理：$($reg.ProxyServer)  →  $sp"
            Add-ProxyCandidate -List $lines -Url $sp -Source 'Windows 系统代理'
        }
    }
    # 2d. 扫描本机常见代理端口（VPN 没开"系统代理"或用的是 TUN 模式时的兜底）
    $commonPorts = @(7897, 7890, 7891, 7898, 1080, 10808, 10809, 2080, 2081, 8080, 8888, 8118, 33210, 12333, 20171, 20172)
    $listening = Get-ListeningPorts
    foreach ($port in $commonPorts) {
        if ($listening -notcontains $port) { continue }
        Add-ProxyCandidate -List $lines -Url "http://127.0.0.1:$port" -Source "本机监听端口 $port"
        Add-ProxyCandidate -List $lines -Url "socks5h://127.0.0.1:$port" -Source "本机监听端口 $port"
    }
}
# 直连永远排在最后兜底
$lines.Add([pscustomobject]@{ Url = ''; Source = '直连'; GitArgs = $directArgs })

# ================= 3. 逐条实测连通性 =================
Write-Step "测试哪条线路能连通远端（每条最多 $TimeoutSeconds 秒）"
$chosen = $null
$remoteSha = ''
$failures = @()
$index = 0
foreach ($c in $lines) {
    $index++
    $label = if ($c.Url) { $c.Url } else { '直连' }
    Write-Host ("  [{0}/{1}] {2}（来源：{3}） " -f $index, $lines.Count, $label, $c.Source) -NoNewline
    $testArgs = @($c.GitArgs) + @('-c', 'http.lowSpeedLimit=1', '-c', 'http.lowSpeedTime=15',
        'ls-remote', '--heads', $target, "refs/heads/$Branch")
    $sw = [Diagnostics.Stopwatch]::StartNew()
    $r = Invoke-GitCapture -WorkDir $repoDir -GitArgs $testArgs -Timeout $TimeoutSeconds -NoTerminalPrompt
    $sw.Stop()
    if ($r.ExitCode -eq 0) {
        Write-Ok ("通了，{0:N1} 秒" -f $sw.Elapsed.TotalSeconds)
        $chosen = $c
        $first = @($r.StdOut -split '\r?\n' | Where-Object { $_.Trim() }) | Select-Object -First 1
        if ($first) { $remoteSha = ($first -split '\s+')[0] }
        break
    }
    $why = if ($r.TimedOut) { "超过 $TimeoutSeconds 秒无响应" } else { Get-LastLine $r.StdErr }
    Write-Bad $why
    $failures += "$label（$($c.Source)）→ $why"
}

if (-not $chosen) {
    Write-Bad "没有任何线路能连通 $targetUrl"
    $failures | ForEach-Object { Write-Host "  - $_" }
    if (($failures -join "`n") -match 'could not read Username|Authentication failed|401|403') {
        Write-Note '线路其实是通的，卡在 GitHub 登录凭据上：请先在终端手动执行一次 git push 完成登录，再运行本脚本。'
    } else {
        Write-Note '请确认：1) VPN 已开启且节点可用（浏览器能打开 github.com 不代表 git 能直连）；2) 若 VPN 的本地端口不是常见值，用 -Proxy http://127.0.0.1:端口 指定。'
    }
    exit 2
}

# ================= 4. 对比本地与远端 =================
$r = Invoke-GitCapture -WorkDir $repoDir -GitArgs @('rev-parse', '--verify', $Branch) -Timeout 20
if ($r.ExitCode -ne 0) {
    Write-Bad "本地不存在分支 '$Branch'，请用 -Branch 指定。"
    exit 1
}
$localSha = $r.StdOut.Trim()

$dirty = @((Invoke-GitCapture -WorkDir $repoDir -GitArgs @('status', '--porcelain') -Timeout 30).StdOut -split '\r?\n' |
    Where-Object { $_.Trim() }).Count
if ($dirty -gt 0) { Write-Note "工作区有 $dirty 处未提交的改动；本脚本只推送已提交的内容，这些改动不会上传。" }

if ($remoteSha -eq $localSha) {
    Write-Ok "远端 $Branch 已是最新（$($localSha.Substring(0, 7))），无需推送。"
    exit 0
}
if ($remoteSha) {
    # 远端提交必须在本地历史之内，否则推送会被拒绝
    $ff = Invoke-GitCapture -WorkDir $repoDir -GitArgs @('merge-base', '--is-ancestor', $remoteSha, $localSha) -Timeout 20
    if ($ff.ExitCode -ne 0) {
        Write-Bad "远端 $Branch 有本地没有的提交（$($remoteSha.Substring(0, 7))），直接推送会被拒绝。请先执行 git pull --rebase $target $Branch，处理完再运行本脚本。"
        exit 1
    }
    $count = (Invoke-GitCapture -WorkDir $repoDir -GitArgs @('rev-list', '--count', "${remoteSha}..${localSha}") -Timeout 20).StdOut.Trim()
    $logArgs = @('log', '--oneline', '--max-count=10', "${remoteSha}..${localSha}")
} else {
    $count = (Invoke-GitCapture -WorkDir $repoDir -GitArgs @('rev-list', '--count', $localSha) -Timeout 20).StdOut.Trim()
    $logArgs = @('log', '--oneline', '--max-count=10', $localSha)
    Write-Note "远端尚无 $Branch 分支，本次推送会新建它。"
}
Write-Step "待推送 $count 个提交到 $target/$Branch："
@((Invoke-GitCapture -WorkDir $repoDir -GitArgs $logArgs -Timeout 20).StdOut -split '\r?\n') |
    Where-Object { $_.Trim() } | ForEach-Object { Write-Host "  $_" }

if ($TestOnly) {
    Write-Note '指定了 -TestOnly，到此为止，未执行推送。'
    exit 0
}

# ================= 5. 推送 =================
$routeName = if ($chosen.Url) { $chosen.Url } else { '直连' }
Write-Step "开始推送（线路：$routeName）"
# postBuffer 调大：避免几亿字节的数据用分块传输，部分线路对长时间分块上传会直接重置
$pushArgs = @($chosen.GitArgs) + @('-c', 'http.postBuffer=524288000', '-c', 'http.version=HTTP/1.1',
    'push', '--progress', $target, $Branch)
$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = 'git'
$psi.Arguments = (($pushArgs | ForEach-Object { ConvertTo-QuotedArg $_ }) -join ' ')
$psi.WorkingDirectory = $repoDir
$psi.UseShellExecute = $false
$psi.CreateNoWindow = $true
$psi.RedirectStandardOutput = $true
$psi.RedirectStandardError = $true
$psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
$psi.StandardErrorEncoding = [System.Text.Encoding]::UTF8
$p = New-Object System.Diagnostics.Process
$p.StartInfo = $psi
[void]$p.Start()
$outTask = $p.StandardOutput.ReadToEndAsync()
# 实时转发 git 的输出：push 的进度写在 stderr 里、用 \r 原地刷新，逐段读出再写宿主，任何环境下都看得见
$buf = New-Object char[] 4096
try {
    while ($true) {
        $n = $p.StandardError.Read($buf, 0, $buf.Length)
        if ($n -le 0) { break }
        Write-Host -NoNewline (-join $buf[0..($n - 1)])
    }
} catch { }
$p.WaitForExit()
$pushCode = $p.ExitCode
try { [void]$outTask.Result } catch { }
$p.Dispose()
if ($pushCode -ne 0) {
    Write-Bad "git push 返回 $pushCode。如果是传输中途断开（Connection was reset），直接重新运行本脚本再试一次即可。"
    exit 1
}

# ================= 6. 复核 =================
Write-Step '核对远端'
$verifyArgs = @($chosen.GitArgs) + @('ls-remote', '--heads', $target, "refs/heads/$Branch")
$v = Invoke-GitCapture -WorkDir $repoDir -GitArgs $verifyArgs -Timeout $TimeoutSeconds -NoTerminalPrompt
$nowRemote = ''
if ($v.ExitCode -eq 0) {
    $first = @($v.StdOut -split '\r?\n' | Where-Object { $_.Trim() }) | Select-Object -First 1
    if ($first) { $nowRemote = ($first -split '\s+')[0] }
}
if ($nowRemote -eq $localSha) {
    Write-Ok "推送成功：远程 $Branch = $($localSha.Substring(0, 7))"
} elseif ($v.ExitCode -ne 0) {
    Write-Note "推送命令已成功返回，但复核时连不上远端（$(Get-LastLine $v.StdErr)）。可打开 $targetUrl 确认。"
} else {
    Write-Note "推送命令已成功返回，但远端 $Branch 当前为 $nowRemote，与本地 $localSha 不一致，请打开 $targetUrl 确认。"
}
if ($targetIsUrl) {
    Write-Note "本次按地址推送，本地的 $RemoteName/$Branch 跟踪引用不会更新，git status 可能仍显示 ahead，属正常现象。"
}
exit 0
