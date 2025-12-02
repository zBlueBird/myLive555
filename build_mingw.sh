#!/bin/bash
# ========================================
# Build live555 static libraries for Windows
# Using Qt's MinGW 13.1.0 64-bit compiler (via WSL)
# Cross-compilation from Linux/WSL
# ========================================

echo "========================================"
echo "Building live555 with Qt MinGW 13.1.0"
echo "Cross-compiling from WSL"
echo "========================================"

# Set Qt MinGW compiler path (Windows path in WSL)
MINGW_PATH="/mnt/d/software/QtInstall/Tools/mingw1310_64/bin"
export PATH="$MINGW_PATH:$PATH"

# Verify compiler
echo ""
echo "Checking compiler..."
if ! command -v gcc.exe &> /dev/null; then
    echo "ERROR: gcc.exe not found in PATH"
    echo "Please check MinGW path: $MINGW_PATH"
    echo "Current PATH: $PATH"
    exit 1
fi

echo "Compiler found:"
gcc.exe --version | head -n 1
g++.exe --version | head -n 1
ar.exe --version | head -n 1
echo ""

# Navigate to live555 directory
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

echo "Working directory: $(pwd)"
echo ""

# Clean previous build
echo "Cleaning previous build..."
if [ -f Makefile ]; then
    make clean 2>/dev/null || true
fi
find . -name "*.o" -delete 2>/dev/null || true
find . -name "*.a" -delete 2>/dev/null || true
echo "Clean completed"
echo ""

# Generate Makefiles for MinGW cross-compilation
echo "Generating Makefiles for MinGW cross-compilation..."
./genMakefiles mingw-cross

if [ $? -ne 0 ]; then
    echo "ERROR: Failed to generate Makefiles"
    exit 1
fi

# Build all libraries
echo ""
echo "Building live555 libraries..."
echo "This may take several minutes..."
echo ""

# Use standard make (not mingw32-make)
make -j4

BUILD_STATUS=$?

if [ $BUILD_STATUS -ne 0 ]; then
    echo ""
    echo "========================================"
    echo "ERROR: Build failed with status $BUILD_STATUS"
    echo "========================================"
    echo ""
    echo "Troubleshooting tips:"
    echo "1. Check if all MinGW tools are accessible:"
    echo "   which gcc.exe g++.exe ar.exe"
    echo "2. Verify config.mingw-cross file exists"
    echo "3. Check for compilation errors above"
    echo ""
    exit 1
fi

# Verify generated libraries
echo ""
echo "========================================"
echo "Build completed! Checking libraries..."
echo "========================================"

LIB_FOUND=0

if [ -f liveMedia/libliveMedia.a ]; then
    echo "[OK] liveMedia/libliveMedia.a"
    LIB_FOUND=$((LIB_FOUND + 1))
else
    echo "[MISSING] liveMedia/libliveMedia.a"
fi

if [ -f groupsock/libgroupsock.a ]; then
    echo "[OK] groupsock/libgroupsock.a"
    LIB_FOUND=$((LIB_FOUND + 1))
else
    echo "[MISSING] groupsock/libgroupsock.a"
fi

if [ -f UsageEnvironment/libUsageEnvironment.a ]; then
    echo "[OK] UsageEnvironment/libUsageEnvironment.a"
    LIB_FOUND=$((LIB_FOUND + 1))
else
    echo "[MISSING] UsageEnvironment/libUsageEnvironment.a"
fi

if [ -f BasicUsageEnvironment/libBasicUsageEnvironment.a ]; then
    echo "[OK] BasicUsageEnvironment/libBasicUsageEnvironment.a"
    LIB_FOUND=$((LIB_FOUND + 1))
else
    echo "[MISSING] BasicUsageEnvironment/libBasicUsageEnvironment.a"
fi

echo ""
if [ $LIB_FOUND -eq 4 ]; then
    echo "========================================"
    echo "SUCCESS: All 4 libraries built successfully!"
    echo "========================================"
else
    echo "========================================"
    echo "WARNING: Only $LIB_FOUND/4 libraries found!"
    echo "========================================"
fi

echo ""
echo "Libraries location:"
echo "  $(pwd)/liveMedia/libliveMedia.a"
echo "  $(pwd)/groupsock/libgroupsock.a"
echo "  $(pwd)/UsageEnvironment/libUsageEnvironment.a"
echo "  $(pwd)/BasicUsageEnvironment/libBasicUsageEnvironment.a"
echo ""
