#!/bin/bash

# ============================================================================
# WiFi Security Testing & Assessment Script (Linux/Ubuntu/MacOS)
# ============================================================================
# PURPOSE: Authorized penetration testing and security assessment
# REQUIREMENTS: sudo privileges, nmap, and standard Unix tools
# INSTALLATION: chmod +x setup-ubuntu.sh && sudo ./setup-ubuntu.sh
# DISCLAIMER: Only run this script on networks and devices you own or have
#             explicit written permission to test. Unauthorized access is illegal.
# ============================================================================

set +e  # Don't exit on error - we want to continue with available tools

# ============================================================================
# CONFIGURATION
# ============================================================================

LOG_DIR="${HOME}/security-tests"
TIMESTAMP=$(date +%Y-%m-%d_%H%M%S)
LOG_FILE="${LOG_DIR}/security-test_${TIMESTAMP}.log"
REPORT_FILE="${LOG_DIR}/report_${TIMESTAMP}.html"

# Create logs directory
mkdir -p "$LOG_DIR"

# ============================================================================
# LOGGING FUNCTION
# ============================================================================

log_message() {
    local message="$1"
    local level="${2:-INFO}"
    local log_entry="[$(date '+%Y-%m-%d %H:%M:%S')] [$level] $message"
    
    echo "$log_entry"
    echo "$log_entry" >> "$LOG_FILE"
}

# ============================================================================
# DEPENDENCY CHECK
# ============================================================================

check_dependencies() {
    local missing_tools=()
    
    # Check for required tools
    local required_tools=("nmap" "ip" "grep" "awk" "sed")
    
    for tool in "${required_tools[@]}"; do
        if ! command -v "$tool" &> /dev/null; then
            missing_tools+=("$tool")
            log_message "✗ Missing: $tool" "WARNING"
        else
            log_message "✓ Found: $tool" "SUCCESS"
        fi
    done
    
    # Check for optional tools
    local optional_tools=("nmcli" "iwconfig" "ss" "systemctl" "openssl")
    
    for tool in "${optional_tools[@]}"; do
        if command -v "$tool" &> /dev/null; then
            log_message "✓ Available (optional): $tool" "SUCCESS"
        else
            log_message "⚠ Optional tool not found: $tool" "WARNING"
        fi
    done
    
    # If critical tools are missing, provide installation help
    if [ ${#missing_tools[@]} -gt 0 ]; then
        log_message "ERROR: Missing critical tools: ${missing_tools[*]}" "ERROR"
        log_message "Please run the setup script: sudo ./setup-ubuntu.sh" "ERROR"
        log_message "Or install manually:" "ERROR"
        log_message "  sudo apt-get update && sudo apt-get install -y nmap iproute2 grep sed" "ERROR"
        exit 1
    fi
}

detect_local_ip() {
    log_message "Detecting local IP address..." "INFO"
    
    # Try multiple methods for cross-platform compatibility
    local local_ip=""
    
    # For Linux
    if command -v ip &> /dev/null; then
        local_ip=$(ip -4 addr show | grep -oP '(?<=inet\s)\d+(\.\d+){3}' | grep -v 127.0.0.1 | head -1)
    # For macOS
    elif command -v ifconfig &> /dev/null; then
        local_ip=$(ifconfig | grep "inet " | grep -v 127.0.0.1 | awk '{print $2}' | head -1)
    fi
    
    if [ -n "$local_ip" ]; then
        log_message "Local IP detected: $local_ip" "SUCCESS"
        echo "$local_ip"
    else
        log_message "Could not detect local IP" "WARNING"
        return 1
    fi
}

detect_gateway() {
    log_message "Detecting default gateway..." "INFO"
    
    local gateway=""
    
    if command -v ip &> /dev/null; then
        gateway=$(ip route | grep default | awk '{print $3}' | head -1)
    elif command -v route &> /dev/null; then
        gateway=$(route -n | grep 'UG' | awk '{print $2}' | head -1)
    fi
    
    if [ -n "$gateway" ]; then
        log_message "Default gateway: $gateway" "SUCCESS"
        echo "$gateway"
    else
        log_message "Could not detect gateway" "WARNING"
        return 1
    fi
}

detect_network_interface() {
    log_message "Detecting network interface..." "INFO"
    
    local interface=""
    
    if command -v ip &> /dev/null; then
        interface=$(ip route | grep default | awk '{print $5}' | head -1)
    elif command -v ifconfig &> /dev/null; then
        interface=$(ifconfig | grep "status: active" -B1 | head -1 | awk '{print $1}')
    fi
    
    if [ -n "$interface" ]; then
        log_message "Network interface detected: $interface" "SUCCESS"
        echo "$interface"
    else
        log_message "Could not detect network interface" "WARNING"
        return 1
    fi
}

get_network_info() {
    log_message "Gathering network information..." "INFO"
    
    if command -v ip &> /dev/null; then
        ip addr show
        ip route show
    elif command -v ifconfig &> /dev/null; then
        ifconfig
    fi
}

# ============================================================================
# NMAP FUNCTIONS
# ============================================================================

check_nmap() {
    log_message "Checking for Nmap installation..." "INFO"
    
    if command -v nmap &> /dev/null; then
        local nmap_version=$(nmap --version | head -1)
        log_message "Nmap found: $nmap_version" "SUCCESS"
        return 0
    else
        log_message "Nmap not found. Please install Nmap:" "ERROR"
        log_message "  Ubuntu/Debian: sudo apt-get install nmap" "INFO"
        log_message "  CentOS/RHEL: sudo yum install nmap" "INFO"
        log_message "  macOS: brew install nmap" "INFO"
        return 1
    fi
}

run_nmap_scan() {
    local target="$1"
    local scan_type="${2:-basic}"
    local nmap_log="${LOG_DIR}/nmap_${TIMESTAMP}_${scan_type}.txt"
    
    log_message "Starting Nmap scan on target: $target (Type: $scan_type)" "SCAN"
    
    case "$scan_type" in
        basic)
            log_message "Running basic ping scan..." "INFO"
            sudo nmap -sn "$target" -oG "$nmap_log" 2>&1 || true
            ;;
        aggressive)
            log_message "Running aggressive scan (OS detection, service version)..." "INFO"
            sudo nmap -A -p- "$target" -oG "$nmap_log" 2>&1 || true
            ;;
        vuln)
            log_message "Running vulnerability scan..." "INFO"
            sudo nmap --script vuln "$target" -oG "$nmap_log" 2>&1 || true
            ;;
        services)
            log_message "Scanning for running services..." "INFO"
            sudo nmap -sV "$target" -p 1-65535 -oG "$nmap_log" 2>&1 || true
            ;;
    esac
    
    log_message "Nmap scan completed. Results saved to: $nmap_log" "SUCCESS"
}

