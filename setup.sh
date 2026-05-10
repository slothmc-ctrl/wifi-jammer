#!/bin/bash
set -euo pipefail

# Enhanced WiFi Jammer Setup Script
# Sets up the wifi-jammer command globally

# Colors for better output
RED='\033[1;31m'
GREEN='\033[1;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RESET='\033[0m'

# Usage / help
usage() {
    echo -e "${CYAN}Usage: setup.sh [command]${RESET}"
    echo -e ""
    echo -e "Commands:"
    echo -e "  ${GREEN}install${RESET}     Install wifi-jammer to /usr/local/bin (default)"
    echo -e "  ${GREEN}uninstall${RESET}   Remove wifi-jammer from /usr/local/bin"
    echo -e "  ${GREEN}help${RESET}        Show this help message"
    exit 0
}

# Handle uninstall
if [[ "${1:-install}" == "uninstall" ]]; then
    if [[ -f "/usr/local/bin/wifi-jammer" ]]; then
        if [[ $EUID -eq 0 ]]; then
            rm -f /usr/local/bin/wifi-jammer
        else
            sudo rm -f /usr/local/bin/wifi-jammer
        fi
        echo -e "${GREEN}✓ wifi-jammer uninstalled from /usr/local/bin/${RESET}"
    else
        echo -e "${YELLOW}⚠ wifi-jammer is not installed in /usr/local/bin/${RESET}"
    fi
    exit 0
fi

if [[ "${1:-install}" == "help" ]] || [[ "${1:-install}" == "--help" ]] || [[ "${1:-install}" == "-h" ]]; then
    usage
fi

echo -e "${CYAN}Setting up Enhanced WiFi Jammer...${RESET}"

# Check if running as root (required for /usr/local/bin)
if [[ $EUID -ne 0 ]]; then
    echo -e "${YELLOW}⚠ Not running as root. Will use sudo for installation.${RESET}"
fi

# Check if wifi-jammer file exists
if [[ ! -f "wifi-jammer" ]]; then
    echo -e "${RED}Error: wifi-jammer file not found in current directory!${RESET}"
    echo -e "${YELLOW}Make sure wifi-jammer file is in the same directory as setup.sh${RESET}"
    exit 1
fi

# Make executable
echo -e "${CYAN}[1/4] Making wifi-jammer executable...${RESET}"
chmod +x wifi-jammer

# Check if /usr/local/bin exists
if [[ ! -d "/usr/local/bin" ]]; then
    echo -e "${YELLOW}Creating /usr/local/bin directory...${RESET}"
    if [[ $EUID -eq 0 ]]; then
        mkdir -p /usr/local/bin
    else
        sudo mkdir -p /usr/local/bin
    fi
fi

# Backup existing installation if present
if [[ -f "/usr/local/bin/wifi-jammer" ]]; then
    echo -e "${CYAN}[2/4] Backing up existing installation...${RESET}"
    backup_path="/usr/local/bin/wifi-jammer.bak.$(date +%s)"
    if [[ $EUID -eq 0 ]]; then
        cp /usr/local/bin/wifi-jammer "$backup_path"
    else
        sudo cp /usr/local/bin/wifi-jammer "$backup_path"
    fi
    echo -e "${GREEN}✓ Backed up to ${backup_path}${RESET}"
else
    echo -e "${CYAN}[2/4] No existing installation found.${RESET}"
fi

# Copy to system PATH
echo -e "${CYAN}[3/4] Installing wifi-jammer to /usr/local/bin...${RESET}"
if [[ $EUID -eq 0 ]]; then
    cp wifi-jammer /usr/local/bin/
else
    sudo cp wifi-jammer /usr/local/bin/
fi

# Verify installation
if [[ -f "/usr/local/bin/wifi-jammer" && -x "/usr/local/bin/wifi-jammer" ]]; then
    echo -e "${GREEN}[4/4] Installation successful!${RESET}"
    echo -e "${GREEN}✓ wifi-jammer installed to /usr/local/bin/${RESET}"

    # Check if /usr/local/bin is in PATH
    if [[ ":$PATH:" == *":/usr/local/bin:"* ]]; then
        echo -e "${GREEN}✓ /usr/local/bin is in your PATH${RESET}"
    else
        echo -e "${YELLOW}⚠ /usr/local/bin is not in your PATH${RESET}"
        echo -e "${YELLOW}Add this line to your ~/.bashrc or ~/.zshrc:${RESET}"
        echo -e "${CYAN}export PATH=\"/usr/local/bin:\$PATH\"${RESET}"
    fi

    echo -e "\n${CYAN}Usage:${RESET}"
    echo -e "  ${GREEN}wifi-jammer${RESET}         - Run the enhanced WiFi jammer"
    echo -e "  ${GREEN}sudo wifi-jammer${RESET}    - Run with root privileges (recommended)"
    echo -e "  ${GREEN}wifi-jammer -h${RESET}      - Show help"

    echo -e "\n${CYAN}Uninstall:${RESET}"
    echo -e "  ${GREEN}bash setup.sh uninstall${RESET}"

    echo -e "\n${YELLOW}Note: Root privileges are required for monitor mode operations.${RESET}"
    echo -e "${GREEN}Setup complete!${RESET}"

else
    echo -e "${RED}Installation failed!${RESET}"
    echo -e "${YELLOW}Try running: sudo bash setup.sh${RESET}"
    exit 1
fi
