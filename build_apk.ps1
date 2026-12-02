$env:GRADLE_USER_HOME = "D:\.gradle"
$env:PUB_CACHE = "D:\.pub-cache"
Set-Location "D:\uniyo_mobile"

Write-Host "Cleaning stale caches on D: drive..."
flutter clean
flutter pub get

Write-Host "Building release APK on D: drive..."
flutter build apk --release --no-tree-shake-icons

if ($LASTEXITCODE -eq 0) {
    Copy-Item "D:\uniyo_mobile\build\app\outputs\flutter-apk\app-release.apk" "D:\UniYO.apk" -Force
    Write-Host "=========================================================="
    Write-Host "SUCCESS: Production APK created at: D:\UniYO.apk"
    Write-Host "=========================================================="
} else {
    Write-Host "Release build failed, attempting debug build..."
    flutter build apk --debug
    if ($LASTEXITCODE -eq 0) {
        Copy-Item "D:\uniyo_mobile\build\app\outputs\flutter-apk\app-debug.apk" "D:\UniYO.apk" -Force
        Write-Host "=========================================================="
        Write-Host "SUCCESS: Debug APK created at: D:\UniYO.apk"
        Write-Host "=========================================================="
    }
}

