# WireGuard Troubleshooting Guide

Common issues and solutions for your WireGuard travel router setup.

## Quick Diagnostics

### Check Connection Status

**On Home Server:**
```bash
# Check if WireGuard is running
sudo systemctl status wg-quick@wg0

# View peer status
sudo wg show

# Check recent logs
sudo journalctl -u wg-quick@wg0 -n 50

# Test listening port
sudo ss -tulpn | grep 51820
```

**On Travel Router (if shell access):**
```bash
# Check WireGuard status
wg show

# Test connectivity to home
ping 10.8.0.1

# Check routing
ip route

# Test DNS
nslookup google.com
```

### Expected Outputs

**Successful `wg show` on server:**
```
interface: wg0
  public key: ServerPublicKey==
  private key: (hidden)
  listening port: 51820

peer: RouterPublicKey==
  endpoint: 203.0.113.45:54321
  allowed ips: 10.8.0.2/32
  latest handshake: 45 seconds ago
  transfer: 5.23 GiB received, 1.45 GiB sent
  persistent keepalive: every 25 seconds
```

**Key indicators:**
- `latest handshake` should be recent (< 3 minutes)
- `transfer` shows data is flowing
- `endpoint` shows router's public IP

## Common Issues

### 1. No Handshake / Can't Connect

**Symptoms:**
- `wg show` shows no handshake
- No `endpoint` listed
- No recent communication

**Diagnosis:**

Check if home server is reachable:
```bash
# From travel router or external network
nc -u -v YOUR_HOME_IP 51820
```

**Solutions:**

1. **Verify port forwarding on home router**
   - Log into home router
   - Confirm UDP port 51820 forwards to server's local IP
   - Test from outside your network

2. **Check home server firewall**
   ```bash
   # Allow WireGuard port
   sudo ufw allow 51820/udp

   # Or with iptables
   sudo iptables -A INPUT -p udp --dport 51820 -j ACCEPT
   ```

3. **Verify home server is running**
   ```bash
   sudo systemctl status wg-quick@wg0
   # If not running:
   sudo systemctl start wg-quick@wg0
   ```

4. **Check configuration files**
   ```bash
   # Server config
   sudo cat /etc/wireguard/wg0.conf
   # Verify keys are correct and not swapped
   ```

5. **Verify endpoint in travel router config**
   - Check home public IP: `curl ifconfig.me` (from home)
   - Compare with endpoint in router config
   - Update if IP changed (or use DDNS)

6. **Test with simplified config**
   ```bash
   # On server, temporarily disable PostUp/PostDown rules
   # Comment out those lines and restart:
   sudo systemctl restart wg-quick@wg0
   ```

### 2. Handshake Works But No Internet

**Symptoms:**
- `wg show` shows recent handshake
- Can ping `10.8.0.1` from router
- No internet access through VPN

**Diagnosis:**

```bash
# On home server, check if IP forwarding is enabled
sysctl net.ipv4.ip_forward
# Should be: net.ipv4.ip_forward = 1

# Check NAT rules
sudo iptables -t nat -L -n -v | grep MASQUERADE
# Should see MASQUERADE rule for your interface
```

**Solutions:**

1. **Enable IP forwarding**
   ```bash
   sudo sysctl -w net.ipv4.ip_forward=1
   # Make permanent:
   echo "net.ipv4.ip_forward = 1" | sudo tee -a /etc/sysctl.conf
   ```

2. **Fix NAT/Masquerading**

   Find your internet interface:
   ```bash
   ip route | grep default
   # Note the interface (e.g., eth0)
   ```

   Add NAT rule manually:
   ```bash
   sudo iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
   ```

   Or fix in WireGuard config:
   ```ini
   PostUp = iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
   PostDown = iptables -t nat -D POSTROUTING -o eth0 -j MASQUERADE
   ```

   Restart WireGuard:
   ```bash
   sudo systemctl restart wg-quick@wg0
   ```

3. **Check DNS on router**
   ```ini
   # In travel router config, add DNS
   [Interface]
   DNS = 1.1.1.1, 1.0.0.1
   ```

4. **Verify AllowedIPs on router**
   ```ini
   # Should route all traffic through VPN
   [Peer]
   AllowedIPs = 0.0.0.0/0, ::/0
   ```

### 3. Slow Connection / High Latency

**Symptoms:**
- Connection works but very slow
- High latency
- Frequent timeouts

**Diagnosis:**

```bash
# Test latency to home server
ping 10.8.0.1

# Check home internet upload speed
# From home network: speedtest.net

# Check current public WiFi speed
# From travel router: speedtest.net
```

**Solutions:**

1. **Adjust MTU**
   ```ini
   # In both configs, add to [Interface]
   MTU = 1420
   # Or try: 1380, 1340
   ```

