# WiFi Security Testing & Exploitation Script

## ⚠️ IMPORTANT DISCLAIMER

**This script is for authorized penetration testing ONLY**

- Only run on networks and devices you own or have **explicit written permission** to test
- Unauthorized access to computer networks is **ILLEGAL** and violates the Computer Fraud and Abuse Act (CFAA)
- All security testing must comply with applicable laws and regulations
- Keep documentation of authorization for audit purposes

---

## 📋 Features

### Auto-Detection
- ✅ Automatic local IP detection
- ✅ Network subnet calculation
- ✅ Default gateway identification
- ✅ WiFi network enumeration
- ✅ Active interface detection

### Network Reconnaissance
- ✅ Nmap integration (ping scans, port scans, service detection)
- ✅ Vulnerability scanning with NSE scripts
- ✅ OS fingerprinting
- ✅ Active connection monitoring
- ✅ Open port detection

### Exploitation & Testing
- ✅ SQL Injection testing (SQLmap)
- ✅ Default credential testing (Hydra)
- ✅ SSL/TLS weakness detection
- ✅ Web vulnerability scanning (Nikto)
- ✅ Directory enumeration (Gobuster)
- ✅ Password cracking (John the Ripper, Hashcat)
- ✅ Network exploit testing
- ✅ FTP/SNMP/Telnet detection

### System Assessment
- ✅ Firewall status checking
- ✅ DNS security evaluation
- ✅ DHCP configuration analysis
- ✅ SMB share enumeration
- ✅ Service vulnerability checks

### Reporting
- ✅ Detailed logging with timestamps
- ✅ HTML report generation
- ✅ Structured output organization
- ✅ Exploit test results documentation

---

## 🔧 Installation & Requirements

### Windows (PowerShell)

