param(
    [Parameter(Mandatory = $true)][string]$Version,
    [string]$NotesFile = "docs\notes-$Version.md",
    [string]$Notes = "",
    [string]$Owner = "Glingling-jkl",
    [string]$Repo = "EnglishMorningReader"
)

$ErrorActionPreference = "Stop"
$token = $env:GITHUB_TOKEN
if ([string]::IsNullOrWhiteSpace($token)) { throw "请先设置环境变量 GITHUB_TOKEN（需要 repo 权限）" }

$root = "D:\EarlyReaderPublish\Releases"
$tag = "v$Version"
if ([string]::IsNullOrWhiteSpace($Notes)) {
    $notePath = Join-Path "D:\项目\英语早读机" $NotesFile
    if (Test-Path $notePath) { $Notes = (Get-Content $notePath -Raw -Encoding UTF8) } else { $Notes = "v$Version 更新" }
}

$headers = @{ Authorization = "Bearer $token"; "User-Agent" = "EnglishMorningReader-release"; Accept = "application/vnd.github+json" }
$body = @{ tag_name = $tag; name = "英语早读机 $Version"; body = $Notes; draft = $false; prerelease = $false } | ConvertTo-Json -Depth 4 -Compress

Write-Host "创建 Release $tag ..."
$release = Invoke-RestMethod -Method Post -Uri "https://api.github.com/repos/$Owner/$Repo/releases" -Headers $headers -Body $body -ContentType "application/json"

$assets = @(
    "$root\EnglishMorningReader-$Version-full.nupkg",
    "$root\EnglishMorningReader-$Version-delta.nupkg",
    "$root\EnglishMorningReader-win-Setup.exe",
    "$root\EnglishMorningReader-win-Portable.zip"
) | Where-Object { Test-Path $_ }

foreach ($file in $assets) {
    $name = [System.IO.Path]::GetFileName($file)
    Write-Host "上传 $name ..."
    $uploadUrl = ($release.upload_url -replace "\{.*\}", "") + "?name=" + [uri]::EscapeDataString($name)
    & curl.exe -s -X POST -H "Authorization: Bearer $token" -H "Content-Type: application/octet-stream" --data-binary "@$file" $uploadUrl | Out-Null
}

Write-Host "完成：https://github.com/$Owner/$Repo/releases/tag/$tag"
