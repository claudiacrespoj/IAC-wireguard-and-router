#!/bin/bash
# WireGuard Key Generation Script
# Generates public/private key pairs for WireGuard

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== WireGuard Key Generation ===${NC}"
echo ""

# Function to generate a key pair
generate_keypair() {
    local name=$1
    local private_key=$(wg genkey)
    local public_key=$(echo "$private_key" | wg pubkey)

    echo -e "${YELLOW}Keys for: $name${NC}"
    echo -e "${CYAN}Private Key:${NC} $private_key"
    echo -e "${CYAN}Public Key:${NC}  $public_key"
    echo ""

    # Optionally save to files
    read -p "Save keys to files? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        mkdir -p ./keys
        echo "$private_key" > "./keys/${name}_private.key"
        echo "$public_key" > "./keys/${name}_public.key"
        chmod 600 "./keys/${name}_private.key"
        chmod 644 "./keys/${name}_public.key"
        echo -e "${GREEN}Keys saved to ./keys/${name}_*.key${NC}"
        echo ""
    fi
}

# Generate preshared key (optional, for additional security)
generate_preshared_key() {
    local psk=$(wg genpsk)
    echo -e "${YELLOW}Preshared Key (optional - for extra security):${NC}"
    echo -e "${CYAN}PSK:${NC} $psk"
    echo ""

    read -p "Save preshared key to file? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        mkdir -p ./keys
        echo "$psk" > "./keys/preshared.key"
        chmod 600 "./keys/preshared.key"
        echo -e "${GREEN}Preshared key saved to ./keys/preshared.key${NC}"
        echo ""
    fi
}

# Check if wg is installed
if ! command -v wg &> /dev/null; then
    echo "WireGuard tools not found. Please install WireGuard first."
    echo "Run: sudo apt-get install wireguard-tools"
    exit 1
fi

# Main menu
echo "What would you like to generate?"
echo "1) Home Server keys"
echo "2) Travel Router keys"
echo "3) Both (recommended)"
echo "4) Additional peer keys"
echo "5) Preshared key (optional)"
echo ""
read -p "Enter choice [1-5]: " choice

case $choice in
    1)
        generate_keypair "home-server"
        ;;
    2)
        generate_keypair "travel-router"
        ;;
    3)
        generate_keypair "home-server"
        generate_keypair "travel-router"
        ;;
    4)
        read -p "Enter peer name: " peer_name
        generate_keypair "$peer_name"
        ;;
    5)
        generate_preshared_key
        ;;
    *)
        echo "Invalid choice"
        exit 1
        ;;
esac

echo -e "${GREEN}=== Key Generation Complete ===${NC}"
echo ""
echo -e "${YELLOW}Important:${NC}"
echo "- Keep private keys SECRET - never share them"
echo "- Share public keys with peers you want to connect to"
echo "- Update your WireGuard configs with these keys"
echo "- If saved to files, keys are in ./keys/ directory"
echo ""
