param(
    [string]$FmodDesigner = "E:\steamku\steamapps\common\Don't Starve Mod Tools\mod_tools\FMOD_Designer"
)

$ErrorActionPreference = "Stop"
$modRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "..\..\.."))
$projectDir = Join-Path $modRoot "sound\_fmod_project"
$project = Join-Path $projectDir "sarkazdancer_moon.fdp"
$output = Join-Path $modRoot "sound"
$builder = Join-Path $FmodDesigner "fmod_designercl.exe"

& $builder -pc -r -b $output -a $projectDir $project
if ($LASTEXITCODE -ne 0) {
    throw "FMOD Designer build failed with exit code $LASTEXITCODE"
}