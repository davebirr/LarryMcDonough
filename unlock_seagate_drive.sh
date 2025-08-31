#!/bin/bash

# Seagate Drive Unlock Script for Linux/macOS
# This script uses Seagate's sed_cli tool to unlock Self-Encrypting Drives (SEDs)

# Configuration
SED_CLI_PATH="sed_cli"  # Adjust path if sed_cli is not in PATH
LOG_FILE="seagate_unlock.log"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Function to write log entries
write_log() {
    local message="$1"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] $message" | tee -a "$LOG_FILE"
}

# Function to show help
show_help() {
    echo "Seagate Drive Unlock Script"
    echo ""
    echo "Usage:"
    echo "    $0 [options]"
    echo ""
    echo "Options:"
    echo "    -d, --drive PATH     Physical drive path (e.g., /dev/sdb)"
    echo "    -p, --password PASS  Drive unlock password"
    echo "    -i, --interactive    Run in interactive mode"
    echo "    -l, --list          List available drives"
    echo "    -h, --help          Show this help message"
    echo ""
    echo "Examples:"
    echo "    $0 -d /dev/sdb -p MyPassword123"
    echo "    $0 --interactive"
    echo "    $0 --list"
}

# Function to check if sed_cli is available
test_sed_cli_available() {
    if command -v "$SED_CLI_PATH" >/dev/null 2>&1; then
        return 0
    else
        echo -e "${RED}ERROR: sed_cli not found or not accessible.${NC}"
        echo -e "${YELLOW}Please ensure Seagate's TCGstoreAPI tools are installed and sed_cli is in your PATH.${NC}"
        return 1
    fi
}

# Function to get Seagate drives
get_seagate_drives() {
    write_log "Scanning for Seagate drives..."
    "$SED_CLI_PATH" --scan 2>/dev/null
}

# Function to show available drives
show_available_drives() {
    echo -e "${CYAN}Scanning for Seagate Self-Encrypting Drives...${NC}"
    local drives=$(get_seagate_drives)
    
    if [ -n "$drives" ]; then
        echo -e "${GREEN}Available Seagate drives:${NC}"
        echo "$drives" | while read -r line; do
            echo "  $line"
        done
    else
        echo -e "${YELLOW}No Seagate drives found or unable to scan.${NC}"
    fi
}

# Function to unlock drive
unlock_drive() {
    local drive="$1"
    local password="$2"
    
    write_log "Attempting to unlock drive: $drive"
    
    local result
    result=$("$SED_CLI_PATH" --device "$drive" --unlock --password "$password" 2>&1)
    local exit_code=$?
    
    if [ $exit_code -eq 0 ]; then
        write_log "SUCCESS: Drive $drive unlocked successfully"
        echo -e "${GREEN}Drive unlocked successfully!${NC}"
        return 0
    else
        write_log "ERROR: Failed to unlock drive. Exit code: $exit_code"
        write_log "Output: $result"
        echo -e "${RED}Failed to unlock drive. Check the password and try again.${NC}"
        return 1
    fi
}

# Function to get drive status
get_drive_status() {
    local drive="$1"
    local status
    status=$("$SED_CLI_PATH" --device "$drive" --query 2>&1)
    write_log "Drive status for $drive: $status"
    echo "$status"
}

# Function to run interactive mode
run_interactive() {
    echo -e "${CYAN}=== Interactive Seagate Drive Unlock ===${NC}"
    
    # Show available drives
    show_available_drives
    
    # Get drive path from user
    echo ""
    read -p "Enter the drive path (e.g., /dev/sdb): " drive_path
    while [ -z "$drive_path" ]; do
        read -p "Drive path cannot be empty. Please enter the drive path: " drive_path
    done
    
    # Get password from user (hidden input)
    echo -n "Enter the drive password: "
    read -s password
    echo ""
    
    # Perform unlock
    perform_unlock "$drive_path" "$password"
}

# Function to perform the unlock operation
perform_unlock() {
    local drive_path="$1"
    local password="$2"
    
    # Check drive status before unlocking
    echo -e "${YELLOW}Checking drive status...${NC}"
    get_drive_status "$drive_path"
    
    # Attempt to unlock the drive
    if unlock_drive "$drive_path" "$password"; then
        # Verify the unlock was successful
        echo -e "${YELLOW}Verifying unlock status...${NC}"
        sleep 2
        get_drive_status "$drive_path"
        
        echo -e "${GREEN}Drive is now accessible. You can use the drive normally.${NC}"
    else
        echo -e "${RED}Unlock failed. Please check:${NC}"
        echo -e "${YELLOW}1. The drive path is correct${NC}"
        echo -e "${YELLOW}2. The password is correct${NC}"
        echo -e "${YELLOW}3. The drive is properly connected${NC}"
        echo -e "${YELLOW}4. You have appropriate privileges${NC}"
    fi
}

# Main script execution
main() {
    local drive_path=""
    local password=""
    local interactive=false
    local list_drives=false
    
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -d|--drive)
                drive_path="$2"
                shift 2
                ;;
            -p|--password)
                password="$2"
                shift 2
                ;;
            -i|--interactive)
                interactive=true
                shift
                ;;
            -l|--list)
                list_drives=true
                shift
                ;;
            -h|--help)
                show_help
                exit 0
                ;;
            *)
                echo "Unknown option: $1"
                show_help
                exit 1
                ;;
        esac
    done
    
    # Check if sed_cli is available
    if ! test_sed_cli_available; then
        exit 1
    fi
    
    write_log "=== Seagate Drive Unlock Script Started ==="
    
    # Handle different modes
    if [ "$list_drives" = true ]; then
        show_available_drives
        exit 0
    fi
    
    if [ "$interactive" = true ]; then
        run_interactive
    else
        if [ -z "$drive_path" ] || [ -z "$password" ]; then
            echo -e "${RED}ERROR: Drive path and password are required.${NC}"
            show_help
            exit 1
        fi
        
        perform_unlock "$drive_path" "$password"
    fi
    
    write_log "=== Script execution completed ==="
}

# Run main function with all arguments
main "$@"
