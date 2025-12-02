@echo off
REM Fix Media.o and rebuild library

set MINGW_PATH=D:\software\QtInstall\Tools\mingw1310_64\bin
set PATH=%MINGW_PATH%;%PATH%

cd /d "%~dp0\liveMedia"

echo Compiling Media.cpp...
g++.exe -c -Iinclude -I../UsageEnvironment/include -I../groupsock/include -I. -O2 -DSOCKLEN_T=int -DLOCALE_NOT_USED -D__MINGW32__ -DNO_OPENSSL=1 -DALLOW_RTSP_SERVER_PORT_REUSE=1 -Wall -Wno-deprecated Media.cpp

if not exist Media.o (
    echo ERROR: Failed to create Media.o
    pause
    exit /b 1
)

echo Media.o created successfully
echo.
echo Rebuilding libliveMedia.a...

del libliveMedia.a 2>nul

mingw32-make.exe libliveMedia.a

if exist libliveMedia.a (
    echo.
    echo SUCCESS: libliveMedia.a rebuilt!
    dir libliveMedia.a
) else (
    echo.
    echo ERROR: Failed to create libliveMedia.a
)

cd ..
pause
