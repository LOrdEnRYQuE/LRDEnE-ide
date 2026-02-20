#!/bin/bash
# Collect and organize build artifacts from all platform builds
# Enhanced with verification, checksums, and manifest generation

set -e  # Exit on error

PROJECT_DIR="/Users/leads/Documents/autonomus/LRDEnE-1"
SOURCE_DIR="$PROJECT_DIR/lrdene-source"
ARTIFACTS_DIR="$PROJECT_DIR/artifacts"
MANIFEST_FILE="$ARTIFACTS_DIR/MANIFEST.json"
BUILD_LOG="$ARTIFACTS_DIR/build-manifest.txt"

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Create platform-specific artifact directories
mkdir -p "$ARTIFACTS_DIR/macos"
mkdir -p "$ARTIFACTS_DIR/windows"
mkdir -p "$ARTIFACTS_DIR/linux"
mkdir -p "$ARTIFACTS_DIR/checksums"

echo ""
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║             LRDEnE Artifact Collection Tool v2.0               ║"
echo "║     Enhanced with manifest, verification, and checksums        ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""
echo "📁 Project Directory: $PROJECT_DIR"
echo "📁 Source Directory:  $SOURCE_DIR"
echo "📁 Output Directory:  $ARTIFACTS_DIR"
echo ""
echo "⏰ Start Time: $(date)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Initialize build manifest
{
    echo "Build Artifact Manifest"
    echo "======================="
    echo ""
    echo "Generated: $(date)"
    echo "Version: 1.110.0"
    echo "Platform: $(uname -s)"
    echo ""
} > "$BUILD_LOG"

# Counter variables
ARTIFACTS_COLLECTED=0
CHECKSUMS_GENERATED=0
ERRORS=0

# Function to generate checksum
generate_checksum() {
    local file="$1"
    local dest_dir="$2"
    
    if [ -f "$file" ]; then
        local filename=$(basename "$file")
        echo -n "  Computing SHA256: $filename ... "
        
        if sha256sum "$file" > "$ARTIFACTS_DIR/checksums/${filename}.sha256" 2>/dev/null; then
            echo -e "${GREEN}✓${NC}"
            ((CHECKSUMS_GENERATED++))
            return 0
        else
            echo -e "${RED}✗${NC}"
            ((ERRORS++))
            return 1
        fi
    fi
}

# Function to copy artifact
copy_artifact() {
    local source="$1"
    local dest="$2"
    local platform="$3"
    
    if [ -f "$source" ] || [ -d "$source" ]; then
        local filename=$(basename "$source")
        echo -n "  Copying: $filename ... "
        
        if cp -r "$source" "$dest/" 2>/dev/null; then
            echo -e "${GREEN}✓${NC} ($(du -sh "$dest/$filename" 2>/dev/null | cut -f1))"
            ((ARTIFACTS_COLLECTED++))
            
            # Generate checksum for files
            if [ -f "$dest/$filename" ]; then
                generate_checksum "$dest/$filename" "$dest"
            fi
            return 0
        else
            echo -e "${RED}✗${NC}"
            ((ERRORS++))
            return 1
        fi
    fi
}

# macOS: Look for .app bundle
echo -e "${BLUE}📦 macOS Artifacts${NC}"
if [ -d "$SOURCE_DIR/VSCode-darwin-arm64" ]; then
    echo "  ✓ Found: VSCode-darwin-arm64 ($(du -sh "$SOURCE_DIR/VSCode-darwin-arm64" | cut -f1))"
    copy_artifact "$SOURCE_DIR/VSCode-darwin-arm64" "$ARTIFACTS_DIR/macos" "macos"
    echo "  ✓ macOS artifacts collected"
else
    echo "  ℹ️  VSCode-darwin-arm64/ not found (may still be building)"
fi

# Windows: Look for .exe installer and setup files
echo ""
echo -e "${BLUE}📦 Windows Artifacts${NC}"
if [ -d "$SOURCE_DIR/VSCode-win32-x64" ]; then
    echo "  ✓ Found: VSCode-win32-x64 ($(du -sh "$SOURCE_DIR/VSCode-win32-x64" | cut -f1))"
    
    # Copy main installer
    if [ -f "$SOURCE_DIR/VSCode-win32-x64/VSCodeSetup-x64.exe" ]; then
        copy_artifact "$SOURCE_DIR/VSCode-win32-x64/VSCodeSetup-x64.exe" "$ARTIFACTS_DIR/windows" "windows"
    fi
    
    # Copy system setup installer if present
    if [ -f "$SOURCE_DIR/VSCode-win32-x64/VSCodeSetup-x64-system.exe" ]; then
        copy_artifact "$SOURCE_DIR/VSCode-win32-x64/VSCodeSetup-x64-system.exe" "$ARTIFACTS_DIR/windows" "windows"
    fi
