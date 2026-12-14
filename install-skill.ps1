$ErrorActionPreference = "Stop"
$src = Split-Path -Parent $MyInvocation.MyCommand.Path

$targets = @(
    Join-Path $env:USERPROFILE ".config\opencode\skills\resolume-plugin-creator"
    Join-Path $env:USERPROFILE ".agents\skills\resolume-plugin-creator"
)

foreach ($dst in $targets) {
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dst) | Out-Null
    if ($src -ne $dst) {
        New-Item -ItemType Directory -Force -Path $dst | Out-Null
        Copy-Item -Path "$src\*" -Destination $dst -Recurse -Force -Exclude ".git"
    }
    Write-Host "Installed resolume-plugin-creator skill to: $dst"
}
