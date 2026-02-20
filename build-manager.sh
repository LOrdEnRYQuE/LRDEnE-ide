#!/bin/bash
# Phase 6 Build Manager - Queues platform builds sequentially with monitoring

set -e

PROJECT_DIR="/Users/leads/Documents/autonomus/LRDEnE-1"
SOURCE_DIR="$PROJECT_DIR/lrdene-source"
ARTIFACTS_DIR="$PROJECT_DIR/artifacts"
BUILD_LOG_DIR="$PROJECT_DIR/build-logs"
RESULTS_DIR="$PROJECT_DIR/build-results"

# Create directories
mkdir -p "$ARTIFACTS_DIR" "$BUILD_LOG_DIR" "$RESULTS_DIR"

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║     LRDEnE Phase 6 Build Manager - Platform Build Queue        ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo "Project Directory: $SOURCE_DIR"
echo "Artifacts Output: $ARTIFACTS_DIR"
echo "Build Logs: $BUILD_LOG_DIR"
echo ""

# Function to wait for a process
wait_for_process() {
    local process_name="$1"
    local log_file="$2"
    local max_wait_hours=3
    local max_wait_seconds=$((max_wait_hours * 3600))
    local start_time=$(date +%s)
    
    echo -e "${YELLOW}⏳ Waiting for $process_name to complete...${NC}"
    echo "   (Maximum wait: ${max_wait_hours} hours)"
    
    while true; do
        local current_time=$(date +%s)
        local elapsed=$((current_time - start_time))
        local elapsed_minutes=$((elapsed / 60))
        
        if ! pgrep -f "gulp.*$process_name" > /dev/null 2>&1; then
            # Process finished
            local exit_code=$?
            
            if [ $exit_code -eq 0 ] || tail -5 "$log_file" | grep -q "Finished\|done"; then
                echo -e "${GREEN}✅ $process_name completed after ${elapsed_minutes} minutes${NC}"
                return 0
            else
                echo -e "${RED}❌ $process_name failed${NC}"
                echo "Last 10 lines of log:"
                tail -10 "$log_file" | sed 's/^/  /'
                return 1
            fi
        fi
        
        # Check timeout
        if [ $elapsed -gt $max_wait_seconds ]; then
            echo -e "${RED}❌ $process_name timeout after ${max_wait_hours} hours${NC}"
            return 1
        fi
        
        # Show progress every 2 minutes
        if [ $((elapsed_minutes % 2)) -eq 0 ]; then
            local last_output=$(tail -1 "$log_file" 2>/dev/null | sed 's/^/  /')
            echo "   [$elapsed_minutes min] $last_output"
        fi
        
        sleep 30
    done
}

# Build tasks
declare -a BUILDS=(
    "vscode-darwin-arm64-min|macos-arm64|macOS (arm64)"
    "vscode-win32-x64-system-setup|windows-x64|Windows (x64)"
    "vscode-linux-x64-build-deb|linux-deb|Linux (.deb)"
    "vscode-linux-x64-build-appimage|linux-appimage|Linux (AppImage)"
)

echo ""
echo -e "${BLUE}Build Queue:${NC}"
for i in "${!BUILDS[@]}"; do
    IFS='|' read -r gulp_task log_name display_name <<< "${BUILDS[$i]}"
    echo "  $((i+1)). $display_name"
done
echo ""

# Check if macOS build is already running
if pgrep -f "gulp.*darwin-arm64-min" > /dev/null 2>&1; then
    echo -e "${YELLOW}ℹ️  macOS build already running in background${NC}"
    echo "   Monitor progress with: tail -f /tmp/macos-arm64-build.log"
    echo ""
    
    # Skip macOS build from queue
    BUILDS=("${BUILDS[@]:1}")
    echo -e "${BLUE}Remaining Build Queue:${NC}"
    for i in "${!BUILDS[@]}"; do
        IFS='|' read -r gulp_task log_name display_name <<< "${BUILDS[$i]}"
        echo "  $((i+1)). $display_name"
    done
    echo ""
fi

# Execute builds sequentially
for build_config in "${BUILDS[@]}"; do
    IFS='|' read -r gulp_task log_name display_name <<< "$build_config"
    
    echo -e "${BLUE}────────────────────────────────────────────────────────────────${NC}"
    echo -e "${BLUE}Starting: $display_name${NC}"
    echo "Command: npm run gulp -- $gulp_task"
    echo "Log: $BUILD_LOG_DIR/${log_name}-build.log"
    echo "Start time: $(date '+%Y-%m-%d %H:%M:%S')"
    echo -e "${BLUE}────────────────────────────────────────────────────────────────${NC}"
    echo ""
    
    local start_time=$(date +%s)
    
    cd "$SOURCE_DIR"
    npm run gulp -- "$gulp_task" 2>&1 | tee "$BUILD_LOG_DIR/${log_name}-build.log" &
    local build_pid=$!
    
    # Wait for build
    if wait_for_process "$gulp_task" "$BUILD_LOG_DIR/${log_name}-build.log"; then
        local end_time=$(date +%s)
        local duration=$((end_time - start_time))
        local duration_minutes=$((duration / 60))
        
        echo -e "${GREEN}✓ $display_name completed in ${duration_minutes} minutes${NC}"
        echo "  End time: $(date '+%Y-%m-%d %H:%M:%S')"
        echo ""
        
        # Record result
        echo "$display_name: SUCCESS (${duration_minutes} min)" >> "$RESULTS_DIR/build-summary.txt"
    else
        echo -e "${RED}✗ $display_name failed${NC}"
        echo ""
        
        # Record result
        echo "$display_name: FAILED" >> "$RESULTS_DIR/build-summary.txt"
        
        # Ask to continue or abort
        read -p "Continue with next build? (y/n) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo "Build queue stopped."
            exit 1
        fi
    fi
done

echo ""
echo -e "${GREEN}════════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}All builds completed!${NC}"
echo -e "${GREEN}════════════════════════════════════════════════════════════════${NC}"
echo ""

# Summary
echo "Build Summary:"
cat "$RESULTS_DIR/build-summary.txt"
echo ""

echo "Next Steps:"
echo "1. Verify artifacts were created in $ARTIFACTS_DIR"
echo "2. Run test suite for each platform"
echo "3. Generate checksums"
echo "4. Update documentation"
echo "5. Create GitHub Release"
echo ""

echo "📊 Detailed Logs:"
ls -lh "$BUILD_LOG_DIR"/*.log
