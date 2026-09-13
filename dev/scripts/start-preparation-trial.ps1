param([Parameter(Mandatory=$true)][string]$TrialDirectory, [switch]$CheckOnly)
$ErrorActionPreference='Stop'
$trialRoot=(Resolve-Path -LiteralPath $TrialDirectory).Path
$trial=Get-Content -LiteralPath (Join-Path $trialRoot 'trial.json') -Raw | ConvertFrom-Json
if ($trial.schema -ne 'FGQGIS_PREPARATION_TRIAL_1' -or [IO.Path]::GetFullPath($trial.root) -ne $trialRoot -or
    $trial.status -ne 'prepared-not-analyst-qualified') { throw 'Invalid or relocated analyst trial.' }
foreach ($entry in $trial.frozen_files.PSObject.Properties) {
    if ((Get-FileHash -LiteralPath $entry.Name).Hash.ToLowerInvariant() -ne $entry.Value) {
        throw "Trial dependency changed: $($entry.Name). Requalify before launching."
    }
}
$parameters=Get-Content -LiteralPath (Join-Path $trialRoot 'parameters.json') -Raw | ConvertFrom-Json
foreach ($output in @($parameters.CONTEXT,$parameters.OUTPUT)) {
    if (Test-Path -LiteralPath $output) { throw 'Analyst output already exists; review it instead of rerunning.' }
}
if (!(Test-Path -LiteralPath $trial.editable_steps -PathType Leaf)) { throw 'The editable steps table is missing.' }
$pandoc=Join-Path $env:LOCALAPPDATA 'Programs/Positron/resources/app/quarto/bin/tools'
$launcher=Join-Path $trial.osgeo 'bin/qgis-ltr.bat'
foreach ($path in @($launcher,(Join-Path $pandoc 'pandoc.exe'),(Join-Path $trial.r_home 'bin/Rscript.exe'))) {
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing runtime: $path" }
}
if ($CheckOnly) { 'Preflight passed; no QGIS process started.'; return }
if (Get-Process -Name 'qgis*' -ErrorAction SilentlyContinue) { throw 'Close existing QGIS windows before launching this trial.' }
$values=@{ QGIS_CUSTOM_CONFIG_PATH=(Join-Path $trialRoot 'profile'); FGQGIS_PREPARATION_TRIAL=$trialRoot;
    R_ENVIRON_USER=(Join-Path $trialRoot 'absent-Renviron'); R_PROFILE_USER=(Join-Path $trialRoot 'absent-Rprofile');
    RSTUDIO_PANDOC=$pandoc; LC_ALL='English_United States.utf8'; LANG='English_United States.utf8'; QT_QPA_PLATFORM=$null }
$previous=@{}
try {
    foreach ($key in $values.Keys) {
        $previous[$key]=[Environment]::GetEnvironmentVariable($key,'Process')
        [Environment]::SetEnvironmentVariable($key,$values[$key],'Process')
    }
    & $launcher --profiles-path (Join-Path $trialRoot 'profile') --profile default --nologo --noversioncheck --code (Join-Path $trialRoot 'show-trial.py')
    if ($LASTEXITCODE -ne 0) { throw 'QGIS launch failed.' }
    'Launch requested. Confirm the visible Analyst trial form; no algorithm was run.'
} finally {
    foreach ($key in $previous.Keys) { [Environment]::SetEnvironmentVariable($key,$previous[$key],'Process') }
}
