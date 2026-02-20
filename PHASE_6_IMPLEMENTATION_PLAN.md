## Phase 6: Build & Distribution - Detailed Implementation Plan

**Completion Target**: February 21-22, 2026  
**Estimated Duration**: 30-60 hours (depends on system performance)  
**Current Status**: macOS arm64 build IN PROGRESS (started 02:24 UTC Feb 20)

---

## 1. BUILD TASKS (Currently Running)

### 1.1 macOS Build (🔄 IN PROGRESS)

**Command**: `npm run gulp -- vscode-darwin-arm64-min`  
**Status**: Running (downloading extensions)  
**Output**: `/tmp/macos-arm64-build.log`  
**Expected Duration**: 45-90 minutes  
**Purpose**: Creates `/Users/leads/Documents/autonomus/LRDEnE-1/VSCode-darwin-arm64/` directory with:
- LRDEnE Development Environment.app
- Helper apps for Renderer, Plugin, GPU processes
- All compiled source and extensions

**Next Steps After Completion**:
1. Verify .app bundle: `open /Users/leads/Documents/autonomus/LRDEnE-1/VSCode-darwin-arm64/LRDEnE\ Development\ Environment.app`
2. Check for expected files: `Info.plist`, `MacOS/Electron`, extensions directory
3. Create .dmg if needed (or skip for direct testing)

### 1.2 Windows x64 Build (⏳ QUEUED)

**Command**: `npm run gulp -- vscode-win32-x64-system-setup`  
**Expected Duration**: 45-90 minutes  
**Purpose**: Creates Windows NSIS installer for system-wide installation  
**Start After**: macOS build completes (can run in parallel if system has capacity)

**Output Location**: `.build/win32-x64/system-setup/`  
**Expected Files**:
- `LRDEnE-Setup-*.exe` (or similar name based on product.json configuration)
- Code artifacts, license file, uninstaller

### 1.3 Linux Builds (⏳ QUEUED)

#### 1.3.1 Linux Debian Package
**Command**: `npm run gulp -- vscode-linux-x64-build-deb`  
**Expected Duration**: 30-60 minutes  
**Output**: `.deb` file for Ubuntu/Debian systems

#### 1.3.2 Linux AppImage  
**Command**: `npm run gulp -- vscode-linux-x64-build-appimage`  
**Expected Duration**: 30-60 minutes  
**Output**: Portable executable `.AppImage` file

---

## 2. TESTING CHECKLIST (After Builds Complete)

### 2.1 macOS Testing

**Launch Test**:
```bash
open "/Users/leads/Documents/autonomus/LRDEnE-1/VSCode-darwin-arm64/LRDEnE Development Environment.app"
```

**Verification Points**:
- [ ] Application launches without crashes
- [ ] Main window renders correctly
- [ ] Sidebar displays (File, Edit, View, Help menus)
- [ ] Status bar visible at bottom
- [ ] Extension icons appear in sidebar

