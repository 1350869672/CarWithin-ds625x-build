# 一键把 CarWithin(DS625X 修复版) 编成 IPA，并下载到桌面
# 用法：右键“使用 PowerShell 运行”，或在 PowerShell 里：
#   powershell -ExecutionPolicy Bypass -File .\生成IPA.ps1
param(
    [string]$RepoName = "CarWithin-ds625x",
    [string]$Workflow = "build-ipa.yml"
)

$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$zip  = Join-Path $here "CarWithin-ds625x-buildkit.zip"
$desktop = [Environment]::GetFolderPath("Desktop")

function Info($m) { Write-Host "[*] $m" -ForegroundColor Cyan }
function Ok($m)   { Write-Host "[+] $m" -ForegroundColor Green }
function Bad($m)  { Write-Host "[!] $m" -ForegroundColor Yellow }

if (-not (Test-Path $zip)) { Bad "找不到 $zip（请把本脚本和 buildkit.zip 放同一目录）"; exit 1 }

# ---------- 情况 1：有 gh CLI 且已登录 -> 全自动 ----------
$gh = Get-Command gh -ErrorAction SilentlyContinue
if ($gh) {
    $auth = (& gh auth status 2>&1 | Out-String)
    if ($auth -notmatch "Logged in") {
        Bad "gh 已安装但未登录，先执行： gh auth login"
        exit 1
    }
    Info "GitHub CLI 已就绪，开始全自动构建"

    $work = Join-Path $env:TEMP ("cw-" + [guid]::NewGuid().ToString("N").Substring(0,8))
    New-Item -ItemType Directory -Path $work | Out-Null
    Expand-Archive -Path $zip -DestinationPath $work -Force
    Push-Location $work

    git init -q
    git add -A
    git -c user.email=build@local -c user.name=build commit -qm "CarWithin DS625X patch"
    git branch -M main

    Info "创建私有仓库 $RepoName 并推送…"
    & gh repo create $RepoName --private --source=. --remote=origin --push
    if ($LASTEXITCODE -ne 0) { Bad "仓库创建/推送失败（可能同名仓库已存在，换个 -RepoName 再试）"; Pop-Location; exit 1 }

    Start-Sleep -Seconds 5
    Info "触发 Actions 编译…"
    & gh workflow run $Workflow
    Start-Sleep -Seconds 8

    $runId = (& gh run list --workflow $Workflow --limit 1 --json databaseId -q ".[0].databaseId")
    if (-not $runId) { Bad "没拿到 workflow run id，去仓库 Actions 页面手动看一下"; Pop-Location; exit 1 }
    Info "等待构建（约 5~10 分钟）run=$runId"
    & gh run watch $runId --exit-status
    if ($LASTEXITCODE -ne 0) { Bad "构建失败：gh run view $runId --log-failed"; Pop-Location; exit 1 }

    $out = Join-Path $desktop "CarWithin-ds625x"
    New-Item -ItemType Directory -Force -Path $out | Out-Null
    & gh run download $runId -n CarWithin-ds625x-unsigned-ipa -D $out
    Pop-Location

    $ipa = Get-ChildItem $out -Filter *.ipa -Recurse | Select-Object -First 1
    if ($ipa) { Ok "IPA 已放到桌面：$($ipa.FullName)" }
    else { Bad "构建成功但没找到 ipa，去 Actions 页面下载 Artifacts" }
    Ok "装法：把 ipa 传到 iPhone → 分享/用 TrollStore 打开 → Install"
    exit 0
}

# ---------- 情况 2：没有 gh -> 引导网页操作 ----------
Bad "没检测到 GitHub CLI（gh）。两种办法："
Write-Host ""
Write-Host "办法 A（推荐，5 分钟，不用装任何东西）" -ForegroundColor White
Write-Host "  1) 打开 https://github.com/new ，仓库名填 $RepoName ，选 Private，Create"
Write-Host "  2) 在新仓库页点 'uploading an existing file'，把本压缩包解压后的【所有文件和文件夹】拖进去，Commit"
Write-Host "     （注意要包含 .github 文件夹和 App 文件夹，解压后直接全选上传）"
Write-Host "  3) 打开 仓库 → Actions → 左侧 build-ipa → Run workflow → 绿色按钮"
Write-Host "  4) 5~10 分钟后，任务页底部 Artifacts 下载 CarWithin-ds625x-unsigned-ipa.zip，里面就是 ipa"
Write-Host ""
Write-Host "办法 B：装 gh 后重跑本脚本，全自动（winget install GitHub.cli 然后 gh auth login）"
Write-Host ""
Info "现在帮你打开建仓库页面…"
Start-Process "https://github.com/new"
