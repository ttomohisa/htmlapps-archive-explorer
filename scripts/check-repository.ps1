$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$Source = Join-Path $Root "src\index.template.html"
$Readable = Join-Path $Root "dist\index.html"
$SelfExtract = Join-Path $Root "dist\index.self-extract.html"
$BuildScript = Join-Path $Root "build-standalone.ps1"

& $BuildScript

$TestScripts = @(Get-ChildItem -LiteralPath $PSScriptRoot -Filter "*.test.cjs" | ForEach-Object { $_.FullName })
& node --test @TestScripts
if ($LASTEXITCODE -ne 0) { throw "Source regression tests failed." }

$PreviousDialogSource = $env:ARCHIVE_DIALOG_SOURCE
try {
  foreach ($Artifact in @("archive-explorer.html", "dist/index.html", "dist/index.self-extract.html")) {
    $env:ARCHIVE_DIALOG_SOURCE = $Artifact
    & node --test (Join-Path $PSScriptRoot "dialog-layout.test.cjs")
    if ($LASTEXITCODE -ne 0) { throw "Dialog layout checks failed for $Artifact." }
  }
} finally {
  $env:ARCHIVE_DIALOG_SOURCE = $PreviousDialogSource
}

$Errors = New-Object System.Collections.Generic.List[string]

foreach ($Path in @($Source, $Readable, $SelfExtract)) {
  if (-not (Test-Path $Path)) {
    $Errors.Add("Missing required file: $Path")
  }
}

if ($Errors.Count -eq 0) {
  $Text = [System.IO.File]::ReadAllText($Source, [System.Text.Encoding]::UTF8)
  if ($Text -notmatch "connect-src 'none'") { $Errors.Add("CSP must contain connect-src 'none'.") }
  if ($Text -notmatch "APP:BEGIN") { $Errors.Add("APP:BEGIN marker is missing.") }
  if ($Text -notmatch "APP:END") { $Errors.Add("APP:END marker is missing.") }
  if ($Text -notmatch "APP:HELP:BEGIN") { $Errors.Add("APP:HELP:BEGIN marker is missing.") }
  if ($Text -notmatch "Archive Explorer") { $Errors.Add("Archive Explorer title is missing.") }
  if ($Text -match "__[A-Z0-9_]+__") { $Errors.Add("Unresolved build placeholder found.") }

  $DistText = [System.IO.File]::ReadAllText($Readable, [System.Text.Encoding]::UTF8)
  if ($DistText -notmatch 'data-built="(\d{4}-\d\d-\d\d \d\d:\d\d UTC)"') { throw 'Build timestamp is missing' }
  $BuildTime = [DateTime]::ParseExact($Matches[1], "yyyy-MM-dd HH:mm 'UTC'", [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::AssumeUniversal)
  $Expanded = & (Join-Path $Root 'scripts/expand-app-info.ps1') -Template $Text -Timestamp $BuildTime.ToUniversalTime().ToString('o')
  if ($DistText -cne $Expanded) { $Errors.Add("dist/index.html is not synchronized with src/index.template.html. Run build-standalone.bat.") }
}

if ($Errors.Count -gt 0) {
  Write-Host "Repository check failed:" -ForegroundColor Red
  foreach ($Message in $Errors) { Write-Host " - $Message" -ForegroundColor Red }
  exit 1
}

Write-Host "Repository check passed." -ForegroundColor Green


# Keep user help focused on usage rather than implementation audit notes.
foreach ($HelpArtifact in @("src/index.template.html", "dist/index.html", "dist/index.self-extract.html")) {
  & node (Join-Path $Root "scripts/test-help-copy.cjs") --html (Join-Path $Root $HelpArtifact)
  if ($LASTEXITCODE -ne 0) { throw "Help copy regression failed: $HelpArtifact" }
}
