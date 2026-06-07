<#
  Comprehension Gate - copy-installer (Windows / PowerShell).

  Copies the skill into a target project's .claude\ directory. Use this if you
  are NOT installing via the Claude Code plugin marketplace.

  Usage:
    .\install.ps1                      # install into the current directory's project
    .\install.ps1 -Target C:\proj      # install into a specific project
#>
param(
  [string]$Target = (Get-Location).Path
)
$ErrorActionPreference = "Stop"

$src  = Split-Path -Parent $MyInvocation.MyCommand.Path
$dest = Join-Path $Target ".claude"

if (-not (Test-Path $Target)) {
  Write-Error "Target project directory does not exist: $Target"
  exit 1
}

Write-Host "-> Installing Comprehension Gate into: $dest"
foreach ($d in @("commands", "agents", "rules", "templates")) {
  New-Item -ItemType Directory -Force -Path (Join-Path $dest $d) | Out-Null
}

Copy-Item (Join-Path $src "commands\teach.md")            (Join-Path $dest "commands\teach.md") -Force
$sageDest = Join-Path $dest "agents\sage"
if (Test-Path $sageDest) { Remove-Item $sageDest -Recurse -Force }
Copy-Item (Join-Path $src "agents\sage")                  (Join-Path $dest "agents\sage") -Recurse -Force
Copy-Item (Join-Path $src "rules\teaching-protocol.md")   (Join-Path $dest "rules\teaching-protocol.md") -Force
Copy-Item (Join-Path $src "templates\lesson-template.md") (Join-Path $dest "templates\lesson-template.md") -Force
Copy-Item (Join-Path $src "templates\lesson.html")        (Join-Path $dest "templates\lesson.html") -Force

New-Item -ItemType Directory -Force -Path (Join-Path $Target "learning") | Out-Null

Write-Host "Installed." -ForegroundColor Green
Write-Host ""
Write-Host "Next:"
Write-Host "  - Run  /teach            in this project to start a lesson on your latest change."
Write-Host "  - Or   /teach <scope>    (a task id, a commit range, a topic, or a file)."
Write-Host "  - Lessons are written to .\learning\<slug>.md and .\learning\<slug>.html"
