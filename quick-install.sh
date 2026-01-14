#!/bin/bash

# ============================================================================
# One-Line Ubuntu Installation & Setup
# ============================================================================
# Fastest way to get started. Run this single command:
# curl -O https://raw.githubusercontent.com/user/repo/raw/quick-install.sh && chmod +x quick-install.sh && sudo ./quick-install.sh
# 
# Or copy and paste this for local installation:
# bash -c "$(curl -fsSL https://example.com/quick-install.sh)"
# ============================================================================

echo "╔════════════════════════════════════════════════════════╗"
echo "║   Security Testing Tools - Quick Installation         ║"
echo "╚════════════════════════════════════════════════════════╝"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Check if root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}This script must be run as root${NC}"
    echo -e "${YELLOW}Try: sudo bash quick-install.sh${NC}"
    exit 1
fi

echo -e "${BLUE}Step 1: Updating package manager...${NC}"
apt-get update -y > /dev/null 2>&1

echo -e "${BLUE}Step 2: Installing essential tools...${NC}"
apt-get install -y \
    nmap \
    net-tools \
    iputils-ping \
    iproute2 \
    curl \
    wget \
    dnsutils > /dev/null 2>&1

echo -e "${BLUE}Step 3: Verifying installation...${NC}"
if command -v nmap &> /dev/null; then
    echo -e "${GREEN}✓ Installation successful!${NC}"
    nmap --version
else
    echo -e "${RED}✗ Installation failed${NC}"
    exit 1
fi

echo -e "\n${YELLOW}═══════════════════════════════════════════════${NC}"
echo -e "${GREEN}Ready to use!${NC}"
echo -e "${YELLOW}═══════════════════════════════════════════════${NC}\n"

echo -e "Run the security test:"
echo -e "  ${BLUE}sudo ./security-test.sh${NC}\n"

echo -e "Or with specific network:"
echo -e "  ${BLUE}sudo ./security-test.sh \"192.168.1.0/24\"${NC}\n"

echo -e "For full scan (slower, more detailed):"
echo -e "  ${BLUE}sudo ./security-test.sh \"192.168.1.0/24\" --full${NC}\n"

echo -e "${YELLOW}Results saved to: ${BLUE}~/security-tests/${NC}"
