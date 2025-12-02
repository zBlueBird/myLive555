#!/bin/bash
# ========================================
# Quick build script for live555 in WSL
# ========================================

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Live555 Build Script for WSL${NC}"
echo -e "${GREEN}========================================${NC}"

# Set MinGW path
MINGW_BIN="/mnt/d/software/QtInstall/Tools/mingw1310_64/bin"

# Check if MinGW exists
if [ ! -d "$MINGW_BIN" ]; then
    echo -e "${RED}ERROR: MinGW not found at $MINGW_BIN${NC}"
    echo "Please update the path in this script"
    exit 1
fi

# Add MinGW to PATH (without trailing slash)
export PATH="$MINGW_BIN:$PATH"

# Verify compilers (with explicit path to avoid shell interpretation issues)
echo ""
echo -e "${YELLOW}Checking compilers...${NC}"

# Test if we can execute Windows binaries from WSL
if ! "$MINGW_BIN/gcc.exe" --version > /dev/null 2>&1; then
    echo -e "${RED}ERROR: Cannot execute Windows binaries from WSL${NC}"
    echo "Make sure WSL can execute .exe files (binfmt_misc)"
    exit 1
fi

echo "✓ GCC: $("$MINGW_BIN/gcc.exe" --version | head -n 1)"
echo "✓ G++: $("$MINGW_BIN/g++.exe" --version | head -n 1)"
echo "✓ AR:  $("$MINGW_BIN/ar.exe" --version | head -n 1)"

# Navigate to script directory
cd "$(dirname "$0")"

# Clean
echo ""
echo -e "${YELLOW}Cleaning old build...${NC}"
make clean 2>/dev/null || true
find . -name "*.o" -type f -delete 2>/dev/null || true
find . -name "*.a" -type f -delete 2>/dev/null || true

# Generate Makefiles
echo ""
echo -e "${YELLOW}Generating Makefiles...${NC}"
./genMakefiles mingw-cross

if [ ! -f Makefile ]; then
    echo -e "${RED}ERROR: Makefile generation failed${NC}"
    exit 1
fi

# Build
echo ""
echo -e "${YELLOW}Building (this may take a few minutes)...${NC}"
make -j$(nproc)

# Verify
echo ""
echo -e "${YELLOW}Verifying libraries...${NC}"

LIBS=(
    "liveMedia/libliveMedia.a"
    "groupsock/libgroupsock.a"
    "UsageEnvironment/libUsageEnvironment.a"
    "BasicUsageEnvironment/libBasicUsageEnvironment.a"
)

ALL_FOUND=true
for lib in "${LIBS[@]}"; do
    if [ -f "$lib" ]; then
        SIZE=$(du -h "$lib" | cut -f1)
        echo -e "${GREEN}✓${NC} $lib (${SIZE})"
    else
        echo -e "${RED}✗${NC} $lib (missing)"
        ALL_FOUND=false
    fi
done

echo ""
if [ "$ALL_FOUND" = true ]; then
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}SUCCESS! All libraries built${NC}"
    echo -e "${GREEN}========================================${NC}"
    exit 0
else
    echo -e "${RED}========================================${NC}"
    echo -e "${RED}ERROR: Some libraries missing${NC}"
    echo -e "${RED}========================================${NC}"
    exit 1
fi