2. **Check home upload speed**
   - Your max speed = home internet upload speed
   - If home upload is 10 Mbps, that's your limit
   - Consider upgrading home internet

3. **Test different public WiFi**
   - Hotel WiFi may be slow/congested
   - Try different access point or time of day

4. **Reduce keepalive frequency**
   ```ini
   # In router config
   PersistentKeepalive = 60
   # Reduces overhead but may affect NAT traversal
   ```

5. **Use split tunneling**
   ```ini
   # Only route essential traffic through VPN
   AllowedIPs = 10.8.0.0/24
   # This routes only VPN traffic through home
   ```

### 4. Connection Drops Frequently

**Symptoms:**
- Connects initially but drops after minutes
- `latest handshake` becomes outdated
- Must manually reconnect

**Solutions:**

1. **Reduce keepalive interval**
   ```ini
   # In router config
   PersistentKeepalive = 15
   ```

2. **Check for WiFi issues**
   - Hotel WiFi may disconnect clients
   - Try different WiFi network
   - Use Ethernet if available

3. **Monitor home server**
   ```bash
   # Check for crashes/restarts
   sudo journalctl -u wg-quick@wg0 --since "1 hour ago"
   ```

4. **Check for IP changes**
   - If home IP changed, DDNS should update
   - Monitor DDNS updates
   - Consider static IP from ISP

5. **Enable kill switch** (GL.iNet)
   - Prevents traffic leaks during reconnection
   - May help identify connection issues

### 5. DNS Not Working

**Symptoms:**
- Can ping IP addresses but not domains
- `nslookup google.com` fails
- Websites won't load by name

**Solutions:**

1. **Set DNS in router config**
   ```ini
   [Interface]
   DNS = 1.1.1.1, 1.0.0.1
   ```

2. **Verify DNS in system**
   ```bash
   # On router
   cat /etc/resolv.conf
   # Should show: nameserver 1.1.1.1
   ```

3. **Try different DNS servers**
   ```ini
   # Google DNS
   DNS = 8.8.8.8, 8.8.4.4

   # Quad9
   DNS = 9.9.9.9, 149.112.112.112
   ```

4. **Flush DNS cache**
   ```bash
   # On router (if resolvconf installed)
   sudo resolvconf -u

   # On GL.iNet
   # Restart network through web UI
   ```

### 6. IP Leaks / Not Using Home IP

**Symptoms:**
- Public IP shows hotel/cafe IP instead of home
- VPN appears connected but traffic not routed

**Diagnosis:**
```bash
curl ifconfig.me
# Should show your home IP, not current location IP
```

**Solutions:**

1. **Verify AllowedIPs**
   ```ini
   # Must route all traffic
   AllowedIPs = 0.0.0.0/0, ::/0
   ```

2. **Check routing table**
   ```bash
   ip route
   # Should show default via WireGuard
   ```

3. **Enable kill switch** (prevents leaks)
   - GL.iNet: Enable in VPN settings
   - OpenWrt: Add firewall rules

4. **Test for WebRTC leaks**
   - Visit: https://browserleaks.com/webrtc
   - Disable WebRTC in browser if leaking

5. **Check IPv6**
   ```bash
   # Disable IPv6 if not using in VPN
   echo "net.ipv6.conf.all.disable_ipv6 = 1" | sudo tee -a /etc/sysctl.conf
   sudo sysctl -p
   ```

### 7. Can't Access Home Network Resources

**Symptoms:**
- VPN connected, internet works
- Can't access home network devices (NAS, printers, etc.)

**Solutions:**

1. **Add home network to AllowedIPs on server**
   ```ini
   # In server config [Peer] section
   AllowedIPs = 10.8.0.2/32, 192.168.1.0/24
   # Adjust 192.168.1.0/24 to your home network
   ```

2. **Verify routing on server**
   ```bash
   # Server should route between wg0 and LAN
   sudo iptables -A FORWARD -i wg0 -o eth0 -j ACCEPT
   sudo iptables -A FORWARD -i eth0 -o wg0 -j ACCEPT
   ```

3. **Check firewall on home devices**
   - Ensure home devices allow connections from 10.8.0.0/24

### 8. Configuration Errors

**Symptoms:**
- WireGuard won't start
- Error messages in logs

**Common errors:**

**"Invalid key"**
```bash
# Keys must be base64, 44 characters
# Regenerate if needed:
wg genkey
```

**"Cannot parse config"**
```bash
# Check config file syntax
sudo wg-quick up wg0
# Will show specific syntax errors
```

**"Address already in use"**
```bash
# Port 51820 already used
sudo ss -tulpn | grep 51820
# Change port or stop conflicting service
```

**"Cannot resolve endpoint"**
```ini
# Check endpoint hostname
ping your-hostname.ddns.net
# Update if changed or use IP directly
```