#### Prerequisites:
- Windows 7 or later
- PowerShell 4.0 or higher (run as Administrator)
- [Nmap](https://nmap.org/download.html) installed

#### Install Nmap:
```powershell
# Using Chocolatey (recommended)
choco install nmap

# Or download from: https://nmap.org/download.html
```

#### Run the script:
```powershell
# With auto-detection
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process -Force
.\security-test.ps1 -AutoDetect

# With specific target network
.\security-test.ps1 -TargetNetwork "192.168.1.0/24"

# Full aggressive scan
.\security-test.ps1 -AutoDetect -FullScan

# Specify custom log directory
.\security-test.ps1 -TargetNetwork "192.168.1.0/24" -LogPath "C:\MyLogs"
```

---

### Linux/macOS (Bash)

#### Prerequisites:
- Linux (Ubuntu, CentOS, etc.) or macOS
- Bash shell
- `sudo` access
- All required tools and frameworks

#### Automated Setup (Recommended - Installs Everything):

```bash
chmod +x setup-ubuntu.sh
sudo ./setup-ubuntu.sh
```

This automatically installs:
- **Network Tools:** nmap, net-tools, iproute2, dnsutils
- **Exploitation Tools:** SQLmap, Hydra, John the Ripper, Hashcat
- **Web Scanning:** Nikto, Gobuster
- **Development:** Python3, build-essential
- **Optional:** Metasploit Framework, WPScan, Enum4linux

#### Manual Setup:

**Ubuntu/Debian:**
```bash
sudo apt-get update
sudo apt-get install -y \
    nmap \
    net-tools \
    iputils-ping \
    iproute2 \
    python3 \
    python3-pip \
    sqlmap \
    hydra \
    john \
    hashcat \
    nikto \
    gobuster
```

#### Run the script:
```bash
# Make executable
chmod +x security-test.sh

# Run with auto-detection (basic scan)
sudo ./security-test.sh

# Run with specific network
sudo ./security-test.sh "192.168.1.0/24"

# Run full aggressive Nmap scan
sudo ./security-test.sh "192.168.1.0/24" --full

# Exploit testing on single host
sudo ./security-test.sh "192.168.1.100" --exploit

# Combined: Full scan + Exploit testing
sudo ./security-test.sh "192.168.1.100" --full --exploit
```

---

## 📊 Scan Types Explained

### Basic Scan
- Ping scan to discover active hosts
- Fastest option
- Good for initial reconnaissance

### Aggressive Scan
- OS detection
- Service version detection
- All ports (1-65535)
- More detailed but slower

### Vulnerability Scan
- Uses Nmap Scripting Engine (NSE)
- Checks for known vulnerabilities
- Requires additional NSE scripts

### Service Scan
- Detailed service enumeration
- Version identification
- Port mapping

### Exploit Testing Mode (`--exploit`)
- SQL Injection testing (SQLmap)
- Default credential brute-forcing (Hydra)
- SSL/TLS weakness detection
- Web vulnerability scanning (Nikto)
- Directory enumeration (Gobuster)
- Network exploit discovery
- Password cracking prep (John/Hashcat)

---

## 🔍 What Gets Tested

### Network-Level Tests:
- WiFi network availability
- DHCP configuration
- Gateway connectivity
- DNS server configuration
- Active connections
- Open ports

### System-Level Tests:
- Firewall rules
- Running services
- Network interfaces
- Routes
- SMB shares (Windows)
- SSH availability
- Common service ports

### Security-Specific Tests:
- Vulnerability scanning with NSE
- SSL/TLS certificate checking
- Known exploit availability
- Service version vulnerabilities- ✅ **SQL Injection weaknesses**
- ✅ **Default credentials testing**
- ✅ **Web server vulnerabilities**
- ✅ **Directory traversal attempts**
- ✅ **Weak encryption detection**
- ✅ **Telnet/FTP insecure protocol detection**

---

## 🛠️ Exploitation Tools Included

### SQLmap
- Detects and exploits SQL injection vulnerabilities
- Automatic database enumeration
- Multi-threaded scanning

### Hydra
- Multi-protocol brute force tool
- Tests: SSH, FTP, HTTP, SMB, MySQL, PostgreSQL
- Default credential testing

### John the Ripper
- Password hash cracking
- Multiple hash formats supported
- Dictionary and brute force modes

### Hashcat
- GPU-accelerated password cracking
- Supports 300+ hash types
- Custom rules and masks

### Nikto
- Web server vulnerability scanner
- Detects outdated software
- Tests for dangerous files/programs

### Gobuster
- Directory and subdomain enumeration
- High-speed scanning
- Wildcard DNS support

### Nmap NSE Scripts
- CVE detection scripts
- Service exploitation checks
- Custom vulnerability scripts
---

## 📁 Output Structure

```
C:\Users\royal\OneDrive\Desktop\NEW VAPT\AutoPT\security-logs/
├── security-test_2024-01-14_120530.log           # Detailed log
├── nmap_2024-01-14_120530_basic.txt              # Nmap results
├── nmap_2024-01-14_120530_aggressive.txt         # Aggressive scan (if --full)
├── sqlmap_2024-01-14_120530.txt                  # SQL injection test results
├── hydra_ssh_2024-01-14_120530.txt               # Brute force attempts
├── ssl_192.168.1.100_443_2024-01-14_120530.txt   # SSL/TLS analysis
├── nikto_192.168.1.100_2024-01-14_120530.txt     # Web vulnerabilities
├── gobuster_192.168.1.100_2024-01-14_120530.txt  # Directory enumeration
├── john_2024-01-14_120530.txt                    # Password cracking
└── report_2024-01-14_120530.html                 # HTML summary report
```

---

## 🛠️ Advanced Usage

### Windows - Custom Settings:

```powershell
# Full scan on specific network with custom logging
$params = @{
    TargetNetwork = "10.0.0.0/24"
    FullScan = $true
    LogPath = "C:\SecurityReports"
    AutoDetect = $false
}
.\security-test.ps1 @params
```

### Linux - Exploitation Scenarios:

**Scenario 1: Quick reconnaissance**
```bash
sudo ./security-test.sh "192.168.1.0/24"
```

**Scenario 2: Full network audit**
```bash
sudo ./security-test.sh "192.168.1.0/24" --full
```

**Scenario 3: Exploit single target**
```bash
sudo ./security-test.sh "192.168.1.100" --exploit
```

**Scenario 4: Comprehensive security test**
```bash
sudo ./security-test.sh "192.168.1.100" --full --exploit
```

**Scenario 5: Test for SQL injection vulnerabilities**
```bash
sudo ./security-test.sh "192.168.1.100" --exploit
# Results saved to: ~/security-tests/sqlmap_*.txt
```

**Scenario 6: Test default credentials**
```bash
# The script tests common default credentials via Hydra
sudo ./security-test.sh "192.168.1.100" --exploit
# Results in: ~/security-tests/hydra_*.txt
```

**Scenario 7: Analyze web vulnerabilities**
```bash
sudo ./security-test.sh "192.168.1.100" --exploit
# Nikto results: ~/security-tests/nikto_*.txt
# Gobuster results: ~/security-tests/gobuster_*.txt
```

**Scenario 8: SSL/TLS security assessment**
```bash
sudo ./security-test.sh "192.168.1.100" --exploit
# SSL results: ~/security-tests/ssl_*.txt
```

---

## 📝 Compliance & Legal

### Before Testing:

1. ✅ Get written authorization from network owner
2. ✅ Document scope of assessment
3. ✅ Establish testing schedule
4. ✅ Define Rules of Engagement
5. ✅ Maintain confidentiality

### Keep Records:
- Start and end times
- Systems tested
- Findings and vulnerabilities
- Remediation actions
- Final sign-off

---

## 🎯 Exploitation Guide & Examples

### Understanding Exploit Testing Mode

The `--exploit` flag enables advanced security testing including:

| Tool | Purpose | When to Use |
|------|---------|------------|
| SQLmap | SQL Injection | Testing web applications with databases |
| Hydra | Brute Force | Testing authentication mechanisms |
| Nikto | Web Scanning | Analyzing web server vulnerabilities |
| Gobuster | Enumeration | Finding hidden directories/endpoints |
| OpenSSL | SSL/TLS Check | Verifying encryption strength |
| John/Hashcat | Password Cracking | Analyzing credential strength |

### Example 1: Web Application Security Test

```bash
# Target: Company web server
sudo ./security-test.sh "192.168.1.50" --exploit

# Results to check:
# 1. sqlmap_*.txt - SQL injection findings
# 2. nikto_*.txt - Web vulnerabilities
# 3. gobuster_*.txt - Hidden directories
# 4. ssl_*.txt - Certificate issues
```

### Example 2: Infrastructure Vulnerability Assessment

```bash
# Target: Entire subnet
sudo ./security-test.sh "192.168.1.0/24" --full

# Then test identified hosts:
sudo ./security-test.sh "192.168.1.100" --exploit
sudo ./security-test.sh "192.168.1.101" --exploit
```

### Example 3: Authentication Security Check

```bash
# Target: Server with SSH/RDP/HTTP
sudo ./security-test.sh "192.168.1.75" --exploit

# Check hydra results for:
# - Default credential success
# - Weak passwords
# - Account lockout behavior
```

### Example 4: Post-Breach Threat Hunting

```bash
# If you have password hashes from breach:
sudo ./security-test.sh "192.168.1.100" --exploit

# Check john_*.txt for:
# - Cracked passwords
# - Weak hash algorithms
# - Password reuse patterns
```

### Manual Exploitation Commands

For advanced users, run specific tools manually:

```bash
# SQL Injection testing
sudo sqlmap -u "http://192.168.1.100/login" --batch --risk=1

# Brute force specific service
sudo hydra -L users.txt -P passwords.txt ssh://192.168.1.100

# Web directory discovery
sudo gobuster dir -u http://192.168.1.100 -w /usr/share/wordlists/dirb/common.txt

# SSL/TLS certificate analysis
openssl s_client -connect 192.168.1.100:443 -showcerts

# Password hash cracking
john --wordlist=/usr/share/wordlists/rockyou.txt hashes.txt
```

---

## 🔐 Security Best Practices

After testing, ensure the following remediations:

1. **Update All Systems**
   - OS patches
   - Application updates
   - Firmware updates

2. **Network Security**
   - Close unnecessary ports
   - Configure firewalls properly
   - Implement IDS/IPS
   - Segment networks

3. **Access Control**
   - Use strong passwords
   - Implement MFA
   - Principle of least privilege
   - Regular access reviews

4. **Monitoring**
   - Enable logging
   - Monitor network traffic
   - Review logs regularly
   - Set up alerts

5. **Encryption**
   - Enable HTTPS
   - Use SSH instead of Telnet
   - Encrypt data at rest
   - Use VPN for remote access

---

## ⚠️ Common Issues & Troubleshooting

### Nmap not found:
```powershell
# Windows - Check installation
Get-Command nmap

# Linux - Install:
sudo apt-get install nmap
```

### Permission denied:
```powershell
# Windows - Run as Administrator
# Right-click PowerShell and select "Run as Administrator"

# Linux - Ensure sudo access
sudo ./security-test.sh
```

### Network not detected:
- Check WiFi is connected
- Verify network interface is active
- Try manually specifying the network:
  ```powershell
  .\security-test.ps1 -TargetNetwork "192.168.1.0/24"
  ```

### Scan taking too long:
- Use `-FullScan` parameter for parallel scanning
- Limit port range: `nmap -p 1-1000 target`
- Increase timeout values if on slow network

---

## 📊 Sample Nmap Commands

```bash
# Ping scan to find live hosts
nmap -sn 192.168.1.0/24

# Scan top 1000 ports
nmap 192.168.1.100

# Scan all ports
nmap -p- 192.168.1.100

# OS detection
nmap -O 192.168.1.100

# Service version detection
nmap -sV 192.168.1.100

# Vulnerability scan
nmap --script vuln 192.168.1.100

# Aggressive scan (OS + version + traceroute)
nmap -A 192.168.1.100

# Fast scan (limited ports)
nmap -F 192.168.1.100

# UDP scan
nmap -sU 192.168.1.100

# Stealth scan (SYN)
nmap -sS 192.168.1.100
```

---

## 📚 Resources

- [Nmap Official Documentation](https://nmap.org/book/)
- [OWASP Testing Guide](https://owasp.org/www-project-web-security-testing-guide/)
- [SQLmap Manual](http://sqlmap.org/)
- [Hydra Wiki](https://github.com/vanhauser-thc/thc-hydra)
- [John the Ripper Docs](https://www.openwall.com/john/doc/)
- [Nikto Documentation](https://github.com/sullo/nikto/wiki)
- [CEH Exam Topics](https://www.ec-council.org/)
- [Burp Suite Community](https://portswigger.net/burp/communitydownload)

---

## 🔍 Exploitation Tool Commands Reference

### SQLmap - SQL Injection Testing
```bash
# Basic web form testing
sudo sqlmap -u "http://target.com/page?id=1" --batch

# POST request testing
sudo sqlmap --data="username=admin&password=pass" -u "http://target.com/login"

# Enumerate databases
sudo sqlmap -u "http://target.com/page?id=1" --dbs

# Dump table contents
sudo sqlmap -u "http://target.com/page?id=1" -D dbname -T tablename --dump
```

### Hydra - Credential Brute Forcing
```bash
# SSH brute force
sudo hydra -l admin -P /usr/share/wordlists/rockyou.txt ssh://192.168.1.100

# HTTP basic auth
sudo hydra -l admin -P passwords.txt http-basic://192.168.1.100

# RDP brute force
sudo hydra -l Administrator -P passwords.txt rdp://192.168.1.100

# Multiple services
sudo hydra -l admin -P passwords.txt -M targets.txt ssh ftp http-basic
```

### John the Ripper - Hash Cracking
```bash
# Crack MD5 hashes
sudo john --format=raw-md5 hashes.txt

# Crack shadow file
sudo john /etc/shadow

# Show cracked passwords
sudo john --show hashes.txt

# Custom rules
sudo john --rules hashes.txt
```

### Hashcat - GPU Password Cracking
```bash
# MD5 hash cracking with GPU
sudo hashcat -m 0 hashes.txt /usr/share/wordlists/rockyou.txt

# SHA-256 hashes
sudo hashcat -m 1400 hashes.txt wordlist.txt

# NTLM (Windows)
sudo hashcat -m 1000 hashes.txt wordlist.txt

# Check cracked hashes
sudo hashcat -m 0 hashes.txt --show
```

### Nikto - Web Server Scanning
```bash
# Basic scan
sudo nikto -h http://192.168.1.100

# Specify port
sudo nikto -h 192.168.1.100 -p 8080

# Scan multiple hosts
sudo nikto -h http://192.168.1.100 http://192.168.1.101

# Save results
sudo nikto -h http://192.168.1.100 -o report.html -Format html
```

### Gobuster - Directory/Subdomain Enumeration
```bash
# Directory enumeration
sudo gobuster dir -u http://192.168.1.100 -w /usr/share/wordlists/dirb/common.txt

# Subdomain enumeration
sudo gobuster dns -d example.com -w /usr/share/wordlists/subdomains.txt

# Custom status codes
sudo gobuster dir -u http://target -w wordlist.txt -s "200,301,302"

# Fast mode
sudo gobuster dir -u http://target -w wordlist.txt -t 100
```

---

## 📞 Support & Documentation

For detailed reporting and findings:

1. Review the generated HTML report
2. Check the detailed .log files (especially exploit test files)
3. Analyze nmap output files
4. Cross-reference findings with CVE databases
5. Create remediation plan based on exploit findings

**Exploit-specific files to review:**
- `sqlmap_*.txt` - SQL injection vulnerabilities
- `hydra_*.txt` - Credential testing results
- `nikto_*.txt` - Web server vulnerabilities
- `gobuster_*.txt` - Enumerated directories
- `ssl_*.txt` - SSL/TLS certificate analysis
- `john_*.txt` / `hashcat_*.txt` - Password cracking results

---

## ✅ Compliance Checklist

- [ ] Written authorization obtained and dated
- [ ] Scope of testing clearly defined
- [ ] Testing window scheduled with stakeholders
- [ ] Test environment verified
- [ ] Backup taken before testing
- [ ] All tools installed and configured
- [ ] Script parameters reviewed
- [ ] Logging enabled and monitored
- [ ] Results securely stored
- [ ] Findings documented (including exploit results)
- [ ] Vulnerabilities remediated
- [ ] Remediation recommendations provided
- [ ] Final report delivered with action plan

---

**Last Updated:** January 2026
**Version:** 2.0 (Enhanced with Exploitation Tools)
**Status:** ✅ Authorized Use Only - Full Penetration Testing Capability

