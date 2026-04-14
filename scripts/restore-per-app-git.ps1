# git writes progress to stderr; do not use Stop here
$ErrorActionPreference = "Continue"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$map = @(
  @{ dir = "char-counter"; repo = "char-counter" }
  @{ dir = "json-formatter"; repo = "json-formatter" }
  @{ dir = "base64-tool"; repo = "base64-tool" }
  @{ dir = "date-calculator"; repo = "date-calculator" }
  @{ dir = "image-compressor"; repo = "image-compressor" }
  @{ dir = "unit-converter"; repo = "unit-converter" }
  @{ dir = "qr-generator"; repo = "qr-generator" }
  @{ dir = "password-generator"; repo = "password-generator" }
  @{ dir = "seo-checker"; repo = "seo-checker" }
  @{ dir = "business-card-manager"; repo = "business-card-manager" }
  @{ dir = "color-converter"; repo = "color-converter" }
)

foreach ($item in $map) {
  $d = Join-Path $root $item.dir
  if (-not (Test-Path $d)) {
    Write-Host "SKIP missing: $($item.dir)"
    continue
  }
  Write-Host "=== $($item.dir) -> $($item.repo) ==="
  Set-Location $d
  if (Test-Path ".git") {
    Remove-Item -Recurse -Force ".git"
  }
  git init
  git add -A
  $status = git status --porcelain
  if (-not $status) {
    Write-Host "No files to commit, skip"
    continue
  }
  git commit -m "Sync workspace; restore per-folder git"
  git branch -M main
  $url = "https://github.com/OFFICENN/$($item.repo).git"
  git remote add origin $url
  git fetch origin 2>&1 | Out-Null
  $hasMain = $false
  git show-ref --verify --quiet refs/remotes/origin/main 2>$null
  if ($LASTEXITCODE -eq 0) { $hasMain = $true }
  if ($hasMain) {
    Write-Host "Merging origin/main..."
    git merge origin/main --allow-unrelated-histories --no-edit
    if ($LASTEXITCODE -ne 0) {
      Write-Warning "Merge issues in $($item.dir) - fix manually then push"
      continue
    }
  }
  Write-Host "Pushing..."
  git push -u origin main
  if ($LASTEXITCODE -ne 0) {
    Write-Warning "Push failed for $($item.dir)"
  }
}

Set-Location $root
Write-Host "Done. Root folder has no .git."
