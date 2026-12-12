# push-part.ps1 (Windows)
# Pushes one person's part of one sprint to the new NAAP repo, one commit per file, on that person's branch.
# The list of files is in plan.txt next to this script.
# Run from anywhere:
#   powershell -ExecutionPolicy Bypass -File "$HOME\Downloads\NAAP_Blueprint\sprints\push-part.ps1" Sabin 1 -From "$HOME\StudioProjects\naap"
# -From is the project folder to take the files from. Without it, Sprints 1, 3 and 4 use sprints\sprint-N.
# -Stories pushes only some stories, for example -Stories US-013,US-014,setup
#   ("setup" means the shared files whose message has no story number). Leave it out to push everything left.
param([string]$Person, [string]$Sprint, [string]$From, [string[]]$Stories)

$order = @('1|Sabin', '1|Rujab', '1|Unish', '2|Sabin', '2|Rujab', '2|Unish', '3|Sabin', '3|Unish', '3|Rujab', 'B|Sabin', 'B|Rujab', 'B|Unish', '4|Sabin', '4|Unish', '4|Rujab')
$names = @{ sabin = 'Sabin'; rujab = 'Rujab'; unish = 'Unish' }
if (-not $Person -or -not $names.ContainsKey($Person.ToLower()) -or $Sprint -notin @('1', '2', '3', '4', 'B')) {
  Write-Host 'Say who and which sprint, for example:  push-part.ps1 Sabin 1'; exit 1
}
$Person = $names[$Person.ToLower()]
$root = Split-Path $PSScriptRoot -Parent
$rows = Get-Content (Join-Path $PSScriptRoot 'plan.txt') -Encoding UTF8 | Where-Object { $_ -and -not $_.StartsWith('#') } | ForEach-Object { , ($_.Split('|', 4)) }
$mine = @($rows | Where-Object { $_[0] -eq $Sprint -and $_[1] -eq $Person })
if ($Stories) {
  $Stories = @($Stories | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
  $mine = @($mine | Where-Object {
    $msg = $_[3]
    $hit = $false
    foreach ($st in $Stories) {
      if ($st -eq 'setup') { if ($msg -notmatch '^US-') { $hit = $true } }
      elseif ($msg -match [regex]::Escape($st)) { $hit = $true }
    }
    $hit
  })
  Write-Host "Only these stories: $($Stories -join ', ') ($($mine.Count) files)"
}
$fromDir = if ($From) { $From } elseif ($Sprint -eq '1') { Join-Path $PSScriptRoot 'sprint-1' } elseif ($Sprint -in @('3', '4')) { Join-Path $PSScriptRoot "sprint-$Sprint" } elseif ($Sprint -eq 'B') { Join-Path $PSScriptRoot 'backend' } else { $root }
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

# Files that someone earlier in the order still has to push are skipped for now,
# so your newer version doesn't get overwritten by their older one later.
$step = [array]::IndexOf($order, "$Sprint|$Person")
$waiting = @{}
for ($i = 0; $i -lt $step; $i++) {
  $p = $order[$i].Split('|')
  if ($p[1] -eq $Person) { continue }
  foreach ($r in $rows | Where-Object { $_[0] -eq $p[0] -and $_[1] -eq $p[1] }) {
    git cat-file -e "origin/main:$($r[2])" 2>$null
    if ($LASTEXITCODE -ne 0) { $waiting[$r[2]] = "$($p[1])'s Sprint $($p[0])" }
  }
}

# This folder is only for pushing, so start clean. If your branch on GitHub already has
# commits that aren't merged yet (an earlier half), build on top of them so they aren't lost.
$base = 'origin/main'
git rev-parse -q --verify "refs/remotes/origin/$branch" | Out-Null
if ($LASTEXITCODE -eq 0) {
  git merge-base --is-ancestor origin/main "origin/$branch"
  if ($LASTEXITCODE -eq 0) {
    $ahead = git rev-list --count "origin/main..origin/$branch"
    if ([int]$ahead -gt 0) { $base = "origin/$branch"; Write-Host "Your $branch branch has $ahead commits not merged yet. Adding to them." }
  }
}
git checkout -q -f -B $Person $base

$made = 0
$skipped = @()
foreach ($r in $mine) {
  $file = $r[2]; $message = $r[3]
  if ($waiting.ContainsKey($file)) { Write-Host "Skipped for now: $file (waits for $($waiting[$file]))"; $skipped += $waiting[$file]; continue }
  $from = Join-Path $fromDir $file
  if (-not (Test-Path $from)) { Write-Host "Missing: $file"; continue }
  $to = Join-Path $dst $file
  New-Item -ItemType Directory -Force -Path (Split-Path $to) | Out-Null
  Copy-Item $from $to -Force
  git add -- $file
  git diff --cached --quiet
  if ($LASTEXITCODE -ne 0) { git commit -q -m $message; $made++ } else { Write-Host "No change: $file" }
}

if ($skipped.Count -gt 0) { $later = "Run this same command again after $(($skipped | Select-Object -Unique) -join ' and ') is merged, to add the skipped files." }
if ($made -eq 0) { Write-Host 'Nothing new to push.'; if ($later) { Write-Host $later }; exit 0 }
Write-Host "$made commits made for Sprint $Sprint. Pushing to the $branch branch."
git --no-pager log --oneline -n $made
git push --force origin "HEAD:refs/heads/$branch"
Write-Host ''
Write-Host "Next: on GitHub open a pull request from $branch into main and merge it with Create a merge commit."
if ($later) { Write-Host $later }