else
    echo "  ℹ️  VSCode-win32-x64/ not found (may still be building)"
fi

# Linux: Look for .deb and .AppImage
echo ""
echo -e "${BLUE}📦 Linux Artifacts${NC}"
if [ -d "$SOURCE_DIR/VSCode-linux-x64" ]; then
    echo "  ✓ Found: VSCode-linux-x64 ($(du -sh "$SOURCE_DIR/VSCode-linux-x64" | cut -f1))"
    
    # Copy .deb package
    for deb in "$SOURCE_DIR/VSCode-linux-x64"/*.deb; do
        if [ -f "$deb" ]; then
            copy_artifact "$deb" "$ARTIFACTS_DIR/linux" "linux"
        fi
    done
    
    # Copy AppImage
    for appimage in "$SOURCE_DIR/VSCode-linux-x64"/*.AppImage; do
        if [ -f "$appimage" ]; then
            copy_artifact "$appimage" "$ARTIFACTS_DIR/linux" "linux"
            chmod +x "$ARTIFACTS_DIR/linux/$(basename "$appimage")" 2>/dev/null
        fi
    done
else
    echo "  ℹ️  VSCode-linux-x64/ not found (may still be building)"
fi

# Generate combined CHECKSUMS file
echo ""
echo -e "${BLUE}📋 Creating CHECKSUMS.txt${NC}"
{
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║             LRDEnE v1.110.0 - Build Artifacts                 ║"
    echo "║                  SHA256 Checksums                             ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    echo "Generated: $(date)"
    echo "Version: 1.110.0"
    echo "Repository: LRDEnE (VSCode Fork)"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    
    # Checksums for each artifact
    if [ -d "$ARTIFACTS_DIR/checksums" ]; then
        find "$ARTIFACTS_DIR/checksums" -name "*.sha256" -type f | sort | while read checksum_file; do
            artifact_name=$(basename "$checksum_file" .sha256)
            echo "File: $artifact_name"
            cat "$checksum_file"
            echo ""
        done
    fi
    
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "To verify artifacts:"
    echo "  sha256sum -c CHECKSUMS.txt"
    echo ""
} > "$ARTIFACTS_DIR/CHECKSUMS.txt"

echo "  ✓ CHECKSUMS.txt generated"

# Generate manifest JSON
echo ""
echo -e "${BLUE}📊 Creating Manifest${NC}"
{
    echo "{"
    echo "  \"version\": \"1.110.0\","
    echo "  \"buildDate\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\","
    echo "  \"platform\": \"$(uname -s)\","
    echo "  \"artifacts\": {"
    
    # macOS
    echo "    \"macos\": ["
    ls -1 "$ARTIFACTS_DIR/macos"/*.app 2>/dev/null | while read app; do
        echo "      {"
        echo "        \"name\": \"$(basename "$app")\","
        echo "        \"type\": \"app\","
        echo "        \"size\": \"$(du -sh "$app" | cut -f1)\","
        echo "        \"path\": \"macos/$(basename "$app")\""
        echo "      },"
    done | sed '$ s/,$//'
    echo "    ],"
    
    # Windows
    echo "    \"windows\": ["
    ls -1 "$ARTIFACTS_DIR/windows"/*.exe 2>/dev/null | while read exe; do
        echo "      {"
        echo "        \"name\": \"$(basename "$exe")\","
        echo "        \"type\": \"exe\","
        echo "        \"size\": \"$(du -sh "$exe" | cut -f1)\","
        echo "        \"path\": \"windows/$(basename "$exe")\""
        echo "      },"
    done | sed '$ s/,$//'
    echo "    ],"
    
    # Linux
    echo "    \"linux\": ["
    (
        ls -1 "$ARTIFACTS_DIR/linux"/*.deb 2>/dev/null | while read deb; do
            echo "      {"
            echo "        \"name\": \"$(basename "$deb")\","
            echo "        \"type\": \"deb\","
            echo "        \"size\": \"$(du -sh "$deb" | cut -f1)\","
            echo "        \"path\": \"linux/$(basename "$deb")\""
            echo "      },"
        done
        ls -1 "$ARTIFACTS_DIR/linux"/*.AppImage 2>/dev/null | while read appimage; do
            echo "      {"
            echo "        \"name\": \"$(basename "$appimage")\","
            echo "        \"type\": \"AppImage\","
            echo "        \"size\": \"$(du -sh "$appimage" | cut -f1)\","
            echo "        \"path\": \"linux/$(basename "$appimage")\""
            echo "      },"
        done
    ) | sed '$ s/,$//'
    echo "    ]"
    
    echo "  },"
    echo "  \"summary\": {"
    echo "    \"artifactsCollected\": $ARTIFACTS_COLLECTED,"
    echo "    \"checksumsGenerated\": $CHECKSUMS_GENERATED,"
    echo "    \"errors\": $ERRORS"
    echo "  }"
    echo "}"
} > "$ARTIFACTS_DIR/MANIFEST.json"

echo "  ✓ Manifest generated"

# Create summary report
echo ""
echo -e "${BLUE}📈 Creating Summary Report${NC}"
{
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║             Artifact Collection Summary Report                 ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    echo "📅 Date: $(date)"
    echo "📦 Artifacts Directory: $ARTIFACTS_DIR"
    echo ""
    echo "📊 Statistics:"
    echo "  • Artifacts Collected: $ARTIFACTS_COLLECTED"
    echo "  • Checksums Generated: $CHECKSUMS_GENERATED"
    echo "  • Errors: $ERRORS"
    echo ""
    echo "📂 Directory Contents:"
    echo ""
    echo "macOS:"
    if [ -d "$ARTIFACTS_DIR/macos" ]; then
        du -sh "$ARTIFACTS_DIR/macos"/* 2>/dev/null | awk '{print "  • " $2 " (" $1 ")"}'
    else
        echo "  (empty)"
    fi
    echo ""
    echo "Windows:"
    if [ -d "$ARTIFACTS_DIR/windows" ]; then
        ls -lh "$ARTIFACTS_DIR/windows"/* 2>/dev/null | awk '{print "  • " $9 " (" $5 ")"}'
    else
        echo "  (empty)"
    fi
    echo ""
    echo "Linux:"
    if [ -d "$ARTIFACTS_DIR/linux" ]; then
        ls -lh "$ARTIFACTS_DIR/linux"/* 2>/dev/null | awk '{print "  • " $9 " (" $5 ")"}'
    else
        echo "  (empty)"
    fi
    echo ""
    echo "Checksums:"
    ls -lh "$ARTIFACTS_DIR/checksums"/* 2>/dev/null | wc -l | awk '{print "  • " $1 " checksum files generated"}'
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "✓ Summary:"
    echo "  - Total artifact size: $(du -sh "$ARTIFACTS_DIR" | awk '{print $1}')"
    echo "  - Verification: sha256sum -c CHECKSUMS.txt"
    echo "  - Manifest: MANIFEST.json (JSON format)"
    echo "  - Ready for release"
    echo ""
} > "$ARTIFACTS_DIR/SUMMARY.txt"

echo "  ✓ Summary report generated"

# Final summary
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${GREEN}✓ Collection Complete${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📊 Summary:"
echo "  • Artifacts Collected: $ARTIFACTS_COLLECTED"
echo "  • Checksums Generated: $CHECKSUMS_GENERATED"
echo "  • Errors: $ERRORS"
echo ""
echo "📂 Output Location: $ARTIFACTS_DIR"
echo "📋 Manifest: $ARTIFACTS_DIR/MANIFEST.json"
echo "🔐 Checksums: $ARTIFACTS_DIR/CHECKSUMS.txt"
echo "📈 Report: $ARTIFACTS_DIR/SUMMARY.txt"
echo ""
echo "⏰ End Time: $(date)"
echo ""

if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}All artifacts collected successfully!${NC}"
    echo ""
    echo "Next steps:"
    echo "  1. Verify artifacts: cd $ARTIFACTS_DIR && sha256sum -c CHECKSUMS.txt"
    echo "  2. Create GitHub release: gh release create v1.110.0 ..."
    echo "  3. Upload artifacts: gh release upload v1.110.0 ..."
else
    echo -e "${YELLOW}⚠️  Some errors occurred during collection.${NC}"
    echo "Review the output above for details."
fi

echo ""
    echo "Checksums:"
    find . -name "*.sha256" | sort | while read checksum_file; do
        echo "$(basename "$checksum_file"):"
        cat "$checksum_file" | sed 's/^/  /'
    done
} > CHECKSUMS.txt

echo "✓ Checksums created: CHECKSUMS.txt"

# Summary
echo ""
echo "════════════════════════════════════════════════════════════════"
echo "Artifact Summary"
echo "════════════════════════════════════════════════════════════════"
echo ""
echo "macOS:"
du -sh "$ARTIFACTS_DIR/macos"/* 2>/dev/null | sed 's/^/  /'
echo ""
echo "Windows:"
du -sh "$ARTIFACTS_DIR/windows"/* 2>/dev/null | sed 's/^/  /'
echo ""
echo "Linux:"
du -sh "$ARTIFACTS_DIR/linux"/* 2>/dev/null | sed 's/^/  /'
echo ""
echo "Total:"
du -sh "$ARTIFACTS_DIR"
echo ""
echo "Artifact directory ready for release:"
echo "  $ARTIFACTS_DIR"
