# GL-SFT1200 (Oasis) Travel Router Setup Guide

Complete step-by-step guide for setting up the GL.iNet GL-SFT1200 (Oasis) travel router with WireGuard VPN to maintain your home IP address while traveling.

## Table of Contents

1. [Overview](#overview)
2. [What You Need](#what-you-need)
3. [Hardware Setup](#hardware-setup)
4. [Initial Router Configuration](#initial-router-configuration)
5. [Connecting to the Internet](#connecting-to-the-internet)
6. [WireGuard VPN Configuration](#wireguard-vpn-configuration)
7. [Testing Your Connection](#testing-your-connection)
8. [Daily Usage](#daily-usage)
9. [Troubleshooting](#troubleshooting)

## Overview

The GL-SFT1200 (Oasis) is a compact, USB-C powered travel router perfect for maintaining your home IP address while traveling. It features:

- **Compact Size**: Small enough to fit in your pocket
- **Multiple WAN Options**: WiFi repeater, Ethernet, or USB tethering
- **Built-in WireGuard**: Native VPN client support with easy configuration
- **USB-C Power**: Works with any phone charger or power bank
- **Dual-Band WiFi**: 2.4GHz and 5GHz support

## What You Need

### Hardware

- **GL-SFT1200 Router** (the device itself)
- **USB-C Cable** (usually included, or use any USB-C cable)
- **Power Source**: USB-C power adapter (5V/2A) or power bank
- **Optional**: Ethernet cable for wired connections

### Network Information

Before starting, have these ready from your home WireGuard server:

- Home server's **public IP address** or **DDNS hostname**
- Your home WireGuard server's **public key**
- A **private key** for the travel router (you'll generate this)
- The **VPN subnet** (usually `10.8.0.0/24`)
- An available **IP address** for the router (e.g., `10.8.0.2`)

> **Note**: If you haven't set up your home server yet, see [01-debian-server-setup.md](./01-debian-server-setup.md) first.

## Hardware Setup

### Step 1: Unbox and Inspect

1. Remove the GL-SFT1200 from packaging
2. Locate the following:
   - Router unit
   - USB-C cable
   - Quick start guide (optional reference)

### Step 2: Power On the Router

1. **Connect USB-C cable** to the router's USB-C port
2. **Plug into power** - use a USB power adapter or power bank (minimum 5V/2A recommended)
3. **Wait for boot** - The LED will light up and may blink during startup (about 30-60 seconds)

### LED Indicators

- **Solid Blue/White**: Router is on and working normally
- **Blinking**: Router is booting or processing
- **Red**: Error or no internet connection (normal at first boot)

### Step 3: Find the WiFi Network

1. On your laptop or phone, open WiFi settings
2. Look for a network named **`GL-SFT1200-XXX`** (where XXX is a random suffix)
3. The **default WiFi password** is printed on a sticker on the bottom of the router
   - Usually labeled as "WiFi Key" or "Password"

## Initial Router Configuration

### Step 1: Connect to the Router's WiFi

1. **Connect your device** to the `GL-SFT1200-XXX` WiFi network
2. **Enter the password** from the sticker on the router
3. **Wait for connection** - You should connect successfully

### Step 2: Access the Admin Panel

1. **Open your web browser**
2. **Navigate to** one of these addresses:
   - `http://192.168.8.1` (primary address)
   - `http://glinet.local` (alternative)
3. The GL.iNet admin panel should load

> **Troubleshooting**: If the page doesn't load, ensure you're connected to the router's WiFi and try both URLs above.

### Step 3: Initial Setup Wizard

On first access, you'll see a setup wizard:

1. **Choose Language**: Select your preferred language (English)

2. **Set Admin Password**:
   - Enter a **strong password** for router administration
   - **Confirm** the password
   - **Important**: Save this password securely - you'll need it every time you access the admin panel
   - Click **Apply**

3. **Time Zone** (optional):
   - Set your time zone
   - This helps with logs and scheduled tasks
   - Click **Next** or **Skip**

4. **Finish Setup**: Click **Finish** or **Complete**

### Step 4: Update Firmware (Recommended)

It's important to run the latest firmware:

1. In the admin panel, go to **UPGRADE** (in the left sidebar)
2. Click **Check for Updates** or **Online Upgrade**
3. If an update is available:
   - Click **Upgrade** or **Download**
   - Wait for download and installation (5-10 minutes)
   - **Do not power off** during upgrade
4. Router will **reboot automatically** when complete
5. **Reconnect** to the WiFi network (same name and password)
6. **Log back in** to admin panel at `http://192.168.8.1`

## Connecting to the Internet

Your GL-SFT1200 can connect to the internet in three ways. Choose the option that fits your situation.

### Option A: WiFi Repeater Mode (Most Common for Travel)

Use this in hotels, cafes, airports, etc.

1. In the admin panel, click **INTERNET** in the left sidebar

2. Click on the **Repeater** tab (may also be called "WiFi" or "Wireless")

3. Click **Scan** or **Refresh** to see available WiFi networks

4. Find and **select the WiFi network** you want to connect to (e.g., hotel WiFi)

5. **Enter the password** for that network
   - For open networks (no password), just click **Join**
   - For captive portals (hotel login pages), see special instructions below

6. Click **Join** or **Connect**

7. Wait for connection (10-30 seconds)

8. **Verify connection**:
   - The status should show "Connected"
   - The internet icon should turn green
   - You can test by opening a new browser tab to any website

#### Captive Portal WiFi (Hotel Login Pages)

Many hotels require login through a web page:

1. **Connect to the hotel WiFi** using the steps above
2. The GL.iNet will connect but won't have internet yet
3. **Open a new browser tab** while still connected to the hotel WiFi
4. You'll be **redirected to the hotel's login page**
5. **Complete the login** (enter room number, accept terms, etc.)
6. **Return to GL.iNet admin panel** - it should now show internet access
7. **Your devices** connected to GL-SFT1200 will now have internet

### Option B: Ethernet Cable (Wired)

Use this when ethernet is available (some hotels, offices):

1. **Connect ethernet cable** from the wall/modem to the router's **WAN port** (blue port on GL-SFT1200)

2. In admin panel, go to **INTERNET**

3. Click on the **Cable** or **Ethernet** tab

4. The router should **auto-detect** and connect
   - Usually DHCP is automatic
   - For static IP, enter IP settings manually

5. **Verify connection**: Status should show "Connected"

### Option C: USB Tethering (Phone as Hotspot)

Use this as a backup when WiFi isn't available:

1. **Enable USB tethering** on your phone:
   - **iPhone**: Settings → Personal Hotspot → Allow Others to Join
   - **Android**: Settings → Network → Hotspot & Tethering → USB Tethering

2. **Connect your phone** to the GL-SFT1200 using a USB cable
   - Use the router's **USB port** (not USB-C power port)

3. In admin panel, go to **INTERNET**

4. Click on **Tethering** or **USB** tab

5. Router should **detect the phone** automatically

6. Click **Connect**

7. **Verify connection**: Should show connected with phone model

> **Note**: USB tethering uses your phone's mobile data. Monitor your data usage.

### Verify Internet Connection

Regardless of which method you used:

1. **Check status** in admin panel - should show "Connected" with green indicator
2. **Test from router**: In admin panel → **Network** → **Diagnostics** → Ping `8.8.8.8`
3. **Test from your device**: Open a website in a new browser tab

## WireGuard VPN Configuration

Now that your router has internet, set up WireGuard to route all traffic through your home server.

### Step 1: Generate Keys (If Not Done Already)

You need a key pair for the travel router.

**Option A: Generate on the Router (Easiest)**

1. In admin panel, go to **VPN** → **WireGuard Client**
2. Click **Set Up WireGuard Client**
3. The interface will show a **Configurations** section
4. Click **Generate Configuration** or you'll see the keys auto-generated

**Option B: Generate Manually**

If you prefer to generate keys on your computer:

```bash
# On Linux/Mac/WSL
wg genkey | tee travel-router-private.key | wg pubkey > travel-router-public.key

# View the keys
cat travel-router-private.key  # Keep this secret!
cat travel-router-public.key   # Share with home server
```

### Step 2: Add Router as Peer on Home Server

Before the router can connect, add it to your home server's WireGuard config:

1. **SSH into your home server**

2. **Edit the WireGuard config**:
   ```bash
   sudo nano /etc/wireguard/wg0.conf
   ```

3. **Add a new peer section** at the end:
   ```ini
   # Travel Router (GL-SFT1200)
   [Peer]
   PublicKey = <TRAVEL_ROUTER_PUBLIC_KEY>
   AllowedIPs = 10.8.0.2/32
   ```

4. **Save and exit** (Ctrl+X, Y, Enter)

5. **Restart WireGuard**:
   ```bash
   sudo systemctl restart wg-quick@wg0
   ```

6. **Verify** the peer is added:
   ```bash
   sudo wg show
   ```

### Step 3: Configure WireGuard on Router

Back on the GL-SFT1200 admin panel:

1. Go to **VPN** → **WireGuard Client**

2. Click **Set Up WireGuard Client** (if not already there)

3. You'll see configuration options. Choose **Manual Input** or **Configuration File**

#### Option A: Manual Input (Step-by-Step)

Fill in the following fields:

**Configuration Name**: `Home-Server` (or any name you prefer)

**Interface Section**:
- **Private Key**: Your travel router's private key
- **IP Address**: `10.8.0.2/24`
  - Or whatever IP you assigned in the home server config
- **DNS**: `1.1.1.1, 1.0.0.1`
  - Or use `8.8.8.8` if you prefer Google DNS

**Peer Section**:
- **Public Key**: Your home server's public key
- **Endpoint**: `your-home-ip-or-ddns.com:51820`
  - Replace with your actual home public IP or DDNS hostname
  - Include the port (usually `:51820`)
- **Allowed IPs**: `0.0.0.0/0, ::/0`
  - This routes ALL traffic through VPN (full tunnel)
  - For split tunnel (VPN subnet only), use `10.8.0.0/24`
- **Persistent Keepalive**: `25`
  - Keeps connection alive through NAT

Click **Add** or **Apply**

#### Option B: Configuration File Upload

If you have a pre-made config file:

1. Create a file called `wg0.conf` with this content:

```ini
[Interface]
PrivateKey = <YOUR_TRAVEL_ROUTER_PRIVATE_KEY>
Address = 10.8.0.2/24
DNS = 1.1.1.1, 1.0.0.1

[Peer]
PublicKey = <YOUR_HOME_SERVER_PUBLIC_KEY>
Endpoint = <YOUR_HOME_IP_OR_DDNS>:51820
AllowedIPs = 0.0.0.0/0, ::/0
PersistentKeepalive = 25
```

2. In the GL.iNet panel, choose **Upload Configuration File**

3. **Select the file** and upload

4. Click **Add** or **Apply**

### Step 4: Configure VPN Settings

After adding the configuration:

1. Find **VPN Policy** or **VPN Settings** (may be on same page or separate tab)

2. **VPN Policy**:
   - Select **Use VPN for all clients** (recommended)
   - This ensures all devices connected to router use VPN
   - Alternative: "Use VPN for specific clients" if you want split routing

3. **Kill Switch** (recommended):
   - **Enable** the kill switch
   - This prevents traffic if VPN disconnects
   - Protects against IP leaks

4. **Auto-Connect**:
   - **Enable** auto-connect on startup
   - Router will reconnect to VPN automatically after reboot

5. **MTU** (usually leave as Auto):
   - Auto is usually fine
   - If you have connection issues, try manual: `1420`

6. Click **Apply** or **Save**

### Step 5: Start the VPN Connection

1. Find the **WireGuard Client** section (should show your configuration)

2. **Toggle the switch** to ON or click **Connect**

3. Wait a few seconds for connection

4. **Check status**:
   - Should show "Connected" with green indicator
   - May show connection time, data transferred
   - Latest handshake should be recent (< 1 minute ago)

## Testing Your Connection

### Test 1: WireGuard Status

In the GL.iNet admin panel:

1. Go to **VPN** → **WireGuard Client**
2. **Verify**:
   - Status shows "Connected"
   - Latest handshake shows recent time
   - Data is being transferred (RX/TX show values)

### Test 2: Check Your IP Address

From a device connected to the GL-SFT1200's WiFi:

1. **Open a web browser**

2. **Visit**: https://ifconfig.me or https://whatismyipaddress.com

3. **Verify** the IP shown is your **home IP address**, not the hotel/cafe IP

✅ **Success**: You're routing through your home server!

### Test 3: DNS Resolution

1. **Open command prompt/terminal** on your device

2. **Run**:
   ```bash
   nslookup google.com
   ```

3. **Verify** DNS is resolving correctly

### Test 4: Speed Test

1. **Visit**: https://fast.com or https://speedtest.net

2. **Run speed test**

3. **Expected speeds**:
   - Download: Limited by your home upload speed + hotel WiFi
   - Upload: Limited by hotel WiFi + home upload
   - Ping: Higher than normal (traffic goes through home)

> **Note**: VPN adds some overhead. Expect 5-15% speed reduction due to encryption.

### Test 5: Verify All Traffic is Routed

1. **Disconnect VPN** in GL.iNet panel (toggle OFF)

2. **Check IP** at https://ifconfig.me
   - Should show hotel/local IP

3. **Reconnect VPN** (toggle ON)

4. **Check IP again**
   - Should show home IP

This confirms the VPN is working correctly.

## Daily Usage

### Connecting in a New Location

When you arrive at a new hotel/location:

1. **Power on** the GL-SFT1200 (connect USB-C)

2. **Connect your laptop/phone** to the GL-SFT1200's WiFi
   - Same SSID: `GL-SFT1200-XXX`
   - Same password as before

3. **Connect router to internet**:
   - Access admin panel: `http://192.168.8.1`
   - Go to **INTERNET** → **Repeater**
   - Scan and join the hotel WiFi
   - Complete captive portal if needed

4. **VPN auto-connects**:
   - If you enabled auto-connect, VPN starts automatically
   - If not, go to **VPN** → **WireGuard Client** and toggle ON

5. **Verify** your IP shows home address

### Changing WiFi Networks

When moving to a new cafe/location during the day:

1. **Access admin panel**: `http://192.168.8.1`

2. **Go to INTERNET** → **Repeater**

3. **Click Scan** to see new networks

4. **Select new WiFi** and enter password

5. **Connect** - VPN should remain connected or reconnect automatically

### Managing Multiple Devices

The GL-SFT1200 supports multiple connected devices:

1. **Connect all your devices** to the router's WiFi:
   - Laptop
   - Phone
   - Tablet
   - Any WiFi device

2. **All devices** will automatically route through the VPN

3. **Check connected devices**:
   - Admin panel → **Clients**
   - Shows all connected devices and their data usage

### Battery Power for Ultra-Portability

The GL-SFT1200 works great with power banks:

1. **Connect** a USB power bank (5V/2A or higher recommended)
2. **Portable operation** for 4-8 hours depending on power bank size
3. **Great for**:
   - Working in cafes
   - Airports without outlets
   - Outdoor work sessions

### Customizing WiFi Name and Password

Make your router WiFi easier to recognize:

1. **Admin panel** → **Wireless**

2. **2.4GHz Network**:
   - **SSID**: Change to your preferred name (e.g., `MyTravelRouter`)
   - **Password**: Change to your preferred password (min 8 chars)
   - Click **Apply**

3. **5GHz Network** (optional, same steps):
   - Can use same name or different
   - Typically used for faster speeds when close to router

4. **Reconnect** your devices with the new WiFi credentials

## Troubleshooting

### VPN Won't Connect

**Symptom**: VPN shows "Connecting..." or "Failed"

**Solutions**:

1. **Check home server is running**:
   - If you have access, SSH to home server and run: `sudo systemctl status wg-quick@wg0`
   - Verify WireGuard is active

2. **Verify endpoint address**:
   - Go to **VPN** → **WireGuard Client** → **Edit configuration**
   - Ensure endpoint matches your current home IP or DDNS
   - Test DDNS: Run `nslookup your-domain.ddns.net` to verify it resolves

3. **Check port forwarding**:
   - Ensure UDP port 51820 is forwarded on your home router
   - Forwarded to your home server's local IP

4. **Verify keys**:
   - Ensure public keys are correct in both router and home server configs
   - Check for copy/paste errors (no extra spaces or line breaks)

5. **Try different endpoint port**:
   - Some networks block common VPN ports
   - Change home server to listen on port 443 or 53
   - Update endpoint in router config

### Connected But Shows Local IP (Not Home IP)

**Symptom**: VPN shows "Connected" but IP check shows hotel IP

**Solutions**:

1. **Check AllowedIPs**:
   - Edit configuration, verify `AllowedIPs = 0.0.0.0/0, ::/0`
   - This routes all traffic through VPN

2. **Check VPN Policy**:
   - **VPN** → **VPN Policy**
   - Ensure "Use VPN for all clients" is selected

3. **Restart VPN**:
   - Toggle VPN OFF
   - Wait 5 seconds
   - Toggle VPN ON
   - Check IP again

4. **Check home server NAT**:
   - SSH to home server
   - Run: `sudo iptables -t nat -L -n -v`
   - Should see MASQUERADE rule for WireGuard subnet

### Slow Speeds Through VPN

**Symptom**: Internet is much slower than expected

**Solutions**:

1. **Check home upload speed**:
   - Your download speed is limited by home upload
   - Run speed test at home to verify
   - Consider upgrading home internet if needed

2. **Adjust MTU**:
   - Edit WireGuard config
   - Add under `[Interface]`: `MTU = 1420`
   - Try values: 1420, 1400, 1380
   - Lower values may help with some networks

3. **Test without VPN**:
   - Disable VPN temporarily
   - Run speed test on hotel WiFi
   - This shows baseline speed available

4. **Check for congestion**:
   - Hotel WiFi may be slow during peak hours
   - Try different times of day

### VPN Keeps Disconnecting

**Symptom**: VPN connects but drops frequently

**Solutions**:

1. **Increase keepalive**:
   - Edit configuration
   - Change `PersistentKeepalive = 15` (from 25)
   - Shorter interval keeps connection alive better

2. **Check hotel WiFi stability**:
   - Test hotel WiFi without VPN
   - Ping test: `ping -t 8.8.8.8`
   - If unstable, that's the issue (not VPN)

3. **Enable kill switch**:
   - Prevents traffic during disconnects
   - **VPN** → **Kill Switch** → Enable
   - Reconnects automatically

4. **Try wired connection**:
   - If available, use ethernet instead of WiFi repeater
   - Often more stable

### Can't Access Admin Panel

**Symptom**: `http://192.168.8.1` won't load

**Solutions**:

1. **Verify connection**:
   - Ensure you're connected to GL-SFT1200's WiFi
   - Not hotel WiFi or other network

2. **Try alternative URL**:
   - `http://glinet.local`

3. **Check IP address**:
   - Run `ipconfig` (Windows) or `ifconfig` (Mac/Linux)
   - Verify your IP is in range `192.168.8.x`
   - Gateway should be `192.168.8.1`

4. **Clear browser cache**:
   - Try incognito/private browsing mode
   - Try different browser

5. **Factory reset** (last resort):
   - Hold reset button on router for 10 seconds
   - Will erase all settings
   - Reconfigure from scratch

### No Internet After Connecting to Hotel WiFi

**Symptom**: Router connects to hotel WiFi but no internet access

**Solutions**:

1. **Captive portal**:
   - Open new browser tab
   - Try to visit any HTTP website (not HTTPS)
   - Should redirect to login page
   - Complete login

2. **Accept terms**:
   - Some hotels require accepting terms
   - May need to re-authenticate every 24 hours

3. **Clone MAC address**:
   - Some hotels limit by MAC address
   - **Network** → **MAC Clone**
   - Clone your laptop's MAC address
   - Reconnect to hotel WiFi

### Home Server Not Reachable

**Symptom**: Can't connect because home server is offline or unreachable

**Solutions**:

1. **Check home power**:
   - Ensure home server has power
   - Check for power outages at home

2. **Check home internet**:
   - Home internet may be down
   - Ask someone at home to verify
   - Check ISP status page

3. **DDNS not updated**:
   - Home IP may have changed
   - Verify DDNS service is running
   - Check DDNS provider's status

4. **Backup VPN**:
   - Consider setting up backup VPN (cloud VPS)
   - See main guide for options

## Advanced Tips

### Split Tunneling

Route only specific traffic through VPN:

**Edit configuration**:
```ini
# Only route VPN subnet (not all traffic)
AllowedIPs = 10.8.0.0/24

# Or route specific networks
AllowedIPs = 10.8.0.0/24, 192.168.1.0/24
```

**Use case**: Faster speeds for general browsing, VPN only for home access

### Multiple VPN Profiles

Save different configurations:

1. **VPN** → **WireGuard Client**
2. **Add Configuration** (create multiple)
3. **Switch between profiles** as needed
4. Examples:
   - Home server
   - Backup VPS
   - Different locations

### Scheduled VPN

Auto-connect at specific times:

1. **Applications** → **Scheduled Tasks**
2. **Add task**:
   - Time: When to connect
   - Command: VPN toggle script
3. **Use case**: Auto-connect during work hours

### Guest Network

Create separate WiFi for guests (without VPN):

1. **Wireless** → **Guest Network**
2. **Enable guest network**
3. **Set different SSID and password**
4. **Configure**:
   - Isolate from main network
   - No VPN routing
5. **Use case**: Share WiFi without sharing your VPN

## Security Best Practices

1. **Strong admin password**: Use unique, complex password for router admin

2. **Update firmware**: Check for updates monthly

3. **WiFi password**: Use strong password (WPA2/WPA3)

4. **Monitor clients**: Regularly check connected devices

5. **Disable WPS**: In **Wireless** → **Advanced** → Disable WPS

6. **Enable kill switch**: Prevents IP leaks if VPN drops

7. **Firewall**: Keep router firewall enabled (default)

## Next Steps

- **Learn WireGuard basics**: [WireGuard Documentation](https://www.wireguard.com/)
- **Advanced troubleshooting**: See [03-troubleshooting.md](./03-troubleshooting.md)
- **Home server setup**: See [01-debian-server-setup.md](./01-debian-server-setup.md)
- **GL.iNet docs**: [Official Documentation](https://docs.gl-inet.com/router/en/4/interface_guide/wireguard_client/)

## Quick Reference

### Important URLs

- **Admin panel**: `http://192.168.8.1` or `http://glinet.local`
- **Check your IP**: https://ifconfig.me
- **Speed test**: https://fast.com

### Default Settings

- **Admin URL**: `192.168.8.1`
- **WiFi SSID**: `GL-SFT1200-XXX`
- **WiFi password**: On sticker on bottom
- **Admin password**: Set during initial setup
- **VPN port**: `51820` (WireGuard default)

### Common Commands (SSH to router)

If you enable SSH access:

```bash
# Check WireGuard status
wg show

# View configuration
cat /etc/wireguard/wg0.conf

# Restart WireGuard
/etc/init.d/wireguard restart

# Check internet connectivity
ping 8.8.8.8
```

---

**Support**: For GL.iNet support, visit [GL.iNet Forum](https://forum.gl-inet.com/)

**Feedback**: Report issues or improvements to this guide at the repository issues page.
