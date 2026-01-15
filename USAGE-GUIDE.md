# AutoPT Usage Guide

## Overview

AutoPT now features **passive-first scanning** with organized output directories and automatic vulnerability detection.

## Key Features

### ✅ Organized Output Structure

All scan results are now stored in time-stamped directories:

```
~/security-tests/
└── scan_2026-01-15_141507/
    ├── security-test_2026-01-15_141507.log    # Main log file
    ├── VULNERABILITIES_2026-01-15_141507.txt  # Vulnerability report
    ├── report_2026-01-15_141507.html          # HTML report
    ├── nmap/                                   # Nmap scan results
    │   ├── nmap_2026-01-15_141507_passive.txt
    │   ├── nmap_2026-01-15_141507_passive.xml
    │   ├── nmap_2026-01-15_141507_basic.txt
    │   └── nmap_2026-01-15_141507_basic.xml
    ├── exploits/                               # Exploitation results
    │   ├── sqlmap_2026-01-15_141507.txt
    │   ├── hydra_2026-01-15_141507.txt
    │   ├── nikto_2026-01-15_141507.txt
    │   └── ssl_analysis_2026-01-15_141507.txt
    └── reports/                                # Generated reports
        └── report_2026-01-15_141507.html
```

### ✅ Scan Modes

**1. Passive Mode (DEFAULT)**
- Non-intrusive reconnaissance
- Host discovery only
- No port scanning
- Safe for production networks

```bash
./security-test.sh --passive
# or simply:
./security-test.sh
```

**2. Active/Basic Mode**
- Port scanning enabled
- Top 1000 ports
- Service version detection

```bash
./security-test.sh --active
# or
./security-test.sh --basic
```

**3. Aggressive Mode**
- Full port scan (all 65535 ports)
- OS detection
- Vulnerability scanning
- Service enumeration

```bash
./security-test.sh --aggressive
```

**4. Exploit Mode**
- All aggressive features
- Active exploitation testing
- SQL injection attempts
- Credential brute forcing
- Web vulnerability scanning

```bash
./security-test.sh --exploit
```

## Automatic Vulnerability Detection

The script now automatically detects and reports:

### 🔴 CRITICAL Vulnerabilities

- **SQL Injection** - Active database exploitation
- **SSLv2/SSLv3 Enabled** - POODLE/DROWN attacks
- **MongoDB Exposed** - Publicly accessible database
- **Redis Exposed** - No authentication
- **Default SSH Credentials** - admin/admin, root/root

### 🟠 HIGH Vulnerabilities

- **Telnet Service** - Plaintext protocol
- **SMB Exposed** - EternalBlue, SMBGhost
- **MySQL/PostgreSQL Exposed** - Database access
- **Anonymous FTP** - Unauthenticated access
- **Weak Cryptographic Ciphers** - Export-grade/NULL ciphers
- **TLS 1.0 Enabled** - Outdated protocol

### 🟡 MEDIUM Vulnerabilities

- **FTP Service** - Plaintext credentials
- **RDP Exposed** - Remote Desktop without NLA
- **Outdated Apache** - Known vulnerabilities
- **Outdated OpenSSH** - Security patches needed

### 🔵 LOW Vulnerabilities

- Configuration warnings
- Minor security improvements

## Vulnerability Report Format

When vulnerabilities are found, a detailed report is generated:

```
========================================
VULNERABILITY #1 - CRITICAL
========================================
Title: SQL Injection Vulnerability Detected
Description: SQLmap detected potential SQL injection on http://192.168.1.100:80/
Recommendation: Implement parameterized queries, input validation, and WAF protection.
Detected: 2026-01-15 14:15:07
========================================
```

## Usage Examples

### Example 1: Quick Passive Scan

```bash
# Start with passive scan (safe, non-intrusive)
./security-test.sh --passive

# Check the output directory
ls -la ~/security-tests/scan_*

# View vulnerability report
cat ~/security-tests/scan_*/VULNERABILITIES_*.txt
```

### Example 2: Full Network Assessment

```bash
# Step 1: Passive reconnaissance
./security-test.sh --passive 192.168.1.0/24

# Step 2: Active scanning (if authorized)
./security-test.sh --active 192.168.1.0/24

# Step 3: Aggressive testing (if authorized)
./security-test.sh --aggressive 192.168.1.100

# Step 4: Exploitation testing (if authorized)
./security-test.sh --exploit 192.168.1.100
```

