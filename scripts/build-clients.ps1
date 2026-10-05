[CmdletBinding()]
param(
    [ValidateSet('All', 'Android', 'Windows')]
    [string]$Target = 'All',
    [string]$AndroidJdkHome = '',
    [string]$WindowsJdkHome = '',
    [string]$AndroidSdkHome = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path

function Find-Jdk {
    param([string[]]$Candidates, [int]$Major)

    foreach ($candidate in $Candidates) {
        if (-not $candidate) { continue }
        $homes = @($candidate)
        $expanded = Join-Path $candidate 'expanded'
        if (Test-Path -LiteralPath $expanded -PathType Container) {
            $homes += @(Get-ChildItem -LiteralPath $expanded -Directory | Select-Object -ExpandProperty FullName)
        }
        foreach ($jdk in $homes) {
            $releaseFile = Join-Path $jdk 'release'
            if (-not (Test-Path -LiteralPath $releaseFile)) { continue }
            $version = Get-Content -LiteralPath $releaseFile | Select-String '^JAVA_VERSION="([0-9]+)\.'
            if ($version -and [int]$version.Matches[0].Groups[1].Value -eq $Major -and
                (Test-Path -LiteralPath (Join-Path $jdk 'bin\java.exe'))) {
                return (Resolve-Path -LiteralPath $jdk).Path
            }
        }
    }
    throw "JDK $Major was not found. Pass the corresponding JDK home parameter."
}

function Invoke-ClientBuild {
    param([string]$JdkHome, [string[]]$GradleArguments)

    $env:JAVA_HOME = $JdkHome
    Write-Host "Building with JDK: $JdkHome"
    # Windows PowerShell can turn native stderr warnings into terminating errors when redirected.
    # Keep the output visible and use Gradle's exit code to determine build success.
    $previousErrorAction = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        & (Join-Path $repo 'gradlew.bat') @GradleArguments --console=plain
        $gradleExitCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $previousErrorAction
    }
    if ($gradleExitCode -ne 0) { throw "Gradle failed with exit code $gradleExitCode" }
}

$previousJava = $env:JAVA_HOME
$previousSdk = $env:ANDROID_HOME
Push-Location $repo
try {
    if ($Target -in @('All', 'Android')) {
        $androidJdk = Find-Jdk -Candidates @(
            $AndroidJdkHome, $env:KEMI_ANDROID_JAVA_HOME, 'E:\toolchains\jdk-21',
            'C:\Program Files\Java\jdk-21', $previousJava
        ) -Major 21
        $sdk = $AndroidSdkHome
        if (-not $sdk) { $sdk = $env:ANDROID_HOME }
        if (-not $sdk) { $sdk = $env:ANDROID_SDK_ROOT }
        if (-not $sdk) { $sdk = Join-Path $env:LOCALAPPDATA 'Android\Sdk' }
        if (-not (Test-Path -LiteralPath (Join-Path $sdk 'platforms\android-36'))) {
            throw 'Android SDK platform android-36 was not found. Pass -AndroidSdkHome.'
        }
        $env:ANDROID_HOME = (Resolve-Path -LiteralPath $sdk).Path
        Invoke-ClientBuild -JdkHome $androidJdk -GradleArguments @(
            ':app-k9mail:testKemiDebugUnitTest', ':app-k9mail:lintKemiDebug', ':app-k9mail:kemiDebugApk'
        )
    }
    if ($Target -in @('All', 'Windows')) {
        $windowsJdk = Find-Jdk -Candidates @(
            $WindowsJdkHome, $env:KEMI_WINDOWS_JAVA_HOME, 'C:\Program Files\Java\jdk-24', $previousJava
        ) -Major 24
        if (-not (Test-Path -LiteralPath (Join-Path $windowsJdk 'bin\jpackage.exe'))) {
            throw 'Windows packaging requires a JDK with jpackage.'
        }
        Invoke-ClientBuild -JdkHome $windowsJdk -GradleArguments @(
            '-p', 'desktop-windows', ':app:test', ':app:createDistributable', ':app:kemiWindowsExe'
        )
    }
} finally {
    $env:JAVA_HOME = $previousJava
    $env:ANDROID_HOME = $previousSdk
    Pop-Location
}
