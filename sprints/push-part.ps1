# push-part.ps1 (Windows)
# Pushes one person's part of one sprint to the new NAAP repo, one commit per file, on that person's branch.
# The list of files is in plan.txt next to this script.
# Run from anywhere:
#   powershell -ExecutionPolicy Bypass -File "$HOME\Downloads\NAAP_Blueprint\sprints\push-part.ps1" Sabin 1 -From "$HOME\StudioProjects\naap"
# -From is the project folder to take the files from. Without it, Sprint 1 uses sprints\sprint-1.
param([string]$Person, [string]$Sprint, [string]$From)

$order = @('1|Sabin', '1|Rujab', '1|Unish', '2|Sabin', '2|Rujab', '2|Unish')
$names = @{ sabin = 'Sabin'; rujab = 'Rujab'; unish = 'Unish' }
if (-not $Person -or -not $names.ContainsKey($Person.ToLower()) -or $Sprint -notin @('1', '2')) {
  Write-Host 'Say who and which sprint, for example:  push-part.ps1 Sabin 1'; exit 1
}
$Person = $names[$Person.ToLower()]
$root = Split-Path $PSScriptRoot -Parent
$rows = Get-Content (Join-Path $PSScriptRoot 'plan.txt') -Encoding UTF8 | Where-Object { $_ -and -not $_.StartsWith('#') } | ForEach-Object { , ($_.Split('|', 4)) }
$mine = @($rows | Where-Object { $_[0] -eq $Sprint -and $_[1] -eq $Person })
$fromDir = if ($From) { $From } elseif ($Sprint -eq '1') { Join-Path $PSScriptRoot 'sprint-1' } else { $root }
if (-not (Test-Path $fromDir)) { Write-Host "Can't find $fromDir. Nothing changed."; exit 1 }
Write-Host "Taking the files from $fromDir"


$dst = Join-Path $HOME ('StudioProjects\naap-' + $Person.ToLower())
if (-not (Test-Path (Join-Path $dst '.git'))) {
  git clone -q https://github.com/sabinramtel/NAAP.git $dst
  if ($LASTEXITCODE -ne 0) { Write-Host 'Clone failed. Nothing changed.'; exit 1 }
}
Set-Location $dst
git config core.pager ""
$email = git config user.email
if (-not $email) {
  Write-Host 'Git does not know your email yet. Run these two lines, then run this again:'
  Write-Host "  git config --global user.name `"$Person`""
  Write-Host '  git config --global user.email "the email on your GitHub account"'
  exit 1
}
Write-Host "Committing as $(git config user.name) <$email>"

git fetch -q --prune origin
if ($LASTEXITCODE -ne 0) { Write-Host "Couldn't reach GitHub. Nothing changed."; exit 1 }

# Use your branch on GitHub as it is spelled there (sabin or Sabin).
$branch = $Person
foreach ($line in (git ls-remote --heads origin)) {
  $n = ($line -split 'refs/heads/')[1]
  if ($n -and $n.ToLower() -eq $Person.ToLower()) { $branch = $n }
}

# The person before you in the order must already be merged into main.
$step = [array]::IndexOf($order, "$Sprint|$Person")
if ($step -gt 0) {
  $prev = $order[$step - 1].Split('|')
  foreach ($r in $rows | Where-Object { $_[0] -eq $prev[0] -and $_[1] -eq $prev[1] }) {
    git cat-file -e "origin/main:$($r[2])" 2>$null
    if ($LASTEXITCODE -ne 0) { Write-Host "Wait until $($prev[1])'s Sprint $($prev[0]) pull request is merged into main. Nothing changed."; exit 1 }
  }
}

# This folder is only for pushing, so start clean from the latest main.
git checkout -q -f -B $Person origin/main

$made = 0
foreach ($r in $mine) {
  $file = $r[2]; $message = $r[3]
  $from = Join-Path $fromDir $file
  if (-not (Test-Path $from)) { Write-Host "Missing: $file"; continue }
  $to = Join-Path $dst $file
  New-Item -ItemType Directory -Force -Path (Split-Path $to) | Out-Null
  Copy-Item $from $to -Force
  git add -- $file
  git diff --cached --quiet
  if ($LASTEXITCODE -ne 0) { git commit -q -m $message; $made++ } else { Write-Host "No change: $file" }
}

if ($made -eq 0) { Write-Host 'Nothing new to push.'; exit 0 }
Write-Host "$made commits made for Sprint $Sprint. Pushing to the $branch branch."
git --no-pager log --oneline -n $made
git push --force origin "HEAD:refs/heads/$branch"
Write-Host ''
Write-Host "Next: on GitHub open a pull request from $branch into main and merge it with Create a merge commit."
