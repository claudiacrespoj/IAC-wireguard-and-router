# WireGuard Travel Router IAC Guide

Infrastructure as Code guide for setting up WireGuard VPN to maintain a consistent IP address while traveling.

## Overview

This guide documents two WireGuard setups:

1. **Current Setup**: Debian home server connected to a cloud VPS (DigitalOcean)
2. **Travel Setup**: Travel router connecting to your home Debian server

The travel setup allows you to maintain your home IP address while traveling by routing all traffic through your home server.

## Architecture

### Current Setup (Home Server → Cloud VPS)
```
[Home Debian Server] ←→ WireGuard Tunnel ←→ [DigitalOcean VPS]
         |                                            |
    Local Network                              Public Internet
```

### Travel Setup (Travel Router → Home Server)
```
[Travel Devices] → [Travel Router] ←→ WireGuard Tunnel ←→ [Home Debian Server] → Internet
                         |                                        |
                   Hotel/Public WiFi                        Home Network
```

## Benefits

- **Consistent IP**: Maintain your home IP address while traveling
- **Security**: Encrypted tunnel for all traffic on public WiFi
- **Access**: Reach home network resources remotely
- **Privacy**: Traffic appears to originate from your home

## Repository Structure

```
.
├── README.md                          # This file
├── docs/
│   ├── 01-debian-server-setup.md     # Debian server configuration
│   ├── 02-travel-router-setup.md     # Travel router setup (general)
│   ├── gl-sft1200-setup-guide.md     # GL-SFT1200 specific guide
│   └── 03-troubleshooting.md         # Common issues and solutions
├── configs/
│   ├── home-server/
│   │   ├── wg0.conf.template         # Server config template
│   │   └── sysctl.conf               # Kernel parameters
│   └── travel-router/
│       └── wg0.conf.template         # Client config template
└── scripts/
    ├── install-wireguard.sh          # WireGuard installation script
    └── generate-keys.sh              # Key generation helper
```

## Quick Start

### Prerequisites

- Debian-based home server (tested on Debian 11/12)
- Travel router with WireGuard support (or OpenWrt-compatible router)
- Basic understanding of networking and VPN concepts
- SSH access to your home server

### Setup Steps

1. **Configure Home Server** (one-time setup)
   ```bash
   # Follow docs/01-debian-server-setup.md
   ```

2. **Configure Travel Router** (for travel use)
   ```bash
   # For GL-SFT1200 (Oasis): Follow docs/gl-sft1200-setup-guide.md
   # For other routers: Follow docs/02-travel-router-setup.md
   ```

3. **Test Connection**
   ```bash
   # Verify you can reach home network and maintain home IP
   ```

## Key Concepts

### WireGuard Basics

WireGuard uses public/private key pairs for authentication. Each peer needs:
- Private key (keep secret)
- Public key (share with other peers)
- Allowed IPs (which traffic to route through tunnel)

### Port Forwarding

For the travel router to connect to your home server, you need to:
- Forward UDP port (default: 51820) on your home router to the Debian server
- Configure dynamic DNS if you don't have a static IP

## Reference

- Original guide used: https://blog.esc.sh/wireguard-vpn-setup/
- WireGuard official docs: https://www.wireguard.com/
- Debian WireGuard wiki: https://wiki.debian.org/WireGuard

## Next Steps

1. Read through `docs/01-debian-server-setup.md` to configure your home server
2. Set up port forwarding on your home router
3. Follow `docs/02-travel-router-setup.md` when ready to configure travel router

## Contributing

This is a personal IAC guide, but feel free to fork and adapt for your own use.

## License

MIT License - Feel free to use and modify for your needs.
