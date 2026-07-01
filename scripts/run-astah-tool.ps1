param(
    [Parameter(Mandatory = $true)]
    [string]$Tool,

    [Parameter(Mandatory = $true)]
    [string]$Project,

    [string]$ToolsDir = ".\asta_tools",

    [string]$AstahApiJar = "E:\Program\astah-api.jar",

    [string]$AstahProJar = "E:\Program\astah-pro.jar",

    [switch]$SkipCompile
)

$ErrorActionPreference = "Stop"

$resolvedToolsDir = (Resolve-Path -LiteralPath $ToolsDir).Path
$resolvedProject = (Resolve-Path -LiteralPath $Project).Path

if (-not (Test-Path -LiteralPath $AstahApiJar -PathType Leaf)) {
    throw "Astah API jar not found: $AstahApiJar"
}
if (-not (Test-Path -LiteralPath $AstahProJar -PathType Leaf)) {
    throw "Astah Pro jar not found: $AstahProJar"
}

$javaFile = Join-Path $resolvedToolsDir "$Tool.java"
if (-not $SkipCompile) {
    if (-not (Test-Path -LiteralPath $javaFile -PathType Leaf)) {
        throw "Java source not found: $javaFile"
    }

    Push-Location $resolvedToolsDir
    try {
        & javac -encoding UTF-8 -cp "$AstahApiJar;$AstahProJar" "$Tool.java"
        if ($LASTEXITCODE -ne 0) {
            throw "javac failed with exit code $LASTEXITCODE"
        }
    } finally {
        Pop-Location
    }
}

& java -cp "$AstahApiJar;$AstahProJar;$resolvedToolsDir" $Tool $resolvedProject
if ($LASTEXITCODE -ne 0) {
    throw "java failed with exit code $LASTEXITCODE"
}