# ============================================================================
# SECURITY ASSESSMENT FUNCTIONS
# ============================================================================

check_wifi_networks() {
    log_message "Scanning for WiFi networks..." "SCAN"
    
    if command -v nmcli &> /dev/null; then
        nmcli device wifi list
    elif command -v iwconfig &> /dev/null; then
        iwconfig
    elif command -v airport &> /dev/null; then
        /System/Library/PrivateFrameworks/Apple80211.framework/Versions/Current/Resources/airport -s
    else
        log_message "Could not detect WiFi scanning tool" "WARNING"
    fi
}

check_listening_ports() {
    log_message "Checking for listening ports..." "SCAN"
    
    if command -v ss &> /dev/null; then
        ss -tlnp 2>/dev/null || ss -tln
    else
        netstat -tlnp 2>/dev/null || netstat -tln
    fi
}

check_established_connections() {
    log_message "Checking established connections..." "SCAN"
    
    if command -v ss &> /dev/null; then
        ss -tnp | grep ESTAB
    else
        netstat -tnp 2>/dev/null | grep ESTABLISHED || netstat -tn | grep ESTABLISHED
    fi
}

check_dns_config() {
    log_message "Checking DNS configuration..." "INFO"
    
    if [ -f /etc/resolv.conf ]; then
        cat /etc/resolv.conf
    fi
}

check_firewall_status() {
    log_message "Checking firewall status..." "INFO"
    
    # Linux
    if command -v ufw &> /dev/null; then
        sudo ufw status verbose 2>/dev/null || true
    elif command -v firewall-cmd &> /dev/null; then
        sudo firewall-cmd --list-all 2>/dev/null || true
    fi
    
    # macOS
    if command -v defaults &> /dev/null; then
        defaults read /Library/Preferences/com.apple.alf globalstate 2>/dev/null || true
    fi
}

