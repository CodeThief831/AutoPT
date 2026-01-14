# Ubuntu Setup Guide - Security Testing Script

## Quick Start (5 minutes)

### Step 1: Run Setup Script
```bash
# Make setup script executable
chmod +x setup-ubuntu.sh

# Run the setup script (requires sudo)
sudo ./setup-ubuntu.sh
```

This will:
- ✅ Detect your Ubuntu version
- ✅ Update package manager
- ✅ Install all required tools (nmap, net-tools, etc.)
- ✅ Verify installation
- ✅ Show next steps

### Step 2: Make Security Script Executable
```bash
chmod +x security-test.sh
```

### Step 3: Run Security Tests
```bash
# Basic auto-detection scan
sudo ./security-test.sh

# Scan specific network
sudo ./security-test.sh "192.168.1.0/24"

# Full aggressive scan
sudo ./security-test.sh "192.168.1.0/24" --full
```

---

## Manual Installation (If Setup Script Fails)

### For Ubuntu 20.04, 22.04, 24.04:

```bash
# Update package list
sudo apt-get update

# Install essential packages
sudo apt-get install -y \
    nmap \
    net-tools \
    iputils-ping \
    iproute2 \
    curl \
    wget \
    dnsutils \
    traceroute \
    whois \
    openssl \
    netcat-openbsd \
    openssh-client

# Optional but recommended
sudo apt-get install -y \
    tcpdump \
    nmap-doc \
    telnet
```

### Verify Installation:
```bash
nmap --version
ip --version
curl --version
```

---

## Running the Security Script

### Syntax:
```bash
sudo ./security-test.sh [TARGET_NETWORK] [--full]
```

### Examples:

**1. Auto-detect local network and run basic scan:**
```bash
sudo ./security-test.sh
```

**2. Scan specific network:**
```bash
sudo ./security-test.sh "192.168.1.0/24"
```

**3. Scan with full aggressive checks:**
```bash
sudo ./security-test.sh "192.168.1.0/24" --full
```

**4. Scan single IP:**
```bash
sudo ./security-test.sh "192.168.1.100"
```

**5. Scan larger network:**
```bash
sudo ./security-test.sh "10.0.0.0/16" --full
```

---

## Output & Results

### Log Location:
```bash
~/security-tests/
```

### View Results:
```bash
# List all test results
ls -la ~/security-tests/

# View HTML report in browser
firefox ~/security-tests/report_*.html

# View detailed log
cat ~/security-tests/security-test_*.log

# View nmap output
cat ~/security-tests/nmap_*.txt
```

---

## Troubleshooting

### Issue: "sudo: ./setup-ubuntu.sh: command not found"
**Solution:**
```bash
chmod +x setup-ubuntu.sh
sudo ./setup-ubuntu.sh
```

### Issue: "nmap: command not found"
**Solution:**
```bash
sudo apt-get install -y nmap
nmap --version
```

### Issue: "permission denied"
**Solution:**
```bash
# Make script executable
chmod +x security-test.sh

# Run with sudo
sudo ./security-test.sh
```

### Issue: "IP detection failed"
**Solution - Specify network manually:**
```bash
# Find your network
ip route

# Then run with specific target
sudo ./security-test.sh "192.168.x.0/24"
```

### Issue: Script takes too long
**Solution - Use basic scan instead:**
```bash
# Without --full flag (faster)
sudo ./security-test.sh "192.168.1.0/24"

# Without the parameter for just local
sudo ./security-test.sh
```

---

## What Gets Tested

### Network Detection:
- ✅ Local IP address
- ✅ Default gateway
- ✅ Network interface
- ✅ DNS servers

### Open Ports & Services:
- ✅ SSH (22)
- ✅ HTTP (80)
- ✅ HTTPS (443)
- ✅ RDP (3389)
- ✅ SMB (445, 139)
- ✅ Databases (MySQL, PostgreSQL, MongoDB)
- ✅ Other common services

### System Security:
- ✅ Firewall status
- ✅ Running services
- ✅ Listening ports
- ✅ Established connections
- ✅ Network routes

### Vulnerability Checks:
- ✅ Known CVEs
- ✅ Service versions
- ✅ OS fingerprinting
- ✅ SSL/TLS configuration

---

## Advanced Usage

### Run in Background:
```bash
# Run and let it continue
nohup sudo ./security-test.sh "192.168.1.0/24" --full > scan.log 2>&1 &

# Check progress
tail -f scan.log

# List background jobs
jobs -l
```

### Manual Nmap Commands:

```bash
# Ping scan (find active hosts)
sudo nmap -sn 192.168.1.0/24

# Service detection
sudo nmap -sV 192.168.1.0/24

# OS detection
sudo nmap -O 192.168.1.100

# All ports
sudo nmap -p- 192.168.1.100

# Vulnerability scan
sudo nmap --script vuln 192.168.1.100

# UDP scan
sudo nmap -sU 192.168.1.100

# Aggressive (slow but thorough)
sudo nmap -A -p- 192.168.1.0/24
```

### Filter & Analyze Results:

```bash
# Find open ports in nmap output
grep "open" ~/security-tests/nmap_*.txt

# Find specific service
grep "ssh\|SSH" ~/security-tests/security-test_*.log

# Count found hosts
grep "Nmap scan report" ~/security-tests/nmap_*.txt | wc -l
```

---

## Comparing Network Detection Methods

### Method 1: Auto-detect (Easiest)
```bash
sudo ./security-test.sh
```
- Auto-detects local IP and network
- Best for quick scans

### Method 2: Specific Network (Recommended)
```bash
# First find your network
ip route

# Then scan it
sudo ./security-test.sh "192.168.1.0/24"
```

### Method 3: Single Host
```bash
sudo ./security-test.sh "192.168.1.100"
```

---

## File Permissions

### Make all scripts executable:
```bash
chmod +x setup-ubuntu.sh
chmod +x security-test.sh
```

### Make logs readable:
```bash
chmod -R 755 ~/security-tests
```

---

## Ubuntu Version Notes

| Version | Status | Notes |
|---------|--------|-------|
| 20.04 LTS | ✅ Fully Supported | All tools available |
| 22.04 LTS | ✅ Fully Supported | All tools available |
| 24.04 LTS | ✅ Fully Supported | Latest version |
| 18.04 LTS | ⚠️ Limited | May need manual setup |

---

## System Requirements

- **RAM:** 512 MB minimum, 2 GB recommended
- **Disk:** 1 GB free space for logs
- **Network:** Active internet for package download
- **Privileges:** sudo/root access required

---

## Next Steps

1. ✅ Run setup script: `sudo ./setup-ubuntu.sh`
2. ✅ Make script executable: `chmod +x security-test.sh`
3. ✅ Run basic scan: `sudo ./security-test.sh`
4. ✅ Check results: `ls ~/security-tests/`
5. ✅ View report: `firefox ~/security-tests/report_*.html`

---

## Support

For detailed information, see:
- **General:** [README.md](README.md)
- **Quick Start:** [QUICK-START.md](QUICK-START.md)
- **Nmap Docs:** https://nmap.org/book/
- **Ubuntu Docs:** https://ubuntu.com/

---

**Last Updated:** January 2024
**Compatible:** Ubuntu 18.04+, Debian 10+, Linux Mint 20+