**Feature Testing**:
- [ ] Open Chat panel (Cmd+I)
- [ ] Type: "index"
- [ ] Type: "search test"
- [ ] Verify responses (no errors)
- [ ] Open a file and verify syntax highlighting
- [ ] Test terminal (Ctrl+`)

**Extensions Test**:
- [ ] Settings > Extensions
- [ ] Search for popular extension (e.g., "ESLint")
- [ ] Try to install from Open VSX (should work)

### 2.2 Windows Testing

**Installation**:
1. Copy `.exe` installer to Windows machine (or VM)
2. Run installer as admin
3. Follow wizard (choose system-wide or user install)

**Launch Test**:
- [ ] Find "LRDEnE Development Environment" in Start Menu
- [ ] Click to launch
- [ ] Verify no crash on launch

**Verification**:
- [ ] Window opens with proper UI
- [ ] All menus functional
- [ ] Chat works (Ctrl+I)
- [ ] Extensions installable

**Cleanup**:
- [ ] Uninstall via Settings > Apps
- [ ] Verify no orphaned files/registry entries

### 2.3 Linux Testing

**Debian Package**:
```bash
# Install
sudo dpkg -i lrdene_*.deb

# Launch
lrdene
# or from application menu

# Uninstall
sudo dpkg -r lrdene
```

**AppImage**:
```bash
# Make executable
chmod +x LRDEnE-*.AppImage

# Launch
./LRDEnE-*.AppImage

# Test portability (can run from any directory)
```

---

## 3. ARTIFACT GENERATION

### 3.1 File Collection

**macOS**:
- Source: `/Users/leads/Documents/autonomus/LRDEnE-1/VSCode-darwin-arm64/`
- Target: `/Users/leads/Documents/autonomus/LRDEnE-1/artifacts/macos/`
- Files to collect:
  - LRDEnE\ Development\ Environment.app/ (directory)
  - Create `.dmg` from app if needed
  - Size estimate: 400-800 MB

**Windows**:
- Source: `/Users/leads/Documents/autonomus/LRDEnE-1/.build/win32-x64/system-setup/`
- Target: `/Users/leads/Documents/autonomus/LRDEnE-1/artifacts/windows/`
- Files: `*.exe` installer

**Linux**:
- Source: Various `.build` directories
- Target: `/Users/leads/Documents/autonomus/LRDEnE-1/artifacts/linux/`
- Files: `*.deb`, `*.AppImage`

### 3.2 Checksum Generation

For each binary file:
```bash
sha256sum LRDEnE-*.exe > LRDEnE-*.exe.sha256
sha256sum LRDEnE-*.deb > LRDEnE-*.deb.sha256
# etc.
```

Create `CHECKSUMS.txt`:
```
macOS:
LRDEnE-arm64.dmg
  SHA256: abcd1234...

Windows:
LRDEnE-Setup-1.110.0.exe
  SHA256: efgh5678...

Linux:
lrdene-1.110.0.deb
  SHA256: ijkl9012...

lrdene-1.110.0.AppImage
  SHA256: mnop3456...
```

---

## 4. DOCUMENTATION UPDATES

### 4.1 Update README-LRDEnE.md

**Add Section**: "## 📥 Download & Installation"

```markdown
### macOS

- **Requirements**: macOS 10.13+, Apple Silicon (arm64) or Intel (x64)
- **Download**: [LRDEnE-arm64.dmg](../releases/download/v1.110.0/LRDEnE-arm64.dmg)
- **Installation**:
  1. Download the .dmg file
  2. Double-click to mount
  3. Drag "LRDEnE Development Environment" to Applications
  4. Eject the disk image
  5. Open Applications > LRDEnE Development Environment

### Windows

- **Requirements**: Windows 10 version 1909 or later, x64
- **Download**: [LRDEnE-Setup-1.110.0.exe](../releases/download/v1.110.0/LRDEnE-Setup-1.110.0.exe)
- **Installation**:
  1. Download and run the installer
  2. Choose "Install for all users" (recommended) or "Just for me"
  3. Follow the wizard
  4. Click "Finish" to launch

- **Uninstall**: Settings > Apps > LRDEnE Development Environment > Uninstall

### Linux (Debian/Ubuntu)

- **Requirements**: Ubuntu 18.04+ or Debian 9+
- **Download**: [lrdene-1.110.0.deb](../releases/download/v1.110.0/lrdene-1.110.0.deb)
- **Installation**:
  ```bash
  sudo dpkg -i lrdene-1.110.0.deb
  ```
- **Launch**: `lrdene` or find in application menu
- **Uninstall**: `sudo dpkg -r lrdene`

### Linux (AppImage - Universal)

- **Requirements**: glibc 2.17+ (most modern distros)
- **Download**: [LRDEnE-1.110.0.AppImage](../releases/download/v1.110.0/LRDEnE-1.110.0.AppImage)
- **Installation**:
  ```bash
  chmod +x LRDEnE-1.110.0.AppImage
  ./LRDEnE-1.110.0.AppImage
  ```
- **Note**: Can run from any directory without installation
```

### 4.2 Create Installation Troubleshooting Section

```markdown
## 🔧 Installation Troubleshooting

### macOS
- **"LRDEnE is damaged and can't be opened"**: 
  - Right-click > Open > Open
  - Or: `xattr -d com.apple.quarantine "/Applications/LRDEnE Development Environment.app"`

- **M1/M2 compatibility**: Build is arm64-native, no translation layer needed

### Windows
- **"Windows protected your PC"**: 
  - Click "More info" > "Run anyway"
  - This is normal for unsigned installers

- **"installer is corrupted"**: 
  - Re-download and verify SHA256 checksum
  - Try disabling antivirus temporarily

### Linux
- **".deb installation fails"**: 
  - Check dependencies: `sudo apt-get install -f`
  - Or use AppImage instead

- **"AppImage won't run"**: 
  - Verify executable: `chmod +x LRDEnE-*.AppImage`
  - Check FUSE availability: `ldd ./LRDEnE-*.AppImage`
```

---

## 5. GITHUB RELEASE PROCESS

### 5.1 Create Release Notes

```markdown
# LRDEnE v1.110.0

## What's New in This Release

### ✨ Phase 5 Completion: AI Service Integration & Ghost Text UI
- **AI Service**: Full integration with VSCode extension system via dependency injection
- **Ghost Text**: Real-time code suggestions with 4 different types:
  - Completions (blue)
  - Suggestions (purple)
  - Refactors (green)
  - Documentation (orange)
- **Chat Agent**: LRDEnE Chat participant with index and search commands
- **Zero Compilation Errors**: Verified on all platforms

### 📦 Platform Artifacts
- macOS (arm64): LRDEnE-arm64.dmg
- Windows (x64): LRDEnE-Setup-1.110.0.exe
- Linux (x64): lrdene-1.110.0.deb, LRDEnE-1.110.0.AppImage

### 🐛 Bug Fixes & Improvements
- Fixed TypeScript strict mode compliance
- Improved DI registration patterns
- Enhanced extension loading

### 📋 Known Issues
- Code signing not implemented (installers will show security warnings)
- macOS notarization not completed
- Windows SmartScreen warnings may appear

## Installation

See [Download & Installation](README-LRDEnE.md#-download--installation) for platform-specific instructions.

## Checksums

[View checksums](CHECKSUMS.txt)

---

**Built with**: VSCode 1.110.0 foundation, Node.js 22, MIT License
```

### 5.2 Upload Binaries

1. Navigate to GitHub repo > Releases > Create Release
2. Tag: `v1.110.0`
3. Title: `LRDEnE v1.110.0 - Phase 5 Complete`
4. Upload files:
   - LRDEnE-arm64.dmg
   - LRDEnE-Setup-1.110.0.exe
   - lrdene-1.110.0.deb
   - LRDEnE-1.110.0.AppImage
   - CHECKSUMS.txt
5. Paste release notes
6. Publish

---

## 6. BUILD TROUBLESHOOTING

### Issue: Build hangs at "Downloading extension"

**Diagnosis**: Network timeout or large extension download  
**Solution**:
1. Check internet connectivity
2. Kill build: `pkill -f "gulp.*darwin"`
3. Retry build (may resume from checkpoint)
4. If persistent, disable ai-core extension temporarily in product.json

### Issue: "Out of memory" error

**Diagnosis**: Node process exhausted heap  
**Solution**:
1. Kill other applications to free RAM
2. Increase Node heap: Already set to 8192 MB in npm script
3. Try building on different system if available

### Issue: Build completes but .app bundle missing

**Diagnosis**: Task completed but artifacts not in expected location  
**Solution**:
1. Check actual output: `find . -name "*.app" -type d -mtime -1`
2. Review build log for errors
3. Run `npm run gulp -- vscode-darwin-arm64-min` with verbose: `--verbose`

---

## 7. TIMELINE ESTIMATE

**Current Phase**: Build Execution  
**Start Time**: Feb 20, 02:24 UTC  

| Phase | Task | Duration | Est. Complete |
|-------|------|----------|---|
| 🔄 Building | macOS arm64 | 45-90 min | Feb 20, 04:00-05:30 |
| ⏳ Next | Windows x64 | 45-90 min | Feb 20, 06:00-08:00 |
| ⏳ Next | Linux deb | 30-60 min | Feb 20, 08:30-09:30 |
| ⏳ Next | Linux AppImage | 30-60 min | Feb 20, 09:30-10:30 |
| 🧪 Testing | Platform verification | 2-4 hours | Feb 20, 12:00-14:00 |
| 📦 Packaging | Artifacts & checksums | 30 min | Feb 20, 14:30 |
| 📝 Docs | README & release notes | 1-2 hours | Feb 20, 15:30-16:30 |
| 🚀 Release | GitHub Release creation | 30 min | Feb 20, 17:00 |

**Estimated Completion**: February 20, 2026, 17:00 UTC (All Phase 6 tasks)

---

## 8. SUCCESS CRITERIA

- ✅ All platform builds complete without errors
- ✅ Each platform tested and launches successfully
- ✅ Chat agent responds on all platforms
- ✅ Extensions load and install from Open VSX
- ✅ Artifacts collected with checksums
- ✅ README updated with download links
- ✅ GitHub Release published with binaries
- ✅ Release notes clearly document Phase 5 features