check_ssl_certificates() {
    log_message "Checking SSL/TLS certificates..." "SCAN"
    
    # This is a basic check - would need more sophisticated implementation
    if [ -d /etc/ssl/certs ]; then
        ls -la /etc/ssl/certs | wc -l
    fi
}

check_running_services() {
    log_message "Checking running services..." "SCAN"
    
    if command -v systemctl &> /dev/null; then
        systemctl list-units --type=service --state=running
    else
        ps aux
    fi
}

# ============================================================================
# REPORT GENERATION
# ============================================================================

generate_html_report() {
    log_message "Generating HTML report..." "INFO"
    
    cat > "$REPORT_FILE" << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Security Assessment Report</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background-color: #f5f5f5; }
        .header { background-color: #2c3e50; color: white; padding: 20px; border-radius: 5px; }
        .section { background-color: white; margin: 20px 0; padding: 15px; border-left: 4px solid #3498db; }
        .alert { color: #e74c3c; font-weight: bold; }
        .success { color: #27ae60; font-weight: bold; }
        .warning { color: #f39c12; font-weight: bold; }
        table { width: 100%; border-collapse: collapse; }
        th, td { padding: 10px; text-align: left; border-bottom: 1px solid #ddd; }
        th { background-color: #ecf0f1; }
    </style>
</head>
<body>
    <div class="header">
        <h1>Security Assessment Report</h1>
        <p>Generated: $(date '+%Y-%m-%d %H:%M:%S')</p>
        <p><strong>DISCLAIMER:</strong> This report is for authorized security testing only.</p>
    </div>
    
    <div class="section">
        <h2>Executive Summary</h2>
        <p>Security assessment completed on: $(date)</p>
    </div>
    
    <div class="section">
        <h2>System Information</h2>
        <ul>
            <li>OS: $(uname -a)</li>
            <li>Date: $(date)</li>
        </ul>
    </div>
    
    <div class="section">
        <h2>Recommendations</h2>
        <ul>
            <li>Keep all systems and software updated with security patches</li>
            <li>Use strong, unique passwords for all accounts</li>
            <li>Enable Multi-Factor Authentication (MFA) where possible</li>
            <li>Configure firewall rules appropriately</li>
            <li>Disable unnecessary services and ports</li>
            <li>Use encrypted communication protocols (HTTPS, SSH)</li>
            <li>Regular security assessments and penetration testing</li>
            <li>Implement intrusion detection systems (IDS)</li>
            <li>Regular backup and disaster recovery planning</li>
        </ul>
    </div>
</body>
</html>
EOF
    
    log_message "HTML report generated: $REPORT_FILE" "SUCCESS"
}

# ============================================================================
# EXPLOIT & VULNERABILITY TESTING FUNCTIONS
# ============================================================================

test_sql_injection() {
    local target="$1"
    log_message "Testing for SQL Injection vulnerabilities..." "SCAN"
    
    if command -v sqlmap &> /dev/null; then
        local sqlmap_log="${LOG_DIR}/sqlmap_${TIMESTAMP}.txt"
        log_message "Running SQLmap on $target..." "INFO"
        
        # Test common HTTP ports
        for port in 80 8080 8000 3000; do
            if nc -z -w 1 "$target" "$port" 2>/dev/null; then
                log_message "Found open HTTP service on port $port" "ALERT"
                sqlmap -u "http://$target:$port/" --batch --risk=1 --level=1 -oG "$sqlmap_log" 2>&1 || true
            fi
        done
    else
        log_message "SQLmap not installed. Install with: sudo apt-get install sqlmap" "WARNING"
    fi
}

test_default_credentials() {
    local target="$1"
    log_message "Testing for default credentials..." "SCAN"
    
    # Common services with default credentials
    local services=(
        "22:admin:admin"
        "23:admin:admin"
        "3306:root:root"
        "3389:administrator:password"
        "5900:admin:admin"
    )
    
    if command -v hydra &> /dev/null; then
        log_message "Running Hydra for credential testing..." "INFO"
        
        for service in "${services[@]}"; do
            IFS=":" read -r port user pass <<< "$service"
            
            if nc -z -w 1 "$target" "$port" 2>/dev/null; then
                log_message "Testing default credentials on port $port..." "ALERT"
                
                # Test SSH
                if [ "$port" = "22" ]; then
                    hydra -l "$user" -p "$pass" -s "$port" ssh://"$target" -t 1 -o "${LOG_DIR}/hydra_ssh_${TIMESTAMP}.txt" 2>&1 || true
                fi
            fi
        done
    else
        log_message "Hydra not installed. Install with: sudo apt-get install hydra" "WARNING"
    fi
}

test_weak_ssl() {
    local target="$1"
    log_message "Testing SSL/TLS configuration..." "SCAN"
    
    # Test for SSL/TLS on common ports
    local ssl_ports=(443 8443 9443)
    
    for port in "${ssl_ports[@]}"; do
        if nc -z -w 1 "$target" "$port" 2>/dev/null; then
            log_message "Found SSL/TLS service on port $port" "ALERT"
            
            # Get certificate information
            echo | openssl s_client -connect "$target:$port" 2>/dev/null | \
            openssl x509 -noout -text 2>/dev/null >> "${LOG_DIR}/ssl_${target}_${port}_${TIMESTAMP}.txt" || true
            
            # Check SSL version and ciphers
            openssl s_client -connect "$target:$port" -cipher 'ALL' < /dev/null 2>&1 | \
            grep "Cipher" >> "${LOG_DIR}/ssl_ciphers_${TIMESTAMP}.txt" || true
            
            log_message "SSL certificate info saved to: ${LOG_DIR}/ssl_${target}_${port}_${TIMESTAMP}.txt" "INFO"
        fi
    done
}

test_web_vulnerabilities() {
    local target="$1"
    log_message "Testing web server vulnerabilities with Nikto..." "SCAN"
    
    if command -v nikto &> /dev/null; then
        local nikto_log="${LOG_DIR}/nikto_${target}_${TIMESTAMP}.txt"
        
        log_message "Running Nikto scan on $target..." "INFO"
        nikto -h "http://$target" -o "$nikto_log" -Format csv 2>&1 || true
        
        log_message "Nikto results saved to: $nikto_log" "SUCCESS"
    else
        log_message "Nikto not installed. Install with: sudo apt-get install nikto" "WARNING"
    fi
}

test_directory_traversal() {
    local target="$1"
    log_message "Testing for directory traversal..." "SCAN"
    
    if command -v gobuster &> /dev/null; then
        local gobuster_log="${LOG_DIR}/gobuster_${target}_${TIMESTAMP}.txt"
        
        log_message "Running Gobuster for directory enumeration on $target..." "INFO"
        gobuster dir -u "http://$target/" -w /usr/share/wordlists/dirb/common.txt -o "$gobuster_log" 2>&1 || true
        
        log_message "Gobuster results saved to: $gobuster_log" "SUCCESS"
    else
        log_message "Gobuster not installed. Install with: sudo apt-get install gobuster" "WARNING"
    fi
}

test_password_cracking() {
    local hash_file="$1"
    log_message "Testing password cracking capabilities..." "SCAN"
    
    if command -v john &> /dev/null; then
        log_message "Using John the Ripper for password cracking..." "INFO"
        john --format=raw-md5 --show "$hash_file" 2>&1 | tee -a "${LOG_DIR}/john_${TIMESTAMP}.txt" || true
    fi
    
    if command -v hashcat &> /dev/null; then
        log_message "Hashcat available for GPU-accelerated cracking" "INFO"
        log_message "Usage: hashcat -m 0 hashes.txt wordlist.txt" "INFO"
    fi
}

test_network_exploits() {
    local target="$1"
    log_message "Testing for common network exploits..." "SCAN"
    
    # Test for common misconfigurations
    log_message "Checking for anonymous FTP..." "INFO"
    if nc -z -w 1 "$target" 21 2>/dev/null; then
        log_message "FTP port open on $target" "ALERT"
        echo "open $target 21" | ftp -n 2>&1 >> "${LOG_DIR}/ftp_scan_${TIMESTAMP}.txt" || true
    fi
    
    # Test for SNMP
    log_message "Checking for SNMP..." "INFO"
    if nc -z -w 1 "$target" 161 2>/dev/null; then
        log_message "SNMP port open on $target" "ALERT"
    fi
    
    # Test for Telnet
    log_message "Checking for Telnet..." "INFO"
    if nc -z -w 1 "$target" 23 2>/dev/null; then
        log_message "Telnet port open (INSECURE) on $target" "ALERT"
    fi
}

run_full_exploit_suite() {
    local target="$1"
    log_message "Running full exploit testing suite on $target..." "ALERT"
    
    test_sql_injection "$target"
    test_default_credentials "$target"
    test_weak_ssl "$target"
    test_web_vulnerabilities "$target"
    test_directory_traversal "$target"
    test_network_exploits "$target"
    
    log_message "Exploit testing suite completed" "SUCCESS"
}

# ============================================================================
# MAIN EXECUTION
# ============================================================================

main() {
    echo "========================================"
    echo "WiFi Security Testing Script"
    echo "========================================"
    
    log_message "========================================" "HEADER"
    log_message "WiFi Security Testing Script Started" "HEADER"
    log_message "========================================" "HEADER"
    
    # Check for required dependencies
    log_message "Checking dependencies..." "INFO"
    check_dependencies
    
    # Authorization check
    log_message "REMINDER: Ensure you have written authorization to test this network!" "ALERT"
    
    # Check if exploit mode is requested
    local exploit_mode=false
    if [ "$2" = "--exploit" ]; then
        exploit_mode=true
        log_message "Running in EXPLOIT MODE" "ALERT"
    fi
    
    # Check for root privileges
    if [ "$EUID" -ne 0 ] && ! sudo -n true 2>/dev/null; then
        log_message "This script requires sudo privileges for some operations" "WARNING"
    fi
    
    # Auto-detection
    log_message "Running network auto-detection..." "INFO"
    
    detect_local_ip || true
    detect_gateway || true
    detect_network_interface || true
    
    # Network information
    log_message "Gathering network information..." "INFO"
    get_network_info >> "$LOG_FILE" 2>&1
    
    # Check for WiFi
    log_message "Checking for WiFi networks..." "INFO"
    check_wifi_networks >> "$LOG_FILE" 2>&1 || true
    
    # Check ports and services
    log_message "Checking ports and services..." "INFO"
    check_listening_ports >> "$LOG_FILE" 2>&1 || true
    check_established_connections >> "$LOG_FILE" 2>&1 || true
    
    # Check DNS and Firewall
    log_message "Checking DNS and Firewall..." "INFO"
    check_dns_config >> "$LOG_FILE" 2>&1 || true
    check_firewall_status >> "$LOG_FILE" 2>&1 || true
    
    # Check running services
    log_message "Checking running services..." "INFO"
    check_running_services >> "$LOG_FILE" 2>&1 || true
    
    # Nmap scanning
    if check_nmap; then
        TARGET="${1:-$(detect_local_ip)/24}"
        log_message "Running Nmap scan on: $TARGET" "INFO"
        
        if [ "$FullScan" = "true" ]; then
            run_nmap_scan "$TARGET" "aggressive"
            run_nmap_scan "$TARGET" "vuln"
        else
            run_nmap_scan "$TARGET" "basic"
        fi
    fi
    
    # Exploit testing if requested
    if [ "$exploit_mode" = "true" ]; then
        EXPLOIT_TARGET="${1:-$(detect_local_ip)}"
        log_message "Starting exploit testing on: $EXPLOIT_TARGET" "ALERT"
        
        # Extract single IP if CIDR notation given
        if [[ "$EXPLOIT_TARGET" == *"/"* ]]; then
            EXPLOIT_TARGET=$(echo "$EXPLOIT_TARGET" | cut -d'/' -f1)
            log_message "Converted CIDR to single IP: $EXPLOIT_TARGET" "INFO"
        fi
        
        run_full_exploit_suite "$EXPLOIT_TARGET"
    fi
    
    # Generate report
    generate_html_report
    
    log_message "========================================" "HEADER"
    log_message "Security assessment completed!" "HEADER"
    log_message "Log file: $LOG_FILE" "HEADER"
    log_message "Report: $REPORT_FILE" "HEADER"
    log_message "========================================" "HEADER"
}

# Run main function
main "$@"
