# Debian Server Setup Guide

This guide walks you through setting up your Debian home server as a WireGuard VPN endpoint for your travel router.

## Prerequisites

- Debian 11 or 12 (or Ubuntu 20.04+)
- Root or sudo access
- Basic familiarity with Linux command line
- Home router with port forwarding capability
- (Optional) Dynamic DNS service if you don't have a static IP

## Step 1: Install WireGuard

Run the installation script:

```bash
cd /path/to/IAC-wireguard-and-router
sudo bash scripts/install-wireguard.sh
```

Or install manually:

```bash
sudo apt-get update
sudo apt-get install -y wireguard wireguard-tools iptables resolvconf
```

Verify installation:

```bash
wg --version
```

## Step 2: Enable IP Forwarding

This allows your server to route traffic between the VPN and the internet.

```bash
# Copy the sysctl configuration
sudo cp configs/home-server/sysctl.conf /etc/sysctl.d/99-wireguard.conf

# Apply the changes
sudo sysctl -p /etc/sysctl.d/99-wireguard.conf
```

Verify:

```bash
sysctl net.ipv4.ip_forward
# Should output: net.ipv4.ip_forward = 1
```

## Step 3: Generate Keys

Generate keys for both the server and travel router:

```bash
cd /path/to/IAC-wireguard-and-router
bash scripts/generate-keys.sh
```

Select option 3 to generate both pairs. Save the keys - you'll need them in the next step.

Alternatively, generate manually:

```bash
# Home server keys
wg genkey | tee home-server-private.key | wg pubkey > home-server-public.key

# Travel router keys
wg genkey | tee travel-router-private.key | wg pubkey > travel-router-public.key

# Secure the private keys
chmod 600 *.key
```

## Step 4: Create WireGuard Configuration

### Identify Your Network Interface

Find your internet-facing network interface:

```bash
ip route | grep default
# Example output: default via 192.168.1.1 dev eth0 proto dhcp src 192.168.1.100 metric 100
# In this case, the interface is 'eth0'
```

Common interface names:
- `eth0` - Ethernet
- `enp0s3` - Ethernet (new naming)
- `wlan0` - WiFi
- `wlp2s0` - WiFi (new naming)

### Create the Configuration

Copy the template and customize it:

```bash
sudo cp configs/home-server/wg0.conf.template /etc/wireguard/wg0.conf
sudo chmod 600 /etc/wireguard/wg0.conf
```

Edit the configuration:

```bash
sudo nano /etc/wireguard/wg0.conf
```

Replace the following placeholders:

1. `<SERVER_PRIVATE_KEY>` - Your home server's private key
2. `<TRAVEL_ROUTER_PUBLIC_KEY>` - Your travel router's public key
3. `eth0` - Replace with your actual interface name (in PostUp/PostDown lines)

**Example configuration:**

```ini
[Interface]
PrivateKey = qK1234abcd...efgh5678==  # Your server's private key
Address = 10.8.0.1/24
ListenPort = 51820

PostUp = iptables -A FORWARD -i %i -j ACCEPT; iptables -A FORWARD -o %i -j ACCEPT; iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
PostUp = ip6tables -A FORWARD -i %i -j ACCEPT; ip6tables -A FORWARD -o %i -j ACCEPT; ip6tables -t nat -A POSTROUTING -o eth0 -j MASQUERADE

PostDown = iptables -D FORWARD -i %i -j ACCEPT; iptables -D FORWARD -o %i -j ACCEPT; iptables -t nat -D POSTROUTING -o eth0 -j MASQUERADE
PostDown = ip6tables -D FORWARD -i %i -j ACCEPT; ip6tables -D FORWARD -o %i -j ACCEPT; ip6tables -t nat -D POSTROUTING -o eth0 -j MASQUERADE

[Peer]
PublicKey = AB5678wxyz...stuv9012==  # Your travel router's public key
AllowedIPs = 10.8.0.2/32
PersistentKeepalive = 25
```

## Step 5: Configure Firewall (if using UFW)

If you're using UFW firewall:

```bash
# Allow WireGuard port
sudo ufw allow 51820/udp

# Allow forwarding
sudo ufw route allow in on wg0 out on eth0  # Replace eth0 with your interface
sudo ufw route allow in on eth0 out on wg0  # Replace eth0 with your interface
```

