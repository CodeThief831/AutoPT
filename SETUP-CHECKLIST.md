# Complete Setup & Execution Checklist

## Pre-Testing Checklist

### Legal & Authorization
- [ ] Written authorization obtained from system owner
- [ ] Authorization letter/email saved and dated
- [ ] Scope of testing clearly documented
- [ ] Testing timeline defined and approved
- [ ] Rules of Engagement (RoE) established
- [ ] Confidentiality agreement in place
- [ ] Escalation procedures defined
- [ ] Approval for exploit testing obtained (separate from basic scanning)

### System Preparation
- [ ] Backup of critical systems completed
- [ ] All tested systems documented
- [ ] Test schedules coordinated with stakeholders
- [ ] Maintenance windows scheduled
- [ ] Rollback plans documented
- [ ] Contact information for incident response team available

### Tool Setup (Windows)

#### Step 1: Install Nmap
```powershell
# Download from https://nmap.org/download.html
# Or use Chocolatey
choco install nmap

# Verify installation
nmap --version
```

#### Step 2: Run Script
```powershell
# Open PowerShell as Administrator
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process -Force
.\security-test.ps1 -AutoDetect

# Logs will be in: C:\Users\royal\OneDrive\Desktop\NEW VAPT\AutoPT\security-logs
```

### Tool Setup (Ubuntu/Linux)

#### Step 1: Run Setup Script
```bash
cd ~/Desktop/NEW\ VAPT/AutoPT
chmod +x setup-ubuntu.sh
sudo ./setup-ubuntu.sh
```

#### Step 2: Run Security Tests
```bash
chmod +x security-test.sh
sudo ./security-test.sh

# With exploit mode
sudo ./security-test.sh "192.168.1.100" --exploit
```

---

## Testing Execution

### Phase 1: Reconnaissance (Day 1)

**Basic Network Scanning**
```bash
# Windows
.\security-test.ps1 -AutoDetect

# Linux
sudo ./security-test.sh
```

**Tasks:**
- [ ] Network topology mapped
- [ ] Active hosts identified
- [ ] Operating systems detected
- [ ] Services enumerated
- [ ] Open ports documented
- [ ] Firewall rules noted

**Expected Duration:** 30-60 minutes

**Check Results:**
- [ ] Review `security-test_*.log`
- [ ] Check `nmap_*.txt`
- [ ] Verify `report_*.html`

---

### Phase 2: Vulnerability Assessment (Day 2)

**Full Network Scan**
```bash
# Windows
.\security-test.ps1 -AutoDetect -FullScan

# Linux
sudo ./security-test.sh "192.168.1.0/24" --full
```

**Tasks:**
- [ ] All ports scanned (1-65535)
- [ ] Service versions detected
- [ ] Vulnerability database checked
- [ ] Known CVEs identified
- [ ] Misconfigurations noted
- [ ] Weak services documented

**Expected Duration:** 2-4 hours

**Check Results:**
- [ ] CVE identifications in logs
- [ ] Service vulnerability assessments
- [ ] Configuration issues noted

---

### Phase 3: Exploitation Testing (Day 3)

**WARNING: Only run with explicit written authorization**

**Run Exploit Suite**
```bash
# Windows: Not available (see Linux for equivalent)

# Linux - Single host
sudo ./security-test.sh "192.168.1.100" --exploit

# Linux - Full network + exploits
sudo ./security-test.sh "192.168.1.0/24" --full --exploit
```

**Tasks (Testing Each Vulnerability):**
- [ ] SQL Injection testing completed
- [ ] Default credentials verified
- [ ] Authentication bypass tested
- [ ] File upload vulnerability checked
- [ ] XXE/SSRF vulnerability tested
- [ ] Password strength evaluated
- [ ] Encryption weaknesses identified

**Expected Duration:** 4-8 hours

