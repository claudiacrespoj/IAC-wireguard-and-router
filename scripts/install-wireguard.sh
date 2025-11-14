#!/bin/bash
# WireGuard Installation Script for Debian/Ubuntu
# Run with: sudo bash install-wireguard.sh

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== WireGuard Installation Script ===${NC}"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}Please run as root (use sudo)${NC}"
    exit 1
fi

# Detect OS
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
    VER=$VERSION_ID
else
    echo -e "${RED}Cannot detect OS version${NC}"
    exit 1
fi

echo -e "${YELLOW}Detected OS: $OS $VER${NC}"
echo ""

# Update package lists
echo -e "${GREEN}Updating package lists...${NC}"
apt-get update

# Install WireGuard
echo -e "${GREEN}Installing WireGuard...${NC}"
apt-get install -y wireguard wireguard-tools

# Install additional useful tools
echo -e "${GREEN}Installing additional tools...${NC}"
apt-get install -y iptables resolvconf qrencode

# Enable IP forwarding
echo -e "${GREEN}Configuring IP forwarding...${NC}"
cat > /etc/sysctl.d/99-wireguard.conf << EOF
# WireGuard server settings
net.ipv4.ip_forward = 1
net.ipv6.conf.all.forwarding = 1
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.default.send_redirects = 0
EOF

# Apply sysctl changes
sysctl -p /etc/sysctl.d/99-wireguard.conf

# Create WireGuard directory with proper permissions
echo -e "${GREEN}Setting up WireGuard directory...${NC}"
mkdir -p /etc/wireguard
chmod 700 /etc/wireguard

echo ""
echo -e "${GREEN}=== Installation Complete! ===${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Generate keys: ./generate-keys.sh"
echo "2. Create configuration: /etc/wireguard/wg0.conf"
echo "3. Start WireGuard: systemctl start wg-quick@wg0"
echo "4. Enable on boot: systemctl enable wg-quick@wg0"
echo ""
echo -e "${YELLOW}Verify installation:${NC}"
echo "wg --version"
echo ""
