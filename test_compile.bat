@echo off
REM Test single file compilation

set MINGW_PATH=D:\software\QtInstall\Tools\mingw1310_64\bin
set PATH=%MINGW_PATH%;%PATH%

cd /d "%~dp0\liveMedia"

echo Testing compilation of Media.cpp...
echo.

g++.exe -c -Iinclude -I../UsageEnvironment/include -I../groupsock/include -I. -O2 -DSOCKLEN_T=int -DLOCALE_NOT_USED -D__MINGW32__ -DNO_OPENSSL=1 -DALLOW_RTSP_SERVER_PORT_REUSE=1 -Wall -Wno-deprecated Media.cpp

if errorlevel 1 (
    echo.
    echo ERROR: Compilation failed!
    pause
    exit /b 1
)

if exist Media.o (
    echo.
    echo SUCCESS: Media.o created!
    dir Media.o
) else (
    echo.
    echo ERROR: Media.o was not created!
)

pause
