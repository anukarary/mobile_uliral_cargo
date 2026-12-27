# Run from the Flutter project root.
$ErrorActionPreference = "Stop"
$manifest = "android/app/src/main/AndroidManifest.xml"
$gradle = "android/gradle.properties"

if (!(Test-Path "pubspec.yaml") -or !(Test-Path $manifest) -or !(Test-Path $gradle)) {
    throw "Run this script inside the existing mobile_uliral_cargo Flutter project."
}

$text = Get-Content $manifest -Raw
if ($text -notmatch 'android\.permission\.INTERNET') {
    if ($text -notmatch '<application\b') {
        throw "AndroidManifest.xml has an unexpected structure. Add INTERNET permission manually."
    }
    $replacement = '<uses-permission android:name="android.permission.INTERNET" />' + [Environment]::NewLine + '    <application'
    $text = $text -replace '<application\b', $replacement
    [System.IO.File]::WriteAllText((Resolve-Path $manifest).Path, $text, [System.Text.UTF8Encoding]::new($false))
}

$props = Get-Content $gradle -Raw
if ($props -match '(?m)^\s*kotlin\.incremental\s*=') {
    $props = $props -replace '(?m)^\s*kotlin\.incremental\s*=.*$', 'kotlin.incremental=false'
    [System.IO.File]::WriteAllText((Resolve-Path $gradle).Path, $props, [System.Text.UTF8Encoding]::new($false))
} else {
    Add-Content -Path $gradle -Value "`nkotlin.incremental=false"
}
Write-Host "Android INTERNET permission and Kotlin cache settings checked." -ForegroundColor Green
