param(
    [string]$ToolsDir = "",
    [string]$AstahApiJar = "",
    [string]$AstahProJar = ""
)

$ErrorActionPreference = "Stop"

function Test-CommandAvailable {
    param([string]$Name)
    return $null -ne (Get-Command $Name -ErrorAction SilentlyContinue)
}

function Find-Jar {
    param(
        [string]$ExplicitPath,
        [string]$EnvName,
        [string[]]$CandidatePaths
    )

    if ($ExplicitPath -and (Test-Path -LiteralPath $ExplicitPath -PathType Leaf)) {
        return (Resolve-Path -LiteralPath $ExplicitPath).Path
    }

    $envValue = [Environment]::GetEnvironmentVariable($EnvName)
    if ($envValue -and (Test-Path -LiteralPath $envValue -PathType Leaf)) {
        return (Resolve-Path -LiteralPath $envValue).Path
    }

    foreach ($candidate in $CandidatePaths) {
        if (Test-Path -LiteralPath $candidate -PathType Leaf) {
            return (Resolve-Path -LiteralPath $candidate).Path
        }
    }

    return $null
}

function Find-ToolsDir {
    param(
        [string]$ExplicitPath,
        [string]$SkillRoot
    )

    if ($ExplicitPath -and (Test-Path -LiteralPath $ExplicitPath -PathType Container)) {
        return (Resolve-Path -LiteralPath $ExplicitPath).Path
    }

    foreach ($candidate in @(".\asta_tools", (Join-Path $SkillRoot "assets\asta_tools"))) {
        if (Test-Path -LiteralPath $candidate -PathType Container) {
            return (Resolve-Path -LiteralPath $candidate).Path
        }
    }

    return $null
}

$skillRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$apiJar = Find-Jar $AstahApiJar "ASTAH_API_JAR" @(
    (Join-Path $skillRoot "lib\astah-api.jar"),
    ".\lib\astah-api.jar",
    ".\astah-api.jar",
    "E:\Program\astah-api.jar"
)
$proJar = Find-Jar $AstahProJar "ASTAH_PRO_JAR" @(
    (Join-Path $skillRoot "lib\astah-pro.jar"),
    ".\lib\astah-pro.jar",
    ".\astah-pro.jar",
    "E:\Program\astah-pro.jar"
)
$foundToolsDir = Find-ToolsDir $ToolsDir $skillRoot

$checks = @(
    [pscustomobject]@{ Name = "java"; Ok = Test-CommandAvailable "java"; Detail = "runtime command" },
    [pscustomobject]@{ Name = "javac"; Ok = Test-CommandAvailable "javac"; Detail = "JDK compiler command" },
    [pscustomobject]@{ Name = "astah-api.jar"; Ok = [bool]$apiJar; Detail = $(if ($apiJar) { $apiJar } else { "set ASTAH_API_JAR or copy to lib\" }) },
    [pscustomobject]@{ Name = "astah-pro.jar"; Ok = [bool]$proJar; Detail = $(if ($proJar) { $proJar } else { "set ASTAH_PRO_JAR or copy to lib\" }) },
    [pscustomobject]@{ Name = "tools dir"; Ok = [bool]$foundToolsDir; Detail = $(if ($foundToolsDir) { $foundToolsDir } else { "create .\asta_tools or use bundled assets\asta_tools" }) }
)

$checks | Format-Table -AutoSize

$missing = $checks | Where-Object { -not $_.Ok }
if ($missing) {
    Write-Host ""
    Write-Host "Missing requirements:" -ForegroundColor Yellow
    $missing | ForEach-Object { Write-Host "- $($_.Name): $($_.Detail)" }
    exit 1
}

Write-Host ""
Write-Host "Astah automation environment is ready." -ForegroundColor Green