**Check Results:**
- [ ] `sqlmap_*.txt` - SQL injection findings
- [ ] `hydra_*.txt` - Credential testing results
- [ ] `nikto_*.txt` - Web vulnerabilities
- [ ] `gobuster_*.txt` - Directory discovery
- [ ] `ssl_*.txt` - SSL/TLS issues
- [ ] `john_*.txt` - Password cracking results

---

### Phase 4: Analysis & Reporting (Day 4)

**Review All Findings**
```bash
# View all results
cd ~/security-tests
ls -la

# Examine specific findings
grep -i "vulnerability\|critical\|high" security-test_*.log
```

**Tasks:**
- [ ] All vulnerabilities classified by severity
- [ ] CVSS scores calculated
- [ ] Business impact assessed
- [ ] Affected systems documented
- [ ] Exploitation difficulty noted
- [ ] Remediation options identified

**Create Findings Matrix:**

| Vulnerability | Severity | Affected System | Exploited | Remediation |
|---|---|---|---|---|
| SQL Injection | Critical | 192.168.1.100 | Yes | Parameterized queries |
| Weak SSH | High | 192.168.1.101 | Yes | SSH key auth only |
| Outdated PHP | High | 192.168.1.100 | Yes | Upgrade to 8.1 |

---

## Post-Testing Checklist

### Immediate Actions (Day 4)
- [ ] All testing stopped
- [ ] Systems verified operational
- [ ] No permanent damage confirmed
- [ ] Logs secured
- [ ] Results backed up
- [ ] Critical findings escalated
- [ ] Emergency patching started (if needed)

### Report Generation (Day 5-7)
- [ ] Executive summary created
- [ ] Detailed findings documented
- [ ] CVSS scores calculated
- [ ] Risk assessment completed
- [ ] Remediation roadmap created
- [ ] Timeline for fixes established
- [ ] Success metrics defined

### Report Contents

1. **Executive Summary**
   - Testing objectives
   - Key findings summary
   - Overall risk rating
   - Top 3 recommendations

2. **Detailed Findings**
   - Each vulnerability documented
   - Proof of concept
   - Screenshots/logs
   - Step-by-step reproduction

3. **Impact Assessment**
   - Severity classification
   - Business impact
   - Affected assets
   - Potential damage

4. **Remediation Plan**
   - Specific fixes per vulnerability
   - Priority order
   - Estimated effort
   - Timeline
   - Verification method

5. **Supporting Documentation**
   - Logs and evidence
   - Tool output
   - Network topology
   - System inventory

### Sign-Off & Delivery
- [ ] Report reviewed by manager
- [ ] Client notified of findings
- [ ] Report delivered securely
- [ ] Remediation timeline agreed
- [ ] Follow-up testing scheduled
- [ ] Documentation archived

---

## Remediation Verification

### Schedule: 30 days post-initial testing

**Re-Testing Process**
```bash
# Run tests again on remediated systems
sudo ./security-test.sh "192.168.1.100"
sudo ./security-test.sh "192.168.1.100" --exploit
```

**Verification Tasks:**
- [ ] All critical findings remediated
- [ ] High severity items addressed
- [ ] No new vulnerabilities introduced
- [ ] Performance impact assessed
- [ ] Functionality verified
- [ ] Tests documented
- [ ] Certificate of remediation issued

**Success Criteria:**
- CRITICAL findings: 0
- HIGH findings: < 5
- MEDIUM findings: < 10
- All remediations verified and tested

---

## File Organization

### Windows

```
C:\Users\royal\OneDrive\Desktop\NEW VAPT\AutoPT\
├── security-test.ps1              # Main script
├── README.md                       # Full documentation
├── QUICK-START.md                  # Quick reference
├── requirements.txt                # Dependencies
├── setup-ubuntu.sh                 # Ubuntu setup script
├── security-test.sh                # Linux/Mac script
├── EXPLOITATION-GUIDE.md           # Exploitation details
├── UBUNTU-SETUP.md                 # Ubuntu guide
└── security-logs/                  # Results directory
    ├── security-test_*.log
    ├── nmap_*.txt
    ├── sqlmap_*.txt
    ├── hydra_*.txt
    └── report_*.html
```

