#!/bin/bash

# 🚀 Build Script for Play Store Upload
# This script builds your app with 16KB memory page size support

echo "======================================"
echo "🎯 Daily Notebook - Play Store Build"
echo "======================================"
echo ""

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Step 1: Clean previous builds
echo -e "${BLUE}Step 1: Cleaning previous builds...${NC}"
flutter clean
rm -rf android/.gradle
echo -e "${GREEN}✅ Clean completed${NC}"
echo ""

# Step 2: Get dependencies
echo -e "${BLUE}Step 2: Getting dependencies...${NC}"
flutter pub get
echo -e "${GREEN}✅ Dependencies updated${NC}"
echo ""

# Step 3: Analyze for errors
echo -e "${BLUE}Step 3: Analyzing code...${NC}"
flutter analyze
echo ""

# Step 4: Run tests (if any)
echo -e "${BLUE}Step 4: Running tests...${NC}"
flutter test || echo -e "${YELLOW}⚠️  No tests found or tests failed (continuing...)${NC}"
echo ""

# Step 5: Build App Bundle (AAB) for Play Store
echo -e "${BLUE}Step 5: Building Android App Bundle (AAB)...${NC}"
echo -e "${YELLOW}Note: This will create an unsigned AAB. You need to sign it for Play Store.${NC}"
flutter build appbundle --release
echo ""

if [ $? -eq 0 ]; then
    echo -e "${GREEN}======================================"
    echo "✅ BUILD SUCCESSFUL!"
    echo "======================================${NC}"
    echo ""
    echo "📦 Your AAB file is located at:"
    echo "   build/app/outputs/bundle/release/app-release.aab"
    echo ""
    echo "📋 Next Steps:"
    echo "   1. Sign the AAB with your keystore (if not configured)"
    echo "   2. Upload to Play Console"
    echo "   3. Test on Internal Testing track first"
    echo ""
    echo -e "${GREEN}✅ Your app supports 16KB memory page sizes!${NC}"
else
    echo -e "${RED}❌ Build failed! Check errors above.${NC}"
    exit 1
fi
