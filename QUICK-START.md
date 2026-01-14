# Quick Start Guide - Security Testing Script

## Windows Quick Start (PowerShell)

### 1️⃣ First Time Setup
```powershell
# Open PowerShell as Administrator
# Navigate to script directory
cd C:\Users\royal\OneDrive\Desktop\NEW VAPT\AutoPT

# Allow script execution
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process -Force

# Verify Nmap is installed
nmap --version
```

### 2️⃣ Run Auto-Detection (Easiest)
```powershell
.\security-test.ps1 -AutoDetect
```
This will:
- Auto-detect your IP address
- Calculate network subnet
- Run security assessments on local network
- Generate reports in `security-logs` folder

### 3️⃣ Run Full Security Scan
```powershell
.\security-test.ps1 -AutoDetect -FullScan
```
This adds:
- Aggressive nmap scan
- Vulnerability checks
- Service enumeration
- Longer runtime (~10-30 minutes)

### 4️⃣ Specify Target Network
```powershell
.\security-test.ps1 -TargetNetwork "192.168.1.0/24"
```

### 5️⃣ Custom Log Location
```powershell
.\security-test.ps1 -AutoDetect -LogPath "C:\My\Custom\Path"
```

---

## Linux/macOS Quick Start (Bash)

### 1️⃣ First Time Setup
```bash
# Navigate to script
cd ~/Desktop/NEW\ VAPT/AutoPT

# Make executable
chmod +x security-test.sh

# Verify Nmap is installed
nmap --version

# If not installed:
# Ubuntu: sudo apt-get install nmap
# macOS: brew install nmap
```

### 2️⃣ Run Auto-Detection
```bash
sudo ./security-test.sh
```

### 3️⃣ Specify Target
```bash
sudo ./security-test.sh "192.168.1.0/24"
```

### 4️⃣ Full Aggressive Scan
```bash
sudo ./security-test.sh "192.168.1.0/24" --full
```

---

## 📊 Understanding Output

### Log Files Created:
```
security-logs/
├── security-test_2024-01-14_120530.log  ← Main log (read this first)
├── nmap_*.txt                           ← Nmap raw output
└── report_*.html                        ← Pretty HTML report
```

### What to Look For:

**🔴 CRITICAL (Immediate Action Required):**
- Open RDP (port 3389) on non-DMZ systems
- Default credentials still active
- Critical CVE vulnerabilities
- Unpatched systems

**🟠 HIGH (Urgent Fix):**
- SSH accessible from internet (22)
- SMB shares exposed (445, 139)
- SQL Server on network (3306, 5432)
- Services with known vulnerabilities

**🟡 MEDIUM (Schedule Fix):**
- Firewall gaps
- Unnecessary services enabled
- Outdated software versions
- Weak SSL/TLS config

**🔵 LOW (Review & Plan):**
- Service information disclosure
- Banner grabbing results
- Configuration recommendations

---

## 🎯 Quick Scan Comparison

| Scan Type | Speed | Detail | Use Case |
|-----------|-------|--------|----------|
| Auto-Detect | Fast | Medium | Initial assessment |
| Basic | 5-10 min | Low | Quick check |
| Aggressive | 20-30 min | High | Detailed findings |
| Full Scan | 30-60 min | Very High | Comprehensive audit |

---

## 🔍 Manual Nmap Checks

If you want to run specific nmap commands:

```bash
# Find all live hosts on network
nmap -sn 192.168.1.0/24

# Check specific ports on one host
nmap -p 22,80,443,3389 192.168.1.100

# Service version detection
nmap -sV 192.168.1.100

# OS detection
nmap -O 192.168.1.100

# Check for vulnerabilities
nmap --script vuln 192.168.1.100

# Save results to file
nmap -oN results.txt 192.168.1.0/24
```

---

## ⚡ Pro Tips

### Tip 1: Run in Background (Windows)
```powershell
# Run scan and let it continue
Start-Job -ScriptBlock {
    .\security-test.ps1 -AutoDetect -FullScan
}
```

### Tip 2: Run in Background (Linux)
```bash
# Run in background
nohup sudo ./security-test.sh "192.168.1.0/24" --full &
```

### Tip 3: Filter Results
```powershell
# Get only OPEN ports from nmap output
Select-String "Ports:" security-logs/*.txt
```

### Tip 4: Email Results
```powershell
# After scan completes
$Report = Get-Content security-logs/report_*.html
Send-MailMessage -From "you@example.com" -To "recipient@example.com" -Subject "Security Report" -Body $Report -SmtpServer "smtp.example.com"
```

---

## 🚨 Common Issues

### Script won't run?
```powershell
# Check execution policy
Get-ExecutionPolicy

# Temporarily allow (only once)
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process -Force
```

### Nmap not found?
```powershell
# Install via Chocolatey
choco install nmap

# Or manually from: https://nmap.org/download.html
```

### Takes too long?
```powershell
# Use basic scan instead of -FullScan parameter
.\security-test.ps1 -TargetNetwork "192.168.1.0/24"
```

### No results in logs?
```powershell
# Check log directory exists
Test-Path "C:\Users\royal\OneDrive\Desktop\NEW VAPT\AutoPT\security-logs"

# Check for output
Get-ChildItem "C:\Users\royal\OneDrive\Desktop\NEW VAPT\AutoPT\security-logs"
```

---

## 📋 Pre-Test Checklist

Before running tests:

- [ ] Have authorization in writing
- [ ] Know what network you're testing
- [ ] Nmap is installed
- [ ] Running as Administrator/with sudo
- [ ] Backup important data
- [ ] Notify network/security team
- [ ] Document expected findings

---

## 📄 After Testing

1. **Review Results**
   - Open the HTML report
   - Check the detailed log file
   - Identify critical issues

2. **Prioritize Findings**
   - Critical: Fix immediately
   - High: Fix within 1-2 weeks
   - Medium: Plan for next month
   - Low: Review and schedule

3. **Remediate**
   - Patch systems
   - Close ports
   - Update configurations
   - Verify fixes

4. **Document**
   - Save all reports
   - Keep authorization letter
   - Document fixes applied
   - Schedule re-testing

---

## 🔗 Quick Links

- **Nmap Docs:** https://nmap.org/book/
- **CVSS Calculator:** https://www.first.org/cvss/calculator/3.1
- **CVE Search:** https://cve.mitre.org/
- **Shodan:** https://www.shodan.io/
- **Have I Been Pwned:** https://haveibeenpwned.com/

---

## 📞 Need Help?

1. Check README.md for full documentation
2. Review script comments
3. Check nmap output files
4. See detailed logs in security-logs/

---

**Remember:** Always get authorization before testing! ⚠️

