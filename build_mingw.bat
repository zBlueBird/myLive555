@echo off
REM ========================================
REM Build live555 static libraries for Windows
REM Using Qt's MinGW 13.1.0 64-bit compiler
REM ========================================

setlocal enabledelayedexpansion

echo ========================================
echo Building live555 with Qt MinGW 13.1.0
echo ========================================

REM Set Qt MinGW compiler path
set MINGW_PATH=D:\software\QtInstall\Tools\mingw1310_64\bin
set PATH=%MINGW_PATH%;%PATH%

REM Verify compiler
echo.
echo Checking compiler...
where gcc.exe >nul 2>&1
if errorlevel 1 (
    echo ERROR: gcc.exe not found in PATH
    echo Please check MinGW path: %MINGW_PATH%
    pause
    exit /b 1
)

gcc.exe --version | findstr /C:"gcc"
echo.

REM Navigate to script directory
cd /d "%~dp0"

REM Clean previous build
echo Cleaning previous build...

REM First try to clean using make if Makefile exists
if exist Makefile (
    mingw32-make.exe clean 2>nul
)

REM Force delete all old files (use attrib to remove read-only if needed)
echo Removing old build files...
attrib -r -h *.o /s 2>nul
attrib -r -h *.a /s 2>nul
attrib -r -h *.mak /s 2>nul
attrib -r -h Makefile /s 2>nul

del /s /q *.o 2>nul
del /s /q *.a 2>nul
del /s /q *.mak 2>nul

REM Delete Makefiles with force (try multiple times if locked)
for %%d in (. liveMedia groupsock UsageEnvironment BasicUsageEnvironment testProgs mediaServer proxyServer hlsProxy) do (
    if exist "%%d\Makefile" (
        attrib -r "%%d\Makefile" 2>nul
        del /F /Q "%%d\Makefile" 2>nul
        if exist "%%d\Makefile" (
            echo WARNING: Could not delete %%d\Makefile - trying move...
            move /Y "%%d\Makefile" "%%d\Makefile.old" 2>nul
            del /F /Q "%%d\Makefile.old" 2>nul
        )
    )
)

echo Clean completed
echo.

REM Generate Makefiles for MinGW
echo Generating Makefiles for MinGW...

REM Use manual generation (avoids "access denied" issues with genWindowsMakefiles.cmd)
call generate_mak_files.bat

if errorlevel 1 (
    echo ERROR: Failed to generate Makefiles
    pause
    exit /b 1
)

REM Verify .mak files were created
if not exist liveMedia\liveMedia.mak (
    echo ERROR: liveMedia.mak not generated
    pause
    exit /b 1
)

REM Copy .mak to Makefile for mingw32-make (force overwrite with /Y)
echo Creating Makefiles from .mak files...

REM Use copy with force flag - if fails, show detailed error
for %%d in (liveMedia groupsock UsageEnvironment BasicUsageEnvironment) do (
    echo Copying %%d\%%d.mak to %%d\Makefile...
    copy /Y "%%d\%%d.mak" "%%d\Makefile" 2>&1
    if not exist "%%d\Makefile" (
        echo ERROR: Failed to create %%d\Makefile
        echo Trying alternative method...
        type "%%d\%%d.mak" > "%%d\Makefile" 2>&1
        if not exist "%%d\Makefile" (
            echo CRITICAL ERROR: Cannot create %%d\Makefile
            pause
            exit /b 1
        )
    )
)

REM Verify Makefiles exist
if not exist liveMedia\Makefile (
    echo ERROR: Failed to create liveMedia\Makefile
    pause
    exit /b 1
)

REM Create main Makefile
echo Creating main Makefile...
(
echo .PHONY: all clean
echo.
echo all:
echo 	cd liveMedia ^&^& $(MAKE^)
echo 	cd groupsock ^&^& $(MAKE^)
echo 	cd UsageEnvironment ^&^& $(MAKE^)
echo 	cd BasicUsageEnvironment ^&^& $(MAKE^)
echo.
echo clean:
echo 	cd liveMedia ^&^& $(MAKE^) clean
echo 	cd groupsock ^&^& $(MAKE^) clean
echo 	cd UsageEnvironment ^&^& $(MAKE^) clean
echo 	cd BasicUsageEnvironment ^&^& $(MAKE^) clean
) > Makefile

echo Makefiles generated successfully
echo.

REM Build all libraries (single thread to avoid issues)
echo Building live555 libraries...
echo This may take several minutes...
echo.

mingw32-make.exe all

set BUILD_STATUS=%ERRORLEVEL%

if %BUILD_STATUS% neq 0 (
    echo.
    echo ========================================
    echo ERROR: Build failed with status %BUILD_STATUS%
    echo ========================================
    echo.
    echo Trying to build each library individually...
    echo.
    
    cd liveMedia
    mingw32-make.exe
    if errorlevel 1 (
        echo ERROR: liveMedia build failed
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
)

echo.
echo Build completed successfully!
echo.
REM Verify generated libraries
echo.
echo ========================================
echo Build completed! Checking libraries...
echo ========================================

set LIB_FOUND=0

if exist liveMedia\libliveMedia.a (
    echo [OK] liveMedia\libliveMedia.a
    set /a LIB_FOUND+=1
) else (
    echo [MISSING] liveMedia\libliveMedia.a
)

if exist groupsock\libgroupsock.a (
    echo [OK] groupsock\libgroupsock.a
    set /a LIB_FOUND+=1
) else (
    echo [MISSING] groupsock\libgroupsock.a
)

if exist UsageEnvironment\libUsageEnvironment.a (
    echo [OK] UsageEnvironment\libUsageEnvironment.a
    set /a LIB_FOUND+=1
) else (
    echo [MISSING] UsageEnvironment\libUsageEnvironment.a
)

if exist BasicUsageEnvironment\libBasicUsageEnvironment.a (
    echo [OK] BasicUsageEnvironment\libBasicUsageEnvironment.a
    set /a LIB_FOUND+=1
) else (
    echo [MISSING] BasicUsageEnvironment\libBasicUsageEnvironment.a
)

echo.
if %LIB_FOUND%==4 (
    echo ========================================
    echo SUCCESS: All 4 libraries built successfully!
    echo ========================================
) else (
    echo ========================================
    echo WARNING: Only %LIB_FOUND%/4 libraries found!
    echo ========================================
)

echo.
echo Libraries location:
echo   %CD%\liveMedia\libliveMedia.a
echo   %CD%\groupsock\libgroupsock.a
echo   %CD%\UsageEnvironment\libUsageEnvironment.a
echo   %CD%\BasicUsageEnvironment\libBasicUsageEnvironment.a
echo.

pause
