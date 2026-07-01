param(
    [Parameter(Mandatory = $true)]
    [string]$Tool,

    [Parameter(Mandatory = $true)]
    [string]$Project,

    [string]$ToolsDir = "",

    [string]$AstahApiJar = "",

    [string]$AstahProJar = "",

    [switch]$SkipCompile
)

$ErrorActionPreference = "Stop"

function Resolve-AstahJar {
    param(
        [string]$ExplicitPath,
        [string]$EnvName,
        [string[]]$CandidatePaths,
        [string]$DisplayName
    )

    if ($ExplicitPath) {
        if (Test-Path -LiteralPath $ExplicitPath -PathType Leaf) {
            return (Resolve-Path -LiteralPath $ExplicitPath).Path
        }
        throw "$DisplayName not found: $ExplicitPath"
    }

    $envValue = [Environment]::GetEnvironmentVariable($EnvName)
    if ($envValue) {
        if (Test-Path -LiteralPath $envValue -PathType Leaf) {
            return (Resolve-Path -LiteralPath $envValue).Path
        }
        throw "$DisplayName env path not found: $EnvName=$envValue"
    }

    foreach ($candidate in $CandidatePaths) {
        if (Test-Path -LiteralPath $candidate -PathType Leaf) {
            return (Resolve-Path -LiteralPath $candidate).Path
        }
    }

    $joined = $CandidatePaths -join ", "
    throw "$DisplayName not found. Pass the parameter, set $EnvName, or copy it to one of: $joined"
}

function Resolve-ToolsDir {
    param(
        [string]$ExplicitPath,
        [string]$SkillRoot
    )

    if ($ExplicitPath) {
        if (Test-Path -LiteralPath $ExplicitPath -PathType Container) {
            return (Resolve-Path -LiteralPath $ExplicitPath).Path
        }
        throw "Tools dir not found: $ExplicitPath"
    }

    $candidates = @(
        ".\asta_tools",
        (Join-Path $SkillRoot "assets\asta_tools")
    )

    foreach ($candidate in $candidates) {
        if (Test-Path -LiteralPath $candidate -PathType Container) {
            return (Resolve-Path -LiteralPath $candidate).Path
        }
    }

    throw "Tools dir not found. Create .\asta_tools, pass -ToolsDir, or use bundled assets\asta_tools."
}

$skillRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)

$resolvedToolsDir = Resolve-ToolsDir -ExplicitPath $ToolsDir -SkillRoot $skillRoot
$resolvedProject = (Resolve-Path -LiteralPath $Project).Path

$resolvedAstahApiJar = Resolve-AstahJar `
    -ExplicitPath $AstahApiJar `
    -EnvName "ASTAH_API_JAR" `
    -CandidatePaths @(
        (Join-Path $skillRoot "lib\astah-api.jar"),
        ".\lib\astah-api.jar",
        ".\astah-api.jar",
        "E:\Program\astah-api.jar"
    ) `
    -DisplayName "Astah API jar"

$resolvedAstahProJar = Resolve-AstahJar `
    -ExplicitPath $AstahProJar `
    -EnvName "ASTAH_PRO_JAR" `
    -CandidatePaths @(
        (Join-Path $skillRoot "lib\astah-pro.jar"),
        ".\lib\astah-pro.jar",
        ".\astah-pro.jar",
        "E:\Program\astah-pro.jar"
    ) `
    -DisplayName "Astah Pro jar"

$javaFile = Join-Path $resolvedToolsDir "$Tool.java"
if (-not $SkipCompile) {
    if (-not (Test-Path -LiteralPath $javaFile -PathType Leaf)) {
        throw "Java source not found: $javaFile"
    }

    Push-Location $resolvedToolsDir
    try {
        & javac -encoding UTF-8 -cp "$resolvedAstahApiJar;$resolvedAstahProJar" "$Tool.java"
        if ($LASTEXITCODE -ne 0) {
            throw "javac failed with exit code $LASTEXITCODE"
        }
    } finally {
        Pop-Location
    }
}

& java -cp "$resolvedAstahApiJar;$resolvedAstahProJar;$resolvedToolsDir" $Tool $resolvedProject
if ($LASTEXITCODE -ne 0) {
    throw "java failed with exit code $LASTEXITCODE"
}