If using iptables directly, the PostUp rules in the config handle this.

## Step 6: Start WireGuard

```bash
# Start the WireGuard interface
sudo systemctl start wg-quick@wg0

# Check status
sudo systemctl status wg-quick@wg0

# View WireGuard status
sudo wg show
```

Expected output:
```
interface: wg0
  public key: YourServerPublicKey==
  private key: (hidden)
  listening port: 51820

peer: TravelRouterPublicKey==
  allowed ips: 10.8.0.2/32
  persistent keepalive: every 25 seconds
```

## Step 7: Enable WireGuard on Boot

```bash
sudo systemctl enable wg-quick@wg0
```

## Step 8: Configure Port Forwarding on Home Router

This step varies by router, but generally:

1. Log into your home router's admin interface (usually 192.168.1.1 or 192.168.0.1)
2. Find "Port Forwarding" or "Virtual Server" settings
3. Create a new rule:
   - **Service Name**: WireGuard
   - **External Port**: 51820
   - **Internal Port**: 51820
   - **Protocol**: UDP
   - **Internal IP**: Your Debian server's local IP (e.g., 192.168.1.100)
4. Save and apply the settings

### Find Your Server's Local IP

```bash
ip addr show | grep "inet " | grep -v 127.0.0.1
```

## Step 9: Set Up Dynamic DNS (Optional)

If you don't have a static public IP, set up Dynamic DNS:

### Using ddclient (Recommended)

```bash
# Install ddclient
sudo apt-get install ddclient

# Configure for your DDNS provider
sudo nano /etc/ddclient.conf
```

Example for No-IP:

```
protocol=noip
use=web
server=dynupdate.no-ip.com
login=your_username
password='your_password'
your_hostname.ddns.net
```

Start the service:

```bash
sudo systemctl start ddclient
sudo systemctl enable ddclient
```

### Popular DDNS Providers

- [DuckDNS](https://www.duckdns.org/) - Free, easy to set up
- [No-IP](https://www.noip.com/) - Free tier available
- [Dynu](https://www.dynu.com/) - Free DNS service
- [Cloudflare](https://www.cloudflare.com/) - Free with API support

## Step 10: Test the Configuration

### Check if WireGuard is running:

```bash
sudo wg show
```

### Test from local network:

```bash
ping 10.8.0.1
```

### Check your public IP:

```bash
curl ifconfig.me
```

Note this IP - you'll need it for the travel router configuration (unless using DDNS).

## Verification Checklist

- [ ] WireGuard installed and running
- [ ] IP forwarding enabled
- [ ] Configuration file created with correct keys
- [ ] Port 51820 forwarded on home router
- [ ] WireGuard service starts on boot
- [ ] (Optional) Dynamic DNS configured and updating
- [ ] No errors in `sudo journalctl -u wg-quick@wg0`

## Troubleshooting

### WireGuard won't start

```bash
# Check configuration syntax
sudo wg-quick up wg0

# View detailed logs
sudo journalctl -u wg-quick@wg0 -f
```

### Can't connect from outside

1. Verify port forwarding is working:
   ```bash
   # From outside your network:
   nc -u -v YOUR_PUBLIC_IP 51820
   ```

2. Check firewall:
   ```bash
   sudo iptables -L -n -v
   sudo ufw status
   ```

3. Verify your public IP matches what you configured:
   ```bash
   curl ifconfig.me
   ```

### Traffic not routing

```bash
# Verify IP forwarding
sysctl net.ipv4.ip_forward

# Check NAT rules
sudo iptables -t nat -L -n -v
```

## Next Steps

Once your server is configured and running, proceed to [02-travel-router-setup.md](./02-travel-router-setup.md) to configure your travel router.

## Security Notes

- Keep your private keys secure - never share them
- Regularly update your system: `sudo apt-get update && sudo apt-get upgrade`
- Consider setting up fail2ban to prevent brute force attacks
- Monitor WireGuard logs: `sudo journalctl -u wg-quick@wg0`
- Use strong passwords for DDNS accounts

## Additional Resources

- [WireGuard Quick Start](https://www.wireguard.com/quickstart/)
- [Debian WireGuard Wiki](https://wiki.debian.org/WireGuard)
- Original guide: https://blog.esc.sh/wireguard-vpn-setup/