### 9. Home Server Behind CGNAT

**Symptoms:**
- Can't connect even with correct config
- ISP uses Carrier-Grade NAT (CGNAT)
- No public IPv4 address

**Check if behind CGNAT:**
```bash
# Get your router's WAN IP
# Log into home router, check WAN IP

# Compare with public IP
curl ifconfig.me

# If they don't match, you're likely behind CGNAT
```

**Solutions:**

1. **Request public IP from ISP**
   - Call ISP and request public IPv4
   - May require business plan

2. **Use VPS as relay**
   - Set up WireGuard on cloud VPS (DigitalOcean, Vultr, etc.)
   - Home server connects to VPS
   - Travel router connects to VPS
   - VPS forwards traffic to home

3. **Use IPv6** (if available)
   - Configure WireGuard over IPv6
   - Endpoint = [your-ipv6-address]:51820

4. **Use cloud VPN service**
   - Consider commercial VPN as fallback
   - Or keep DigitalOcean setup for travel

## Logging and Monitoring

### Enable Detailed Logging

**On home server:**
```bash
# View real-time logs
sudo journalctl -u wg-quick@wg0 -f

# View logs from last hour
sudo journalctl -u wg-quick@wg0 --since "1 hour ago"

# Save logs to file
sudo journalctl -u wg-quick@wg0 > wg-logs.txt
```

### Monitor Script

Create a monitoring script on home server:

```bash
#!/bin/bash
# /usr/local/bin/wg-monitor.sh

while true; do
    echo "=== $(date) ==="
    wg show
    echo ""
    sleep 300  # Check every 5 minutes
done
```

Run it:
```bash
chmod +x /usr/local/bin/wg-monitor.sh
/usr/local/bin/wg-monitor.sh > /var/log/wg-monitor.log 2>&1 &
```

### Alert on Disconnection

Simple email alert script:

```bash
#!/bin/bash
# Check if peer is connected
PEER_STATUS=$(wg show wg0 latest-handshakes)

if [ -z "$PEER_STATUS" ]; then
    echo "WireGuard peer disconnected" | mail -s "WG Alert" your@email.com
fi
```

Add to crontab (run every 10 minutes):
```bash
*/10 * * * * /usr/local/bin/wg-alert.sh
```

## Performance Tuning

### Optimize Server Settings

```bash
# Increase network buffers
sudo sysctl -w net.core.rmem_max=2500000
sudo sysctl -w net.core.wmem_max=2500000
```

### Test Different MTU Values

```bash
# Test MTU to home server
ping -M do -s 1472 10.8.0.1

# If fails, reduce:
ping -M do -s 1420 10.8.0.1

# Set working MTU in config
```

## Security Checks

### Verify No IP Leaks

```bash
# Check IPv4
curl ifconfig.me

# Check IPv6
curl -6 ifconfig.me

# Check DNS
nslookup -type=txt whoami.akamai.net
```

### Test WebRTC Leaks

Visit: https://browserleaks.com/webrtc

### Verify Encryption

```bash
# On server, capture WireGuard traffic
sudo tcpdump -i wg0 -n

# Should see encrypted packets, not plain text
```

## Getting Help

### Information to Gather

When seeking help, provide:

1. **System info:**
   ```bash
   uname -a
   wg --version
   ```

2. **Configuration** (redact keys!):
   ```bash
   sudo cat /etc/wireguard/wg0.conf | sed 's/PrivateKey.*/PrivateKey = [REDACTED]/'
   ```

3. **Status:**
   ```bash
   sudo wg show
   ```

4. **Logs:**
   ```bash
   sudo journalctl -u wg-quick@wg0 -n 50 --no-pager
   ```

5. **Network info:**
   ```bash
   ip addr
   ip route
   sudo iptables -t nat -L -n -v
   ```

### Resources

- [WireGuard Documentation](https://www.wireguard.com/)
- [WireGuard Mailing List](https://lists.zx2c4.com/mailman/listinfo/wireguard)
- [Reddit r/WireGuard](https://reddit.com/r/WireGuard)
- [Original guide](https://blog.esc.sh/wireguard-vpn-setup/)

## Reset and Start Fresh

If all else fails:

**On home server:**
```bash
sudo systemctl stop wg-quick@wg0
sudo systemctl disable wg-quick@wg0
sudo rm /etc/wireguard/wg0.conf
# Start over with fresh config
```

**On travel router:**
- Delete WireGuard profile
- Factory reset if needed
- Reconfigure from scratch

## Prevention Tips

- **Document your setup**: Keep notes on what works
- **Test before travel**: Ensure everything works at home
- **Backup configs**: Save working configs securely
- **Monitor regularly**: Check connection status often
- **Update firmware**: Keep routers and server updated
- **Have backup**: Keep alternative internet option ready
