@echo off
REM Continue building remaining libraries

set MINGW_PATH=D:\software\QtInstall\Tools\mingw1310_64\bin
set PATH=%MINGW_PATH%;%PATH%

cd /d "%~dp0"

echo ========================================
echo Continue Building Live555 Libraries
echo ========================================
echo.

REM Rebuild liveMedia.a with Media.o
cd liveMedia
if not exist Media.o (
    echo Compiling Media.cpp...
    g++.exe -c -Iinclude -I../UsageEnvironment/include -I../groupsock/include -I. -O2 -DSOCKLEN_T=int -DLOCALE_NOT_USED -D__MINGW32__ -DNO_OPENSSL=1 -DALLOW_RTSP_SERVER_PORT_REUSE=1 -Wall -Wno-deprecated Media.cpp
)

if exist libliveMedia.a (
    echo [1/4] liveMedia - Already built
) else (
    echo [1/4] Building liveMedia...
    mingw32-make.exe libliveMedia.a
    if errorlevel 1 (
        echo ERROR: liveMedia build failed
        cd ..
        pause
        exit /b 1
    )
)
cd ..

REM Build groupsock
cd groupsock
if exist libgroupsock.a (
    echo [2/4] groupsock - Already built
) else (
    echo [2/4] Building groupsock...
    mingw32-make.exe
    if errorlevel 1 (
        echo ERROR: groupsock build failed
        cd ..
        pause
        exit /b 1
    )
)
cd ..

REM Build UsageEnvironment
cd UsageEnvironment
if exist libUsageEnvironment.a (
    echo [3/4] UsageEnvironment - Already built
) else (
    echo [3/4] Building UsageEnvironment...
    mingw32-make.exe
    if errorlevel 1 (
        echo ERROR: UsageEnvironment build failed
        cd ..
        pause
        exit /b 1
    )
)
cd ..

REM Build BasicUsageEnvironment
cd BasicUsageEnvironment
if exist libBasicUsageEnvironment.a (
    echo [4/4] BasicUsageEnvironment - Already built
) else (
    echo [4/4] Building BasicUsageEnvironment...
    mingw32-make.exe
    if errorlevel 1 (
        echo ERROR: BasicUsageEnvironment build failed
        cd ..
        pause
        exit /b 1
    )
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
    echo.
    echo You can now build the Qt project in Qt Creator
) else (
    echo ========================================
    echo WARNING: Only %LIB_FOUND%/4 libraries found!
    echo ========================================
)

echo.
pause
