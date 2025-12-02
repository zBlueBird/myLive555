#!/bin/bash
# ========================================
# Rebuild live555 from scratch
# ========================================

set -e

echo "========================================="
echo "Cleaning and rebuilding live555"
echo "========================================="

cd "$(dirname "$0")"

# Set compiler path
export PATH="/mnt/d/software/QtInstall/Tools/mingw1310_64/bin:$PATH"

# Test compiler
echo "Testing compiler..."
/mnt/d/software/QtInstall/Tools/mingw1310_64/bin/g++.exe --version | head -1

# Clean everything
echo ""
echo "Cleaning..."
make clean 2>/dev/null || true
find . -name "*.o" -delete 2>/dev/null || true
find . -name "*.a" -delete 2>/dev/null || true
rm -f Makefile */Makefile 2>/dev/null || true

# Generate Makefiles
echo ""
echo "Generating Makefiles..."
./genMakefiles mingw-cross

# Build with explicit compiler calls
echo ""
echo "Building libraries..."
make -j1

# Verify
echo ""
echo "========================================="
echo "Checking results..."
ls -lh liveMedia/libliveMedia.a 2>/dev/null && echo "✓ liveMedia" || echo "✗ liveMedia"
ls -lh groupsock/libgroupsock.a 2>/dev/null && echo "✓ groupsock" || echo "✗ groupsock"
ls -lh UsageEnvironment/libUsageEnvironment.a 2>/dev/null && echo "✓ UsageEnvironment" || echo "✗ UsageEnvironment"
ls -lh BasicUsageEnvironment/libBasicUsageEnvironment.a 2>/dev/null && echo "✓ BasicUsageEnvironment" || echo "✗ BasicUsageEnvironment"
echo "========================================="
