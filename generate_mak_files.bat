@echo off
REM ========================================
REM Generate .mak files manually for MinGW
REM Avoids the "access denied" issue with type command
REM ========================================

setlocal enabledelayedexpansion

cd /d "%~dp0"

echo Generating .mak files manually...
echo.

REM Function to generate a .mak file
REM %1 = directory name
REM %2 = makefile name (e.g., liveMedia)

call :generate_mak liveMedia liveMedia
call :generate_mak groupsock groupsock
call :generate_mak UsageEnvironment UsageEnvironment
call :generate_mak BasicUsageEnvironment BasicUsageEnvironment
call :generate_mak testProgs testProgs
call :generate_mak mediaServer mediaServer
call :generate_mak proxyServer proxyServer
call :generate_mak hlsProxy hlsProxy

echo.
echo All .mak files generated successfully!
goto :eof

:generate_mak
set DIR=%1
set NAME=%2

echo Generating %DIR%\%NAME%.mak...

REM Change to the directory
pushd "%DIR%"

REM Create the .mak file by combining three files
copy /Y Makefile.head + ..\win32config + Makefile.tail "%NAME%.mak" >nul 2>&1

if exist "%NAME%.mak" (
    echo   [OK] %DIR%\%NAME%.mak created
) else (
    echo   [ERROR] Failed to create %DIR%\%NAME%.mak
)

popd
goto :eof
