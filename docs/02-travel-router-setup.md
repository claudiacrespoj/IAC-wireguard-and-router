# Travel Router Setup Guide

This guide covers setting up your travel router to connect to your home WireGuard server, allowing you to maintain your home IP address while traveling.

## Prerequisites

- Home WireGuard server configured (see [01-debian-server-setup.md](./01-debian-server-setup.md))
- Travel router with WireGuard support (see compatible routers below)
- Your home server's public IP or DDNS hostname
- WireGuard keys generated (public key from home server)

## Compatible Travel Routers

### Recommended Options

1. **GL.iNet Routers** (Built-in WireGuard support)
   - GL-MT3000 (Beryl AX) - WiFi 6, ~$90
   - GL-AXT1800 (Slate AX) - WiFi 6, ~$130
   - GL-A1300 (Slate Plus) - WiFi 5, ~$90
   - GL-MT1300 (Beryl) - Compact, WiFi 5, ~$70

2. **OpenWrt-Compatible Routers**
   - Any router that can run OpenWrt 21.02+ (with WireGuard package)
   - TP-Link Archer C7
   - Linksys WRT series
   - Netgear Nighthawk series

3. **MikroTik Routers**
   - RouterBOARD series with RouterOS 7.0+

## Setup Instructions by Router Type

### Option A: GL.iNet Routers (Easiest)

GL.iNet routers have built-in WireGuard support with a web UI.

#### 1. Initial Router Setup

1. Connect to the router's WiFi network (usually named GL-XXX-XXX)
2. Open browser and go to `http://192.168.8.1`
3. Set admin password when prompted
4. Update firmware to latest version

#### 2. Connect Router to Internet

1. In GL.iNet admin panel, go to **INTERNET**
2. Select connection type:
   - **Repeater**: Connect to hotel/cafe WiFi
   - **Cable**: Connect to ethernet
3. Connect and verify internet access

#### 3. Configure WireGuard Client

1. Go to **VPN** → **WireGuard Client**
2. Click **Set Up WireGuard Client**
3. Choose **Manual Input**

Fill in the configuration:

```ini
[Interface]
PrivateKey = <YOUR_TRAVEL_ROUTER_PRIVATE_KEY>
Address = 10.8.0.2/24
DNS = 1.1.1.1, 1.0.0.1

[Peer]
PublicKey = <YOUR_HOME_SERVER_PUBLIC_KEY>
Endpoint = <YOUR_HOME_PUBLIC_IP_OR_DDNS>:51820
AllowedIPs = 0.0.0.0/0, ::/0
PersistentKeepalive = 25
```

Or upload the config file from `configs/travel-router/wg0.conf.template`

#### 4. Advanced Settings

In GL.iNet WireGuard settings:

- **Enable VPN Policy**: Choose "Use VPN for All Clients" (recommended)
- **Kill Switch**: Enable to prevent non-VPN traffic if connection drops
- **MTU**: Usually auto is fine, try 1420 if issues

#### 5. Connect and Test

1. Toggle the WireGuard connection **ON**
2. Check connection status (should show connected)
3. Test your IP: Browse to https://ifconfig.me
   - Should show your home IP address

### Option B: OpenWrt Routers

#### 1. Install OpenWrt

Follow OpenWrt installation guide for your router model: https://openwrt.org/

#### 2. Install WireGuard

SSH into the router:

```bash
ssh root@192.168.1.1
```

Install WireGuard packages:

```bash
opkg update
opkg install wireguard-tools luci-proto-wireguard kmod-wireguard
reboot
```

#### 3. Configure WireGuard via LuCI Web Interface

1. Access LuCI: `http://192.168.1.1`
2. Go to **Network** → **Interfaces** → **Add New Interface**
3. Configure:
   - **Name**: `wg0`
   - **Protocol**: WireGuard VPN
   - Click **Create Interface**

4. **General Settings** tab:
   - **Private Key**: Your travel router's private key
   - **IP Address**: `10.8.0.2/24`

5. **Peers** tab, click **Add Peer**:
   - **Public Key**: Your home server's public key
   - **Allowed IPs**: `0.0.0.0/0, ::/0`
   - **Endpoint Host**: Your home IP or DDNS
   - **Endpoint Port**: `51820`
   - **Persistent Keepalive**: `25`

6. **Firewall Settings** tab:
   - **Create / Assign firewall zone**: `wan`
   - Click **Save & Apply**

#### 4. Configure Firewall

Go to **Network** → **Firewall**:

1. Edit the **wan** zone
2. Ensure **Masquerading** is checked
3. Under **Covered networks**, ensure `wg0` is included
4. **Save & Apply**

#### 5. Configure DNS

Go to **Network** → **DHCP and DNS**:

1. In **DNS Forwardings**, add:
   ```
   1.1.1.1
   1.0.0.1
   ```
2. **Save & Apply**

#### 6. Test Connection

```bash
# Check WireGuard status
wg show

# Test ping through tunnel
ping 10.8.0.1

# Check your public IP
curl ifconfig.me
```

### Option C: Manual Configuration (Linux-based router)

If your router runs Linux and has shell access:

#### 1. Install WireGuard

```bash
# Debian/Ubuntu
apt-get install wireguard-tools

# Alpine Linux (common in routers)
apk add wireguard-tools
```

#### 2. Create Configuration

```bash
# Copy template
cp configs/travel-router/wg0.conf.template /etc/wireguard/wg0.conf

# Edit with your keys and endpoint
vi /etc/wireguard/wg0.conf

# Set proper permissions
chmod 600 /etc/wireguard/wg0.conf
```

#### 3. Start WireGuard

```bash
# Start interface
wg-quick up wg0

# Check status
wg show

# Enable on boot (if systemd available)
systemctl enable wg-quick@wg0
```

