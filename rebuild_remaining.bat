@echo off
REM Rebuild with NO_GETIFADDRS fix

set MINGW_PATH=D:\software\QtInstall\Tools\mingw1310_64\bin
set PATH=%MINGW_PATH%;%PATH%

cd /d "%~dp0"

echo Regenerating Makefiles with NO_GETIFADDRS fix...
call genWindowsMakefiles.cmd

echo Copying .mak to Makefile...
copy /Y groupsock\groupsock.mak groupsock\Makefile >nul
copy /Y UsageEnvironment\UsageEnvironment.mak UsageEnvironment\Makefile >nul
copy /Y BasicUsageEnvironment\BasicUsageEnvironment.mak BasicUsageEnvironment\Makefile >nul

echo.
echo Building groupsock...
cd groupsock
mingw32-make.exe
if errorlevel 1 (
    echo ERROR: groupsock build failed
    cd ..
    pause
    exit /b 1
)
cd ..

echo.
echo Building UsageEnvironment...
cd UsageEnvironment
mingw32-make.exe
if errorlevel 1 (
    echo ERROR: UsageEnvironment build failed
    cd ..
    pause
    exit /b 1
)
cd ..

echo.
echo Building BasicUsageEnvironment...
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
echo Verifying all libraries...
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
    echo.
    echo Next step: Build Qt project in Qt Creator
) else (
    echo ========================================
    echo ERROR: Only %LIB_FOUND%/4 libraries found!
    echo ========================================
)

echo.
pause
