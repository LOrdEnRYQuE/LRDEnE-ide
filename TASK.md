Tasks: LRDEnE — White-Label Code-OSS Editor
Phase 1: Analysis & Requirements
 Read & analyze 
IDEA.md
 for scope and constraints
 Identify legal vs. technical requirements
 Draft initial project plan (
lrdene-setup.md
)
 Enhance plan with full task breakdown
Phase 2: Legal & Licensing Strategy
 Confirm MIT license usage from Code-OSS (not the VS Code binary)
 Draft 
LICENSE
 file for the fork (MIT derivative)
 Trademark audit: ensure no "VSCode" / "Visual Studio" references in product name, docs, or UI
 Proprietary extension inventory: list MS-only extensions to exclude (Pylance, C# Dev Kit, Live Share, etc.)
 Define telemetry policy: strip MS telemetry or redirect to own endpoint
Phase 3: Branding & Identity
 Choose final product name & validate no trademark conflicts
 Design application icons (macOS .icns, Windows .ico, Linux .png)
 Create splash screen / about dialog assets
 Configure 
product.json
 template — all branding fields:
 nameShort, nameLong, applicationName
 dataFolderName (e.g. .lrdene)
 win32AppUserModelId, darwinBundleIdentifier
 extensionsGallery → Open VSX URLs
 reportIssueUrl, licenseUrl, privacyStatementUrl
 webviewContentExternalBaseUrlTemplate
 Remove or replace all MS-specific URLs
Phase 4: Source Code Setup
 Clone microsoft/vscode at a stable tag (v1.109.4)
 Initialize Git repo with clean history (--depth 1 + re-init)
 Create upstream remote for future merges
 Install dependencies (npm install --ignore-scripts + postinstall)
 Verify build succeeds (npm run compile — 0 errors, 3.47 min)
 Setup branch strategy: 
main
 (release), develop (integration), feature/*
Phase 5: Core Modifications
 Apply 
product.json
 branding (Phase 3 output)
 Replace icon assets in resources/ directory (macOS/Linux/Windows)
 Strip Microsoft telemetry endpoints (disabled via enableTelemetry: false)
 Configure Open VSX as extension marketplace
 Remove references to proprietary Microsoft services (Copilot default removed)
 Update 
package.json
 metadata (author, description, repository)
 Verify editor launches from source (fixed crash)
 Update About dialog / Help menu content
Phase 6: Build & Packaging
 Compile from source (npm run compile — 0 errors)
 Build platform targets:
macOS: .dmg / .app bundle
 Windows: NSIS installer or portable .exe
 Linux: .deb, .rpm, AppImage
 Code signing:
 macOS: Developer ID certificate
 Windows: Authenticode certificate
 Test each platform artifact launches correctly
Phase 7: Extension Ecosystem
 Verify Open VSX extension search and install works
 Test popular open-source extensions (ESLint, Prettier, GitLens, etc.)
 Document which MS-proprietary extensions are unavailable and provide alternatives
 (Optional) Setup private extension registry for custom extensions
Phase 8: Upstream Merge Strategy
 Document merge procedure for upstream VS Code releases
 Create automation script or GitHub Action for upstream tracking
 Define merge cadence (e.g. monthly, per stable release)
 Test first upstream merge to validate conflict resolution
Phase 9: Documentation & Distribution
 Write 
README.md
 with project purpose, build instructions, legal notice
 Create 
CONTRIBUTING.md
 Setup release pipeline (GitHub Releases or equivalent)
 Create website / landing page (optional)
Phase 9: Sandbox & Runtime Fixes
 Fix EPERM on extensions sync (VSCODE_SKIP_PRELAUNCH=1)
 Fix Chromium sandbox crash (--no-sandbox)
 Fix EPERM on data directory (--user-data-dir, --extensions-dir)
 Fix TypeScript definition errors (mocha, semver, sinon)
 Fix 
defaultAccount.ts
 crash (mock defaultChatAgent)
Phase 6: Build & Distribution
 Prepare build environment (review existing gulpfiles for LRDEnE configs)
 Build macOS: npm run gulp vscode-darwin-min (.app bundle)
 Build macOS: npm run gulp vscode-darwin-min-dmg (.dmg installer)
 Build Windows: npm run gulp vscode-win32-x64-min (NSIS installer)
 Build Linux: npm run gulp vscode-linux-x64-min-deb (.deb package)
 Build Linux: npm run gulp vscode-linux-x64-min-AppImage (portable)
 Test macOS: mount .dmg, launch app, verify UI, test chat agent
 Test Windows: install, launch, verify extensions, uninstall
 Test Linux: install .deb, test AppImage, verify desktop integration
 Generate checksums for all binaries (SHA256)
 Create artifacts directory with organized platform files
 Update README-LRDEnE.md with download links and per-platform instructions
 Create GitHub Release with binaries and checksums

Phase 7: Final Verification (Phase X)
 Legal compliance audit: zero MS trademarks in shipping product
 Security scan: security_scan.py
 Build verification: all 3 platforms compile and launch
 Extension marketplace: install/uninstall from Open VSX works
 Telemetry check: no data sent to MS endpoints
 Smoke test: open project, edit file, run terminal, install extension