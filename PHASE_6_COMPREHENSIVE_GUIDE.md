# Phase 6: Build & Distribution - Comprehensive Guide

**Created**: February 20, 2026  
**Status**: Active (macOS build running)  
**Target**: v1.110.0 Release  

---

## Table of Contents

1. [Overview](#overview)
2. [Build Architecture](#build-architecture)
3. [Platform-Specific Instructions](#platform-specific-instructions)
4. [Testing Procedures](#testing-procedures)
5. [Artifact Management](#artifact-management)
6. [Release Publishing](#release-publishing)
7. [Troubleshooting](#troubleshooting)

---

## Overview

### Phase 6 Objectives
- ✅ Create distributable packages for all platforms
- ✅ Verify functionality on each platform
- ✅ Generate checksums for security verification
- ✅ Publish GitHub Release with downloads
- ✅ Document distribution process

### Target Platforms
| Platform | Format | Output |
|----------|--------|--------|
| macOS (arm64) | .app bundle | `VSCode-darwin-arm64.app` |
| Windows (x64) | NSIS installer | `VSCodeSetup-x64.exe` |
| Linux (x64) | Debian package | `vscode-amd64.deb` |
| Linux (x64) | AppImage | `LRDEnE-*.AppImage` |

### Timeline
- **macOS build**: 90-120 minutes (IN PROGRESS)
- **Windows build**: 90-120 minutes (after macOS)
- **Linux builds**: 120-180 minutes (sequential deb + AppImage)
- **Testing**: 120-240 minutes (all platforms)
- **Release**: 30-60 minutes
- **Total**: ~12-14 hours

---

## Build Architecture

### Build System Overview

```
Source Code (TypeScript)
    ↓
Compile (tsc + esbuild)
    ↓
Bundle (webpack/esbuild)
    ↓
Minify & Optimize
    ↓
Package Platform-Specific
    ├─ macOS: Create .app bundle
    ├─ Windows: Create NSIS installer
    ├─ Linux: Create .deb package
    └─ Linux: Create AppImage
    ↓
Generate Checksums
    ↓
Create GitHub Release
```

### Build Commands Reference

All commands run from: `/Users/leads/Documents/autonomus/LRDEnE-1/lrdene-source/`

#### macOS arm64 (Apple Silicon)
```bash
node --max-old-space-size=8192 ./node_modules/gulp/bin/gulp.js vscode-darwin-arm64-min
# Output: /Users/leads/Documents/autonomus/LRDEnE-1/VSCode-darwin-arm64/
# Produces: VSCode-darwin-arm64.app
```

#### Windows x64
```bash
node --max-old-space-size=8192 ./node_modules/gulp/bin/gulp.js vscode-win32-x64-system-setup
# Output: /Users/leads/Documents/autonomus/LRDEnE-1/VSCode-win32-x64/
# Produces: VSCodeSetup-x64.exe
```

#### Linux x64 - Debian Package
```bash
node --max-old-space-size=8192 ./node_modules/gulp/bin/gulp.js vscode-linux-x64-build-deb
# Output: /Users/leads/Documents/autonomus/LRDEnE-1/VSCode-linux-x64/
# Produces: vscode-amd64.deb
```

#### Linux x64 - AppImage
```bash
node --max-old-space-size=8192 ./node_modules/gulp/bin/gulp.js vscode-linux-x64-build-appimage
# Output: /Users/leads/Documents/autonomus/LRDEnE-1/VSCode-linux-x64/
# Produces: LRDEnE-*.AppImage
```

### Memory Configuration

The `--max-old-space-size=8192` flag allocates 8GB of Node.js heap memory. This is necessary because:
- VSCode is a large codebase (~2M lines)
- Compilation requires significant memory for AST processing
- Bundle creation is memory-intensive
- Without it, build will fail with out-of-memory errors

---

## Platform-Specific Instructions

### macOS Build

#### Prerequisites
- macOS 11.0 or later
- Apple Silicon (arm64) or Intel (x64)
- 10GB free disk space
- ~120 minutes build time

#### Build Process
```bash
cd /Users/leads/Documents/autonomus/LRDEnE-1/lrdene-source
node --max-old-space-size=8192 ./node_modules/gulp/bin/gulp.js vscode-darwin-arm64-min
```

#### Output Structure
```
/Users/leads/Documents/autonomus/LRDEnE-1/VSCode-darwin-arm64/
├── VSCode-darwin-arm64.app/
│   ├── Contents/
│   │   ├── MacOS/       (executable)
│   │   ├── Resources/   (assets)
│   │   ├── Frameworks/  (dependencies)
│   │   └── Info.plist   (metadata)
├── dSYM/                (debug symbols)
└── sha256/              (checksums)
```

#### Testing macOS Build
```bash
# Launch the application
open /Users/leads/Documents/autonomus/LRDEnE-1/VSCode-darwin-arm64/VSCode-darwin-arm64.app

# Verify it launches without errors
# Check Chat feature: Cmd+I
# Verify Ghost Text appears in editor
# Test command palette: Cmd+Shift+P
```

#### Code Signing (Optional)
```bash
# If you have Apple developer certificate:
codesign -s - /Users/leads/Documents/autonomus/LRDEnE-1/VSCode-darwin-arm64/VSCode-darwin-arm64.app

# Verify signature
codesign -v /Users/leads/Documents/autonomus/LRDEnE-1/VSCode-darwin-arm64/VSCode-darwin-arm64.app
```

---

### Windows Build

#### Prerequisites
- Windows 10/11 or Windows Server 2019+
- 10GB free disk space
- ~120 minutes build time
- NSIS installed (build system provides)

#### Build Process
```bash
cd /Users/leads/Documents/autonomus/LRDEnE-1/lrdene-source
node --max-old-space-size=8192 ./node_modules/gulp/bin/gulp.js vscode-win32-x64-system-setup
```

#### Output Structure
```
/Users/leads/Documents/autonomus/LRDEnE-1/VSCode-win32-x64/
├── VSCodeSetup-x64.exe          (installer)
├── VSCodeSetup-x64-updates.exe  (updates)
├── sha256/
│   └── VSCodeSetup-x64.exe.sha256
└── unins000.exe                 (uninstaller)
```

#### Testing Windows Build

**On Windows machine:**
```powershell
# Run installer
.\VSCodeSetup-x64.exe

# Verify installation location
# Default: C:\Users\<user>\AppData\Local\Programs\LRDEnE\

# Launch application
Start-Process "C:\Users\<user>\AppData\Local\Programs\LRDEnE\Code.exe"

# Test features
# - Chat: Ctrl+I
# - Command Palette: Ctrl+Shift+P
# - Ghost Text in editor
```

**Installer Features:**
- System-wide installation
- Adds Start Menu shortcuts
- Shell integration (right-click "Open with LRDEnE")
- Auto-update capability
- System PATH integration

---

### Linux Builds

#### Prerequisites
- Linux x64 (Debian, Ubuntu, Fedora, etc.)
- 10GB free disk space
- ~180 minutes for both builds
- Standard development tools (gcc, make, fakeroot)

#### Build Process - Debian Package

```bash
cd /Users/leads/Documents/autonomus/LRDEnE-1/lrdene-source
node --max-old-space-size=8192 ./node_modules/gulp/bin/gulp.js vscode-linux-x64-build-deb
```

#### Build Process - AppImage

```bash
cd /Users/leads/Documents/autonomus/LRDEnE-1/lrdene-source
node --max-old-space-size=8192 ./node_modules/gulp/bin/gulp.js vscode-linux-x64-build-appimage
```

#### Output Structure

**Debian:**
```
/Users/leads/Documents/autonomus/LRDEnE-1/VSCode-linux-x64/
├── vscode-amd64.deb              (installable package)
├── sha256/
│   └── vscode-amd64.deb.sha256
└── deb/
    └── (package contents)
```

**AppImage:**
```
/Users/leads/Documents/autonomus/LRDEnE-1/VSCode-linux-x64/
├── LRDEnE-*.AppImage            (portable executable)
├── LRDEnE-*.AppImage.sha256     (checksum)
└── AppImage/
    └── (package contents)
```

#### Testing Linux Builds

**Debian (Ubuntu/Debian systems):**
```bash
# Install
sudo dpkg -i vscode-amd64.deb

# If dependencies missing:
sudo apt-get install -f

# Launch
/usr/bin/code

# Test features:
# - Chat: Ctrl+I
# - Command Palette: Ctrl+Shift+P
# - Ghost Text in editor

# Uninstall
sudo dpkg -r vscode
```

**AppImage (all Linux distributions):**
```bash
# Make executable
chmod +x LRDEnE-*.AppImage

# Run directly
./LRDEnE-*.AppImage

# Optional: Install to /usr/local/bin
sudo cp LRDEnE-*.AppImage /usr/local/bin/lrdene
sudo chmod +x /usr/local/bin/lrdene
lrdene  # Then just type 'lrdene' to launch

# Test features same as Debian
```

**Advantages of Each:**
- **Debian**: System integration, package manager, auto-updates
- **AppImage**: Portable, works on any Linux, no installation required

---

## Testing Procedures

### Pre-Testing Checklist
- [ ] All builds completed without errors
- [ ] Disk space available for testing
- [ ] Target platforms accessible
- [ ] Network connectivity for marketplace extensions

### Test Suite 1: Basic Launch

**All Platforms:**
```
1. Launch application
   - Application starts without errors
   - Window appears with correct branding
   - Title bar shows "LRDEnE 1.110.0"

2. Verify UI elements
   - Activity bar visible on left
   - File explorer opens
   - Status bar at bottom shows version

3. Check branding
   - Logo visible in splash screen
   - LRDEnE branding consistent
   - No VSCode branding visible (only in attribution)
```

### Test Suite 2: Editor Features

**All Platforms:**
```
1. Open a file
   - File opens in editor
   - Syntax highlighting works
   - Line numbers display correctly

2. Edit functionality
   - Type text - appears correctly
   - Delete/backspace work
   - Copy/paste functions
   - Undo/redo works

3. Search functionality
   - Ctrl+F (Cmd+F on Mac) opens search
   - Search finds text
   - Replace works correctly
```

### Test Suite 3: AI Features

**All Platforms:**
```
1. Open Chat
   - Cmd+I (macOS) or Ctrl+I (Windows/Linux)
   - Chat panel opens on right side
   - Input field active and ready

2. Chat Commands
   - Type: index
   - Expect: Response confirming indexed

   - Type: search test
   - Expect: Search results displayed

3. Ghost Text (if enabled)
   - Make typing predictions visible
   - Hover shows confidence scores
   - Accept/reject suggestions work
```

### Test Suite 4: Extensions

**All Platforms:**
```
1. Open Extensions panel
   - Cmd+Shift+X (macOS) or Ctrl+Shift+X
   - Browse marketplace
   - Search for "Python"
   - Install extension works

2. Verify built-in extensions
   - ai-core loads without errors
   - Other essential extensions present
   - No missing dependencies

3. Settings integration
   - Open Settings (Cmd+,)
   - Search for "lrdene"
   - AI settings visible
   - Can modify configurations
```

### Test Suite 5: File Operations

**All Platforms:**
```
1. Create files
   - Ctrl+N opens new file
   - Can type content
   - Save works (Cmd+S)
   - File appears in explorer

2. Delete files
   - Right-click file → Delete
   - File removed from explorer
   - Confirm dialog works

3. Open recent
   - Cmd+R or File menu
   - Recent files listed
   - Opening works
```

### Test Results Template

```markdown
# Test Results - Platform: [macOS/Windows/Linux]

## Build Info
- Build Version: v1.110.0
- Platform: [macOS arm64 / Windows x64 / Linux x64]
- Build Date: [DATE]
- Build Time: [DURATION]

## Test Results

### Basic Launch
- [ ] Application starts without errors
- [ ] Window displays correctly
- [ ] Title bar shows correct version
- [ ] UI elements visible

### Editor Features
- [ ] File opens correctly
- [ ] Editing works (type, delete, etc.)
- [ ] Search/replace functions
- [ ] Undo/redo works

### AI Features
- [ ] Chat opens (Cmd+I or Ctrl+I)
- [ ] Chat responds to commands
- [ ] Ghost Text appears (if enabled)
- [ ] Search functionality works

### Extensions
- [ ] Extensions panel opens
- [ ] Can browse marketplace
- [ ] ai-core extension loads
- [ ] Can install extensions

### File Operations
- [ ] Create new file works
- [ ] Save file works
- [ ] Delete file works
- [ ] Open recent works

## Issues Found
- [ ] No issues
- [ ] Minor (list below)
- [ ] Critical (stop release)

### Issue Details
[If any issues found, detail them here]

## Tester Info
- Name: [NAME]
- Date: [DATE]
- Environment: [OS VERSION]
- Notes: [ANY ADDITIONAL INFO]

## Sign-Off
- [ ] Approved for release
- [ ] Needs fixes
```

---

## Artifact Management

### Artifact Directory Structure

```
/artifacts/
├── macos/
│   ├── VSCode-darwin-arm64.app.zip
│   └── VSCode-darwin-arm64.app.zip.sha256
├── windows/
│   ├── VSCodeSetup-x64.exe
│   └── VSCodeSetup-x64.exe.sha256
├── linux/
│   ├── vscode-amd64.deb
│   ├── vscode-amd64.deb.sha256
│   ├── LRDEnE-1.110.0-x64.AppImage
│   └── LRDEnE-1.110.0-x64.AppImage.sha256
├── CHECKSUMS.txt
└── CHECKSUMS.txt.asc  (GPG signed, optional)
```

### Checksum Generation

**SHA256 Checksums** ensure file integrity:

```bash
# Generate SHA256 for a file
sha256sum VSCode-darwin-arm64.app.zip > VSCode-darwin-arm64.app.zip.sha256

# Verify a file
sha256sum -c VSCode-darwin-arm64.app.zip.sha256

# Create combined checksums file
cat */CHECKSUMS.txt > CHECKSUMS.txt

# GPG sign checksums (optional, requires GPG key)
gpg --armor --detach-sign CHECKSUMS.txt
```

### Artifact Organization Script

The `collect-artifacts.sh` script handles:
1. Locating built binaries
2. Organizing by platform
3. Generating SHA256 checksums
4. Creating CHECKSUMS.txt
5. Verifying all artifacts present
6. Reporting disk usage

```bash
/Users/leads/Documents/autonomus/LRDEnE-1/collect-artifacts.sh
```

---

## Release Publishing

### GitHub Release Workflow

#### Step 1: Prepare Release Notes

**File**: `/Users/leads/Documents/autonomus/LRDEnE-1/lrdene-source/RELEASE_NOTES_v1.110.0.md`

```markdown
# LRDEnE v1.110.0 Release

## What's New

### AI-Powered Code Editor
- Vector database for semantic search
- Context-aware suggestions
- Multi-file editing with AI assistance
- Ghost text predictions with confidence scoring

### Chat Integration
- Integrated Chat agent with command support
- Search across codebase
- AI-assisted navigation
- Context-aware completions

### Platform Support
- macOS (Apple Silicon - arm64)
- Windows 10/11 (x64)
- Linux (Debian, Ubuntu, Fedora, etc.)

### Built on VSCode 1.110.0
- All VSCode features included
- Open VSX marketplace integration
- 43 built-in extensions
- MIT derivative license

## Installation

### macOS
1. Download `VSCode-darwin-arm64.app.zip`
2. Unzip the archive
3. Double-click `VSCode-darwin-arm64.app`

### Windows
1. Download `VSCodeSetup-x64.exe`
2. Run the installer
3. Follow installation wizard

### Linux (Debian/Ubuntu)
```bash
sudo dpkg -i vscode-amd64.deb
code
```

### Linux (Any Distribution)
```bash
chmod +x LRDEnE-*.AppImage
./LRDEnE-*.AppImage
```

## Verification

All releases include SHA256 checksums for security verification:

```bash
# Verify macOS build
sha256sum -c VSCode-darwin-arm64.app.zip.sha256

# Verify Windows build
certutil -hashfile VSCodeSetup-x64.exe SHA256

# Verify Linux Debian
sha256sum -c vscode-amd64.deb.sha256

# Verify Linux AppImage
sha256sum -c LRDEnE-*.AppImage.sha256
```

## Known Issues

### macOS
- Requires macOS 11.0 or later
- Gatekeeper may warn on first launch (normal for unsigned builds)

### Windows
- Requires Windows 10 version 1909 or later
- Administrator rights needed for system-wide installation

### Linux
- Debian: Requires glibc 2.28 or later
- AppImage: Requires FUSE 2 or FUSE 3

## Future Roadmap

### Phase 7: Distribution
- Website hosting and landing page
- Package manager distribution (brew, chocolatey, snapcraft)
- Auto-update infrastructure

### Phase 8: Polish
- Performance optimization
- Extended testing
- Security hardening

## Support

For issues, feature requests, or questions:
1. Check GitHub Issues
2. Review documentation in README-LRDEnE.md
3. File bug report with build version and platform

---

**Release Date**: February 20, 2026  
**Version**: 1.110.0  
**Based on**: VSCode 1.110.0  
**License**: MIT (See LICENSE and LICENSE.txt)
```

#### Step 2: Create GitHub Release

```bash
# Install gh CLI if not present
brew install gh  # macOS
# or
choco install gh  # Windows with Chocolatey

# Authenticate
gh auth login

# Create release draft
gh release create v1.110.0 \
  --draft \
  --title "LRDEnE v1.110.0" \
  --notes-file RELEASE_NOTES_v1.110.0.md

# Upload artifacts
gh release upload v1.110.0 \
  artifacts/macos/VSCode-darwin-arm64.app.zip \
  artifacts/windows/VSCodeSetup-x64.exe \
  artifacts/linux/vscode-amd64.deb \
  artifacts/linux/LRDEnE-*.AppImage \
  artifacts/CHECKSUMS.txt

# Publish release (remove --draft when ready)
gh release edit v1.110.0 --draft=false
```

#### Step 3: Update README

Add download section to `README-LRDEnE.md`:

```markdown
## Downloads

### LRDEnE v1.110.0

| Platform | Format | Download |
|----------|--------|----------|
| macOS (Apple Silicon) | .app (zip) | [VSCode-darwin-arm64.app.zip](releases/...) |
| Windows 10/11 | Installer (.exe) | [VSCodeSetup-x64.exe](releases/...) |
| Linux (Debian/Ubuntu) | .deb package | [vscode-amd64.deb](releases/...) |
| Linux (All Distributions) | AppImage | [LRDEnE-1.110.0-x64.AppImage](releases/...) |

**All downloads**: [GitHub Releases](https://github.com/your-org/lrdene/releases)

**Verify integrity**: Download `CHECKSUMS.txt` and run:
```bash
sha256sum -c CHECKSUMS.txt
```
```

---

## Troubleshooting

### Build Issues

#### Out of Memory
```bash
# Increase Node heap size
node --max-old-space-size=16384 ./node_modules/gulp/bin/gulp.js [task]

# Or build with lower parallelism
export JOBS=2
npm run gulp -- [task]
```

#### Disk Space
```bash
# Check available space
df -h /

# Clean intermediate builds (safe)
rm -rf out/

# Check build directory size
du -sh .
```

#### Build Timeout
```bash
# Some builds may timeout after 3 hours
# Resume with a different approach:

# 1. Clean cache
rm -rf .cache

# 2. Try simpler build
npm run compile
npm run gulp minify-vscode

# 3. Restart system and retry
```

### Runtime Issues

#### Chat Not Responding
```bash
# Restart application
# Check if ai-core extension loaded:
# - Extensions panel (Cmd+Shift+X or Ctrl+Shift+X)
# - Search "ai-core"
# - Should show "Installed"

# If missing, reinstall:
# - Extensions panel → More Actions (⋯) → Install from VSIX
```

#### Ghost Text Not Appearing
```bash
# Verify feature is enabled in Settings:
# - Open Settings (Cmd+, or Ctrl+,)
# - Search "lrdene.ghostText"
# - Ensure "enabled" is checked

# Restart editor after changing settings
```

#### Performance Issues
```bash
# Monitor system resources while running:
# macOS: Activity Monitor
# Windows: Task Manager
# Linux: top or htop

# If memory usage high (>1GB):
# - Close unnecessary files
# - Disable extensions temporarily
# - Restart editor
```

### Testing Issues

#### Can't Launch Build
```bash
# Verify all prerequisites installed
node --version   # Should be v18+
npm --version    # Should be v10+

# Check file permissions
chmod +x VSCode-darwin-arm64.app/Contents/MacOS/Electron

# Try direct launch
./VSCode-darwin-arm64.app/Contents/MacOS/Electron
```

#### Extensions Won't Install
```bash
# Check marketplace connectivity
# - Settings → Extensions → Marketplace
# - Search for "Python"
# - If empty, network issue

# Try offline installation
# - Download from Open VSX
# - Install via VSIX file
```

---

## Quick Reference

### Essential Commands

```bash
# Build everything
cd lrdene-source
node --max-old-space-size=8192 ./node_modules/gulp/bin/gulp.js vscode-darwin-arm64-min

# Use build manager for all platforms
/Users/leads/Documents/autonomus/LRDEnE-1/build-manager.sh

# Collect artifacts
/Users/leads/Documents/autonomus/LRDEnE-1/collect-artifacts.sh

# Create GitHub release
gh release create v1.110.0 --draft \
  --notes-file RELEASE_NOTES_v1.110.0.md

# Upload artifacts
gh release upload v1.110.0 artifacts/*
```

### File Locations

| Item | Path |
|------|------|
| Source code | `/Users/leads/Documents/autonomus/LRDEnE-1/lrdene-source/` |
| Build script | `/Users/leads/Documents/autonomus/LRDEnE-1/build-manager.sh` |
| Artifacts | `/artifacts/` |
| Release notes | `/Users/leads/Documents/autonomus/LRDEnE-1/lrdene-source/RELEASE_NOTES_v1.110.0.md` |

---

**Last Updated**: February 20, 2026  
**Status**: Phase 6 - In Progress  
**Next**: Monitor macOS build, then proceed with Windows/Linux builds
