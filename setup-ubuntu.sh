#!/bin/bash

# ============================================================================
# Ubuntu/Linux Setup Script for Security Testing Tools
# ============================================================================
# This script installs all dependencies required for security-test.sh
# Usage: chmod +x setup-ubuntu.sh && sudo ./setup-ubuntu.sh
# ============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Security Testing Tools - Ubuntu Setup${NC}"
echo -e "${BLUE}========================================${NC}"

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}ERROR: This script must be run as root${NC}"
    echo -e "${YELLOW}Usage: sudo ./setup-ubuntu.sh${NC}"
    exit 1
fi

# Detect Ubuntu version
echo -e "${BLUE}Detecting Ubuntu version...${NC}"
. /etc/lsb-release
echo -e "${GREEN}Detected: $DISTRIB_DESCRIPTION${NC}"

# Update package manager
echo -e "${BLUE}Updating package manager...${NC}"
apt-get update -y

# Core packages to install
PACKAGES=(
    "nmap"
    "net-tools"
    "iputils-ping"
    "iproute2"
    "curl"
    "wget"
    "dnsutils"
    "traceroute"
    "whois"
    "openssl"
    "ufw"
    "netcat-openbsd"
    "openssh-client"
    "procps"
    "sudo"
    "python3"
    "python3-pip"
    "python3-dev"
    "git"
    "hashcat"
    "john"
    "sqlmap"
    "gobuster"
    "hydra"
    "nikto"
    "wget"
    "curl"
    "build-essential"
)

# Optional packages (will continue if installation fails)
OPTIONAL_PACKAGES=(
    "nmap-doc"
    "tcpdump"
    "telnet"
    "metasploit-framework"
    "wpscan"
    "dirb"
    "enum4linux"
    "exploitdb"
)

echo -e "${BLUE}Installing core packages...${NC}"
for package in "${PACKAGES[@]}"; do
    if dpkg -l | grep -q "^ii  $package"; then
        echo -e "${GREEN}✓ $package already installed${NC}"
    else
        echo -e "${YELLOW}Installing $package...${NC}"
        apt-get install -y "$package" || echo -e "${RED}Warning: Failed to install $package${NC}"
    fi
done

echo -e "${BLUE}Installing optional packages...${NC}"
for package in "${OPTIONAL_PACKAGES[@]}"; do
    if ! dpkg -l | grep -q "^ii  $package"; then
        apt-get install -y "$package" || echo -e "${YELLOW}Note: $package not available or installation failed${NC}"
    else
        echo -e "${GREEN}✓ $package already installed${NC}"
    fi
done

# Verify critical tools
echo -e "${BLUE}Verifying critical tools...${NC}"

if command -v nmap &> /dev/null; then
    NMAP_VERSION=$(nmap --version | head -1)
    echo -e "${GREEN}✓ Nmap: $NMAP_VERSION${NC}"
else
    echo -e "${RED}✗ Nmap not found${NC}"
    exit 1
fi

if command -v ip &> /dev/null; then
    echo -e "${GREEN}✓ ip command available${NC}"
else
    echo -e "${RED}✗ ip command not found${NC}"
fi

if command -v systemctl &> /dev/null; then
    echo -e "${GREEN}✓ systemctl available${NC}"
else
    echo -e "${YELLOW}⚠ systemctl not available (older system?)${NC}"
fi

# Create necessary directories
echo -e "${BLUE}Creating necessary directories...${NC}"
mkdir -p ~/security-tests
mkdir -p /var/log/security-tests

# Check sudo access
if sudo -n true 2>/dev/null; then
    echo -e "${GREEN}✓ sudo configured for passwordless access${NC}"
else
    echo -e "${YELLOW}⚠ sudo may require password during script execution${NC}"
fi

echo -e "${BLUE}========================================${NC}"
echo -e "${GREEN}Setup Complete!${NC}"
echo -e "${BLUE}========================================${NC}"

echo -e "\n${YELLOW}Next steps:${NC}"
echo -e "1. Make the security script executable:"
echo -e "   ${BLUE}chmod +x security-test.sh${NC}"
echo -e "\n2. Run the security tests (basic):"
echo -e "   ${BLUE}sudo ./security-test.sh${NC}"
echo -e "\n3. For specific target:"
echo -e "   ${BLUE}sudo ./security-test.sh \"192.168.1.0/24\"${NC}"
echo -e "\n4. For full aggressive scan with exploits:"
echo -e "   ${BLUE}sudo ./security-test.sh \"192.168.1.0/24\" --full${NC}"
echo -e "\n5. For exploit testing only:"
echo -e "   ${BLUE}sudo ./security-test.sh \"192.168.1.100\" --exploit${NC}"

echo -e "\n${YELLOW}Available Tools Installed:${NC}"
echo -e "- Nmap (network scanning)"
echo -e "- SQLmap (SQL injection testing)"
echo -e "- Hydra (credential brute-forcing)"
echo -e "- John the Ripper (password cracking)"
echo -e "- Hashcat (GPU password cracking)"
echo -e "- Nikto (web server scanning)"
echo -e "- Gobuster (directory/subdomain enumeration)"
echo -e "- Python3 (custom exploit development)"

echo -e "\n${YELLOW}Important:${NC}"
echo -e "- Ensure you have written authorization before running security tests"
echo -e "- Results will be saved in: ${BLUE}$HOME/security-tests${NC}"
echo -e "- Refer to README.md for detailed documentation"