### Example 3: Single Host Deep Dive

```bash
# Comprehensive assessment of single host
./security-test.sh --aggressive 192.168.1.50
```

## Reading Vulnerability Reports

After each scan, check for vulnerabilities:

```bash
# View all vulnerabilities found
cat ~/security-tests/scan_*/VULNERABILITIES_*.txt

# Count vulnerabilities
grep -c "VULNERABILITY #" ~/security-tests/scan_*/VULNERABILITIES_*.txt

# Filter by severity
grep "CRITICAL" ~/security-tests/scan_*/VULNERABILITIES_*.txt
grep "HIGH" ~/security-tests/scan_*/VULNERABILITIES_*.txt
```

## Command-Line Output

The script now shows **color-coded alerts** for vulnerabilities:

- 🔴 **Red** - CRITICAL vulnerabilities
- 🟠 **Orange/Yellow** - HIGH/MEDIUM vulnerabilities
- 🔵 **Blue** - LOW/INFO findings

Example output:
```
[!] CRITICAL: SQL Injection Vulnerability Detected
[!] HIGH: Telnet Service Detected
[*] MEDIUM: FTP Service Detected
[*] LOW: Outdated Apache Web Server
```

## Security Scan Workflow

### Recommended Approach

1. **Start Passive** ✅
   ```bash
   ./security-test.sh --passive
   ```
   - Identify active hosts
   - No intrusive testing
   - Review results

2. **Proceed to Active** (if authorized)
   ```bash
   ./security-test.sh --active
   ```
   - Port scanning enabled
   - Service identification
   - Check vulnerability report

3. **Go Aggressive** (if major issues found)
   ```bash
   ./security-test.sh --aggressive
   ```
   - Deep port scan
   - OS detection
   - Full vulnerability scan

4. **Exploit Testing** (only if authorized)
   ```bash
   ./security-test.sh --exploit
   ```
   - Active exploitation
   - Credential testing
   - SQL injection attempts

## Important Notes

### ⚠️ Authorization Required

- **ALWAYS** obtain written permission before scanning
- Passive scans are safer but still require authorization
- Exploit mode performs active attacks - high risk

### 📁 Output Organization

- Each scan creates a new timestamped directory
- All related files stored together
- Easy to archive and share
- No overwriting of previous scans

### 🔍 Vulnerability Detection

- Automatic analysis of scan results
- Real-time alerting during scan
- Comprehensive report generation
- Remediation guidance included

## Troubleshooting

### "Nmap not found"

```bash
# Ubuntu/Debian
sudo apt-get update
sudo apt-get install nmap

# Or run setup script
sudo ./setup-ubuntu.sh
```

### "Permission denied"

```bash
# Make script executable
chmod +x security-test.sh

# Some scans require sudo
sudo ./security-test.sh --aggressive
```

### "No vulnerabilities file created"

- This means no major vulnerabilities were detected
- Check the main log file for details
- Review nmap output files manually

## Advanced Usage

### Custom Target

```bash
# Scan specific IP
./security-test.sh --passive 192.168.1.100

# Scan IP range
./security-test.sh --active 192.168.1.0/24

# Scan multiple hosts
for ip in 192.168.1.{1..254}; do
    ./security-test.sh --passive $ip
done
```

### Scheduled Scans

```bash
# Add to crontab for daily passive scans
crontab -e

# Add this line for daily 2 AM scans
0 2 * * * /path/to/security-test.sh --passive > /dev/null 2>&1
```

### Export Results

```bash
# Compress scan directory
SCAN_DIR=$(ls -td ~/security-tests/scan_* | head -1)
tar -czf security_scan_$(date +%Y%m%d).tar.gz "$SCAN_DIR"

# Email vulnerability report
mail -s "Security Scan Results" admin@example.com < "$SCAN_DIR/VULNERABILITIES_*.txt"
```

## Summary

✅ **Passive-first** approach for safety
✅ **Organized outputs** in timestamped directories
✅ **Automatic vulnerability** detection and reporting
✅ **Color-coded alerts** for easy identification
✅ **Comprehensive remediation** guidance
✅ **Multiple scan modes** for different needs

Always start with `--passive` mode to safely assess your network!