### Linux

```
~/AutoPT/
├── security-test.sh
├── setup-ubuntu.sh
├── quick-install.sh
├── README.md
├── QUICK-START.md
├── UBUNTU-SETUP.md
├── EXPLOITATION-GUIDE.md
└── security-logs/
    └── [All test results]
```

---

## Common Issues & Solutions

### Windows: Script Won't Run
```powershell
# Issue: Execution policy
# Solution:
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process -Force

# Issue: Nmap not found
# Solution:
choco install nmap
# Or install from https://nmap.org/download.html
```

### Linux: Permission Denied
```bash
# Solution:
chmod +x security-test.sh
chmod +x setup-ubuntu.sh
sudo ./security-test.sh
```

### Linux: Tools Not Found
```bash
# Solution:
sudo ./setup-ubuntu.sh
# Or manual install:
sudo apt-get update
sudo apt-get install -y nmap sqlmap hydra nikto
```

### Slow Scan Performance
```bash
# Windows: Use basic scan instead of FullScan
.\security-test.ps1 -AutoDetect  # (without -FullScan)

# Linux: Limit network range
sudo ./security-test.sh "192.168.1.100"  # Single IP instead of subnet
```

---

## Key Metrics & Measurements

### Scanning Metrics
- **Host Discovery Rate:** ___ hosts found / ___ expected
- **Service Detection Accuracy:** ___ services detected
- **False Positive Rate:** ___ % (document)
- **Average Scan Time:** ___ minutes

### Exploitation Metrics
- **Vulnerabilities Found:** ___ total
  - CRITICAL: ___
  - HIGH: ___
  - MEDIUM: ___
  - LOW: ___

### Remediation Metrics
- **Time to Patch:** ___ days average
- **Remediation Success Rate:** ___ %
- **Re-test Confirmation:** ___ successful

---

## Security Certifications Compliance

### CEH (Certified Ethical Hacker)
- ✅ Reconnaissance phase documented
- ✅ Vulnerability assessment completed
- ✅ Exploitation techniques documented
- ✅ Reporting standards followed

### OSCP-style Assessment
- ✅ Manual testing techniques used
- ✅ Evidence properly documented
- ✅ Detailed exploitation notes
- ✅ Clear proof of concept provided

### PenTest+ Alignment
- ✅ Scope clearly defined
- ✅ Pre-engagement planning complete
- ✅ Tests executed systematically
- ✅ Comprehensive reporting provided

---

## Backup & Archival

### Create Test Archive
```bash
# Windows
7z a -tzip "Security-Test_$(Get-Date -f 'yyyyMMdd_HHmmss').zip" security-logs/

# Linux
tar -czf "security-test-$(date +%Y%m%d_%H%M%S).tar.gz" ~/security-tests/
```

### Archive Contents
- [ ] All log files
- [ ] HTML reports
- [ ] Tool output
- [ ] Screenshots
- [ ] Written authorization
- [ ] RoE document
- [ ] This checklist (completed)

### Storage
- [ ] Encrypted drive (USB/external)
- [ ] Secure folder (ACL protected)
- [ ] Cloud storage (encrypted backup)
- [ ] Archive server (long-term storage)

---

## Final Sign-Off

**Testing Completed By:**
- Name: ___________________________
- Date: ____________________________
- Authorization Level: ______________

**Reviewed By:**
- Name: ___________________________
- Date: ____________________________
- Title: ____________________________

**Approved By:**
- Name: ___________________________
- Date: ____________________________
- Title: ____________________________

**Notes:**
```
_____________________________________________________________________________
_____________________________________________________________________________
_____________________________________________________________________________
```

---

**Document Version:** 1.0
**Last Updated:** January 2026
**Status:** Ready for Authorized Testing

