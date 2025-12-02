@echo off
REM ========================================
REM Complete clean and rebuild for Windows
REM ========================================

setlocal enabledelayedexpansion

echo ========================================
echo Complete Clean and Rebuild
echo ========================================

REM Set Qt MinGW compiler path
set MINGW_PATH=D:\software\QtInstall\Tools\mingw1310_64\bin
set PATH=%MINGW_PATH%;%PATH%

REM Navigate to script directory
cd /d "%~dp0"

echo.
echo Step 1: Complete cleanup...
echo.

REM Delete ALL generated files
del /s /q *.o 2>nul
del /s /q *.a 2>nul
del /s /q *.mak 2>nul
del /s /q Makefile 2>nul
del /s /q liveMedia\Makefile 2>nul
del /s /q groupsock\Makefile 2>nul
del /s /q UsageEnvironment\Makefile 2>nul
del /s /q BasicUsageEnvironment\Makefile 2>nul
del /s /q testProgs\Makefile 2>nul
del /s /q mediaServer\Makefile 2>nul
del /s /q proxyServer\Makefile 2>nul
del /s /q hlsProxy\Makefile 2>nul

REM Delete .mak files that might have WSL paths
for /r %%f in (*.mak) do del "%%f" 2>nul

echo Cleanup completed
echo.
echo Step 2: Verify win32config...
echo.

REM Backup original win32config if it exists
if exist win32config.original (
    echo Using existing backup
) else (
    echo No backup found, current win32config will be used
)

echo.
echo Step 3: Generate fresh Makefiles...
echo.

REM Generate Makefiles using genWindowsMakefiles.cmd
call genWindowsMakefiles.cmd

if errorlevel 1 (
    echo ERROR: Failed to generate Makefiles
    pause
    exit /b 1
)

echo.
echo Step 4: Copy .mak files to Makefile...
echo.

copy /Y liveMedia\liveMedia.mak liveMedia\Makefile >nul
copy /Y groupsock\groupsock.mak groupsock\Makefile >nul
copy /Y UsageEnvironment\UsageEnvironment.mak UsageEnvironment\Makefile >nul
copy /Y BasicUsageEnvironment\BasicUsageEnvironment.mak BasicUsageEnvironment\Makefile >nul

REM Check first line of Makefile to verify no WSL paths
findstr /C:"/mnt/" liveMedia\Makefile >nul
if not errorlevel 1 (
    echo.
    echo ERROR: Makefile still contains WSL paths!
    echo Please check win32config file
    pause
    exit /b 1
)

echo Makefiles created successfully (no WSL paths detected)
echo.
echo Step 5: Build libraries...
echo.

cd liveMedia
echo Building liveMedia (this may take several minutes)...
mingw32-make.exe 2>&1 | find /V "g++.exe -c" | find /V "ar.exe cr"
if errorlevel 1 (
    echo.
    echo ERROR: liveMedia build failed
    echo Checking for .o files...
    dir *.o 2>nul
    cd ..
    pause
    exit /b 1
)
echo Checking libliveMedia.a...
if not exist libliveMedia.a (
    echo ERROR: libliveMedia.a was not created!
    dir *.o | find /c ".o"
    cd ..
    pause
    exit /b 1
)
cd ..

cd groupsock
mingw32-make.exe
if errorlevel 1 (
    echo ERROR: groupsock build failed
    cd ..
    pause
    exit /b 1
)
cd ..

cd UsageEnvironment
mingw32-make.exe
if errorlevel 1 (
    echo ERROR: UsageEnvironment build failed
    cd ..
    pause
    exit /b 1
)
cd ..

cd BasicUsageEnvironment
mingw32-make.exe
if errorlevel 1 (
    echo ERROR: BasicUsageEnvironment build failed
    cd ..
    pause
    exit /b 1
)
cd ..

echo.
echo ========================================
echo Verifying libraries...
echo ========================================

set LIB_FOUND=0

if exist liveMedia\libliveMedia.a (
    for %%A in (liveMedia\libliveMedia.a) do echo [OK] liveMedia\libliveMedia.a - %%~zA bytes
    set /a LIB_FOUND+=1
) else (
    echo [MISSING] liveMedia\libliveMedia.a
)

if exist groupsock\libgroupsock.a (
    for %%A in (groupsock\libgroupsock.a) do echo [OK] groupsock\libgroupsock.a - %%~zA bytes
    set /a LIB_FOUND+=1
) else (
    echo [MISSING] groupsock\libgroupsock.a
)

if exist UsageEnvironment\libUsageEnvironment.a (
    for %%A in (UsageEnvironment\libUsageEnvironment.a) do echo [OK] UsageEnvironment\libUsageEnvironment.a - %%~zA bytes
    set /a LIB_FOUND+=1
) else (
    echo [MISSING] UsageEnvironment\libUsageEnvironment.a
)

if exist BasicUsageEnvironment\libBasicUsageEnvironment.a (
    for %%A in (BasicUsageEnvironment\libBasicUsageEnvironment.a) do echo [OK] BasicUsageEnvironment\libBasicUsageEnvironment.a - %%~zA bytes
    set /a LIB_FOUND+=1
) else (
    echo [MISSING] BasicUsageEnvironment\libBasicUsageEnvironment.a
)

echo.
if %LIB_FOUND%==4 (
    echo ========================================
    echo SUCCESS: All 4 libraries built!
    echo ========================================
) else (
    echo ========================================
    echo WARNING: Only %LIB_FOUND%/4 libraries found!
    echo ========================================
)

echo.
pause