## Configuration File Breakdown

Let's understand each part of the configuration:

```ini
[Interface]
# Your router's private key (keep secret!)
PrivateKey = <TRAVEL_ROUTER_PRIVATE_KEY>

# VPN IP address for this router
Address = 10.8.0.2/24

# DNS servers to use when connected
DNS = 1.1.1.1, 1.0.0.1
```

```ini
[Peer]
# Your home server's public key
PublicKey = <HOME_SERVER_PUBLIC_KEY>

# Your home's public IP or DDNS hostname
Endpoint = myhome.ddns.net:51820

# Route ALL traffic through VPN (for full home IP)
# For all traffic: 0.0.0.0/0, ::/0
# For VPN only: 10.8.0.0/24
AllowedIPs = 0.0.0.0/0, ::/0

# Keep connection alive through NAT
PersistentKeepalive = 25
```

## Testing Your Setup

### 1. Check WireGuard Connection

**GL.iNet**: Check the VPN status in the web UI

**OpenWrt/Manual**:
```bash
wg show
```

Should show:
```
interface: wg0
  public key: YourRouterPublicKey==
  private key: (hidden)

peer: HomeServerPublicKey==
  endpoint: YOUR_HOME_IP:51820
  allowed ips: 0.0.0.0/0, ::/0
  latest handshake: 10 seconds ago
  transfer: 1.23 MiB received, 456.78 KiB sent
  persistent keepalive: every 25 seconds
```

### 2. Verify IP Address

From a device connected to the travel router:

```bash
curl ifconfig.me
# Should show your home IP
```

Or visit: https://whatismyipaddress.com/

### 3. Test DNS Resolution

```bash
nslookup google.com
```

### 4. Speed Test

Run a speed test to check performance:
- https://fast.com
- https://speedtest.net

Note: Speed will be limited by:
- Your home internet upload speed
- Hotel/cafe WiFi speed
- VPN overhead (~5-10%)

## Using Your Travel Router

### Connecting to Hotel/Public WiFi

1. **Connect router to WiFi**:
   - GL.iNet: Use **Repeater** mode in INTERNET settings
   - OpenWrt: Configure WiFi client in **Network** → **Wireless**

2. **Connect your devices** to the travel router's WiFi

3. **Enable WireGuard** if not auto-connected

4. **Verify** your IP shows your home address

### Tips for Travel

- **Power**: USB-powered routers work great with phone chargers
- **Portability**: GL.iNet Beryl models are very compact
- **Backup connection**: Keep phone hotspot as backup
- **Battery**: Some GL.iNet models support battery packs
- **Multiple devices**: Can connect all your devices (laptop, phone, tablet)

## Advanced Configurations

### Split Tunneling

To route only specific traffic through VPN:

Change `AllowedIPs` in config:

```ini
# Only route VPN traffic and home network
AllowedIPs = 10.8.0.0/24, 192.168.1.0/24
```

This allows:
- VPN traffic through home
- Other traffic direct to internet
- Useful for faster speeds when not needing home IP

### Multiple Peers

To add additional travel devices directly to home server:

1. Generate new keys for each device
2. Add new `[Peer]` section in home server config
3. Configure each device with its own IP (10.8.0.3, 10.8.0.4, etc.)

### IPv6 Support

If your home has IPv6:

Add to home server config:
```ini
Address = 10.8.0.1/24, fd00::1/64
```

Add to travel router config:
```ini
Address = 10.8.0.2/24, fd00::2/64
```

## Troubleshooting

### Can't Connect to Home Server

**Check home server is running:**
```bash
# On home server
sudo systemctl status wg-quick@wg0
sudo wg show
```

**Check port forwarding:**
- Verify port 51820 is forwarded on home router
- Test from outside network: `nc -u -v YOUR_HOME_IP 51820`

**Check DDNS (if using):**
```bash
# Resolve your DDNS hostname
nslookup your-hostname.ddns.net
# Should show your current home IP
```

**Check endpoint in router config:**
- Ensure endpoint matches your home's public IP or DDNS

### Connected But No Internet

**Check DNS:**
```ini
# Try different DNS in config
DNS = 8.8.8.8, 8.8.4.4
```

**Check AllowedIPs:**
```ini
# Ensure routing all traffic
AllowedIPs = 0.0.0.0/0, ::/0
```

**Check home server firewall:**
```bash
# On home server
sudo iptables -t nat -L -n -v
# Should see MASQUERADE rule
```

### Slow Speeds

**Check MTU:**
```ini
# Add to [Interface] section
MTU = 1420
```

**Test home upload speed:**
- Your speed is limited by home internet upload
- Run speed test at home to confirm

**Try different endpoint port:**
- Some networks block VPN ports
- Change home server to listen on 443 or 53
- Update port forwarding and endpoint

### Connection Drops

**Increase keepalive:**
```ini
PersistentKeepalive = 15
```

**Enable kill switch** (prevents leaks):
- GL.iNet: Enable in VPN settings
- OpenWrt: Use firewall rules to block non-VPN traffic

## Security Considerations

- **Keep keys secure**: Never share private keys
- **Use strong WiFi password** on travel router
- **Update firmware** regularly
- **Monitor connections**: Check connected clients
- **Kill switch**: Prevents IP leaks if VPN drops
- **Public WiFi**: VPN protects your traffic

## Next Steps

- Set up monitoring: `docs/03-troubleshooting.md`
- Configure alerts for home server downtime
- Consider backup VPN (second home server or cloud VPS)

## Resources

- [GL.iNet Documentation](https://docs.gl-inet.com/)
- [OpenWrt WireGuard](https://openwrt.org/docs/guide-user/services/vpn/wireguard)
- [WireGuard Documentation](https://www.wireguard.com/)
