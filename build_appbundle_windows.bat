@echo off
echo ========================================
echo   Daily Note - App Bundle Build Script
echo ========================================
echo.

echo Step 1: Cleaning Flutter build...
call flutter clean
if errorlevel 1 goto error

echo.
echo Step 2: Getting dependencies...
call flutter pub get
if errorlevel 1 goto error

echo.
echo Step 3: Removing generated plugin file...
if exist android\app\src\main\java\io\flutter\plugins\GeneratedPluginRegistrant.java (
    del android\app\src\main\java\io\flutter\plugins\GeneratedPluginRegistrant.java
    echo Generated plugin file removed
) else (
    echo Generated plugin file not found (OK)
)

echo.
echo Step 4: Building release App Bundle (AAB)...
call flutter build appbundle --release
if errorlevel 1 goto error

echo.
echo ========================================
echo   BUILD SUCCESSFUL!
echo ========================================
echo.
echo AAB Location: build\app\outputs\bundle\release\app-release.aab
echo.
echo Next Steps:
echo 1. Sign the AAB with your keystore
echo 2. Upload to Google Play Console
echo.
pause
exit /b 0

:error
echo.
echo ========================================
echo   BUILD FAILED!
echo ========================================
echo.
echo Please check the error messages above.
echo.
echo Common solutions:
echo 1. Make sure Java 11 or 17 is installed (not Java 21)
echo 2. Run: flutter doctor -v
echo 3. Run: flutter doctor --android-licenses
echo.
pause
exit /b 1
