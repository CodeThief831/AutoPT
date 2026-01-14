# ============================================================================
# WiFi Security Testing & Assessment Script
# ============================================================================
# PURPOSE: Authorized penetration testing and security assessment
# REQUIREMENTS: Preferably run with Administrator privileges (some functions may be limited without it)
# DISCLAIMER: Only run this script on networks and devices you own or have
#             explicit written permission to test. Unauthorized access is illegal.
# ============================================================================

param(
    [string]$TargetNetwork,
    [switch]$AutoDetect,
    [switch]$FullScan,
    [string]$LogPath = "C:\Users\royal\OneDrive\Desktop\NEW VAPT\AutoPT\security-logs"
)

# ============================================================================
# CONFIGURATION & LOGGING
# ============================================================================

$ErrorActionPreference = "Continue"
$WarningPreference = "Continue"

# Create logs directory
if (-not (Test-Path $LogPath)) {
    New-Item -ItemType Directory -Path $LogPath -Force | Out-Null
}

$Timestamp = Get-Date -Format "yyyy-MM-dd_HHmmss"
$LogFile = Join-Path $LogPath "security-test_$Timestamp.log"
$ReportFile = Join-Path $LogPath "report_$Timestamp.html"

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $LogMessage = "[$Timestamp] [$Level] $Message"
    Write-Host $LogMessage
    Add-Content -Path $LogFile -Value $LogMessage
}

Write-Log "========================================" "HEADER"
Write-Log "WiFi Security Testing Script Started" "HEADER"
Write-Log "========================================" "HEADER"

# ============================================================================
# AUTO-DETECTION FUNCTIONS
# ============================================================================

function Get-LocalIP {
    Write-Log "Detecting local IP address..."
    try {
        $LocalIP = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.InterfaceAlias -like "*WiFi*" -or $_.InterfaceAlias -like "*Wireless*" -or $_.InterfaceAlias -like "*Ethernet*"} | Select-Object -First 1).IPAddress
        if ($LocalIP) {
            Write-Log "Local IP detected: $LocalIP" "SUCCESS"
            return $LocalIP
        }
        else {
            Write-Log "Could not detect WiFi/Ethernet IP" "WARNING"
            return $null
        }
    }
    catch {
        Write-Log "Error detecting IP: $_" "ERROR"
        return $null
    }
}

function Get-NetworkSubnet {
    param([string]$LocalIP)
    Write-Log "Calculating network subnet from IP: $LocalIP..."
    try {
        $IPAddress = [System.Net.IPAddress]::Parse($LocalIP)
        $NetworkAdapter = Get-NetIPConfiguration | Where-Object {$_.IPv4Address.IPAddress -eq $LocalIP}
        $SubnetMask = $NetworkAdapter.IPv4Address.PrefixLength
        
        # Calculate network CIDR
        $NetworkCIDR = "$($IPAddress.IPAddressToString.Substring(0, $IPAddress.IPAddressToString.LastIndexOf('.'))).*/$SubnetMask"
        
        Write-Log "Network CIDR detected: $NetworkCIDR" "SUCCESS"
        return $NetworkCIDR
    }
    catch {
        Write-Log "Error calculating subnet: $_" "ERROR"
        return "192.168.1.0/24"  # Fallback
    }
}

function Get-DefaultGateway {
    Write-Log "Detecting default gateway..."
    try {
        $Gateway = (Get-NetRoute -DestinationPrefix 0.0.0.0/0 | Select-Object -First 1).NextHop
        Write-Log "Default gateway: $Gateway" "SUCCESS"
        return $Gateway
    }
    catch {
        Write-Log "Error detecting gateway: $_" "ERROR"
        return $null
    }
}

# ============================================================================
# NMAP FUNCTIONS
# ============================================================================

function Test-NmapInstalled {
    Write-Log "Checking for Nmap installation..."
    $nmapPath = @(
        "C:\Program Files\Nmap\nmap.exe",
        "C:\Program Files (x86)\Nmap\nmap.exe",
        (Get-Command nmap -ErrorAction SilentlyContinue).Source
    ) | Where-Object {Test-Path $_} | Select-Object -First 1
    
    if ($nmapPath) {
        Write-Log "Nmap found: $nmapPath" "SUCCESS"
        return $nmapPath
    }
    else {
        Write-Log "Nmap not found. Please install Nmap from https://nmap.org/download.html" "ERROR"
        Write-Log "Or run: choco install nmap" "INFO"
        return $null
    }
}

function Invoke-NmapScan {
    param(
        [string]$Target,
        [string]$NmapPath,
        [string]$ScanType = "basic"
    )
    
    Write-Log "Starting Nmap scan on target: $Target (Type: $ScanType)" "SCAN"
    
    $NmapLog = Join-Path $LogPath "nmap_$($Timestamp)_$($ScanType).txt"
    
    try {
        switch ($ScanType) {
            "basic" {
                Write-Log "Running basic port scan (top 1000 ports)..." "INFO"
                & $NmapPath -sn $Target -oG $NmapLog 2>&1 | Out-Null
            }
            "aggressive" {
                Write-Log "Running aggressive scan (OS detection, service version)..." "INFO"
                & $NmapPath -A -p- $Target -oG $NmapLog 2>&1 | Out-Null
            }
            "vuln" {
                Write-Log "Running vulnerability scan..." "INFO"
                & $NmapPath --script vuln $Target -oG $NmapLog 2>&1 | Out-Null
            }
            "services" {
                Write-Log "Scanning for running services..." "INFO"
                & $NmapPath -sV $Target -p 1-65535 -oG $NmapLog 2>&1 | Out-Null
            }
        }
        
        $Results = Get-Content $NmapLog -Raw
        Write-Log "Nmap scan completed. Results saved to: $NmapLog" "SUCCESS"
        return $Results
    }
    catch {
        Write-Log "Nmap scan error: $_" "ERROR"
        return $null
    }
}

# ============================================================================
# SECURITY ASSESSMENT FUNCTIONS
# ============================================================================

function Get-WiFiNetworks {
    Write-Log "Scanning for WiFi networks..." "SCAN"
    try {
        $WifiNetworks = netsh wlan show networks mode=Bssid | Select-String "SSID|Signal|Channel" | Format-List
        Write-Log "WiFi networks detected" "SUCCESS"
        return $WifiNetworks
    }
    catch {
        Write-Log "Error scanning WiFi: $_" "ERROR"
        return $null
    }
}

function Get-ActiveConnections {
    Write-Log "Getting active network connections..." "SCAN"
    try {
        $Connections = Get-NetTCPConnection | Where-Object {$_.State -eq "Established"} | 
                       Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, State | 
                       Format-Table -AutoSize
        Write-Log "Active connections retrieved" "SUCCESS"
        return $Connections
    }
    catch {
        Write-Log "Error getting connections: $_" "ERROR"
        return $null
    }
}

function Test-OpenPorts {
    param([string]$ComputerName)
    Write-Log "Testing common ports on $ComputerName..." "SCAN"
    
    $CommonPorts = @(
        @{Port=22; Name="SSH"},
        @{Port=80; Name="HTTP"},
        @{Port=443; Name="HTTPS"},
        @{Port=3389; Name="RDP"},
        @{Port=445; Name="SMB"},
        @{Port=139; Name="NetBIOS"},
        @{Port=25; Name="SMTP"},
        @{Port=3306; Name="MySQL"},
        @{Port=5432; Name="PostgreSQL"},
        @{Port=6379; Name="Redis"},
        @{Port=27017; Name="MongoDB"},
        @{Port=5985; Name="WinRM"},
        @{Port=8080; Name="HTTP-Alt"}
    )
    
    $OpenPorts = @()
    
    foreach ($PortInfo in $CommonPorts) {
        $Port = $PortInfo.Port
        $Name = $PortInfo.Name
        
        try {
            $Connection = New-Object System.Net.Sockets.TcpClient
            $Connection.ConnectAsync($ComputerName, $Port).Wait(1000) | Out-Null
            
            if ($Connection.Connected) {
                Write-Log "OPEN: Port $Port ($Name) on $ComputerName" "ALERT"
                $OpenPorts += [PSCustomObject]@{Port=$Port; Service=$Name; Status="OPEN"}
                $Connection.Close()
            }
        }
        catch {
            # Port closed or unreachable
        }
    }
    
    return $OpenPorts
}

function Get-SMBInfo {
    param([string]$Target)
    Write-Log "Enumerating SMB shares on $Target..." "SCAN"
    try {
        $SMBShares = Get-SmbShare -CimSession $Target -ErrorAction SilentlyContinue | Select-Object Name, Path, Description
        Write-Log "SMB enumeration completed" "SUCCESS"
        return $SMBShares
    }
    catch {
        Write-Log "SMB enumeration failed or not accessible: $_" "WARNING"
        return $null
    }
}

function Get-DHCPInfo {
    Write-Log "Getting DHCP configuration..." "INFO"
    try {
        $DHCPInfo = Get-NetIPConfiguration | Select-Object InterfaceAlias, IPv4Address, IPv4DefaultGateway, DNSServer | Format-List
        Write-Log "DHCP info retrieved" "SUCCESS"
        return $DHCPInfo
    }
    catch {
        Write-Log "Error getting DHCP info: $_" "ERROR"
        return $null
    }
}

function Test-DNSSecurity {
    Write-Log "Testing DNS security..." "SCAN"
    try {
        $DNSServers = Get-DnsClientServerAddress -AddressFamily IPv4 | Where-Object {$_.ServerAddresses}
        $Results = @()
        
        foreach ($Server in $DNSServers.ServerAddresses) {
            $Ping = Test-Connection -ComputerName $Server -Count 1 -Quiet
            $Results += [PSCustomObject]@{DNSServer=$Server; Responsive=$Ping}
            Write-Log "DNS Server: $Server - Responsive: $Ping" "INFO"
        }
        return $Results
    }
    catch {
        Write-Log "DNS security test error: $_" "ERROR"
        return $null
    }
}

function Get-FirewallStatus {
    Write-Log "Checking Windows Firewall status..." "INFO"
    try {
        $FWProfiles = Get-NetFirewallProfile | Select-Object Name, Enabled
        Write-Log "Firewall status retrieved" "SUCCESS"
        return $FWProfiles
    }
    catch {
        Write-Log "Error getting firewall status: $_" "ERROR"
        return $null
    }
}

# ============================================================================
# REPORT GENERATION
# ============================================================================

function Generate-HTMLReport {
    param($Results)
    
    Write-Log "Generating HTML report..." "INFO"
    
    $HtmlContent = @"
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
        <p>Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')</p>
        <p><strong>DISCLAIMER:</strong> This report is for authorized security testing only.</p>
    </div>
    
    <div class="section">
        <h2>Executive Summary</h2>
        <p>Security assessment completed on: $(Get-Date)</p>
        <p>Log file: $LogFile</p>
    </div>
    
    <div class="section">
        <h2>Assessment Details</h2>
        <p>Refer to detailed logs for complete findings.</p>
    </div>
    
    <div class="section">
        <h2>Recommendations</h2>
        <ul>
            <li>Keep all systems and software updated</li>
            <li>Use strong, unique passwords</li>
            <li>Enable Multi-Factor Authentication (MFA)</li>
            <li>Configure firewall rules appropriately</li>
            <li>Disable unnecessary services</li>
            <li>Use encrypted communication protocols (HTTPS, SSH)</li>
            <li>Regular security assessments and penetration testing</li>
        </ul>
    </div>
</body>
</html>
"@
    
    $HtmlContent | Out-File -FilePath $ReportFile -Encoding UTF8
    Write-Log "HTML report generated: $ReportFile" "SUCCESS"
}

# ============================================================================
# MAIN EXECUTION
# ============================================================================

function Main {
    Write-Log "Starting security assessment..." "INFO"
    
    # Check for Administrator privileges
    $CurrentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $Principal = New-Object Security.Principal.WindowsPrincipal($CurrentUser)
    $IsAdmin = $Principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    
    if (-not $IsAdmin) {
        Write-Log "WARNING: This script is running WITHOUT Administrator privileges" "WARNING"
        Write-Log "Some functions (like SMB enumeration) may be limited or fail" "WARNING"
        Write-Log "For best results, right-click PowerShell and select 'Run as Administrator'" "WARNING"
    }
    else {
        Write-Log "Running with Administrator privileges" "SUCCESS"
    }
    
    # Authorization check
    Write-Log "REMINDER: Ensure you have written authorization to test this network!" "ALERT"
    
    # Auto-detection
    if ($AutoDetect) {
        Write-Log "Running auto-detection mode..." "INFO"
        $LocalIP = Get-LocalIP
        $Gateway = Get-DefaultGateway
        $Subnet = Get-NetworkSubnet -LocalIP $LocalIP
        $TargetNetwork = $Subnet
    }
    
    if (-not $TargetNetwork) {
        Write-Log "No target specified. Defaulting to local network auto-detection..." "WARNING"
        $LocalIP = Get-LocalIP
        $TargetNetwork = Get-NetworkSubnet -LocalIP $LocalIP
    }
    
    Write-Log "Target network: $TargetNetwork" "INFO"
    
    # Basic assessments
    Write-Log "Performing basic network assessments..." "INFO"
    
    Get-WiFiNetworks
    Get-DHCPInfo
    Get-FirewallStatus
    Test-DNSSecurity
    Get-ActiveConnections
    
    # Nmap scanning
    $NmapPath = Test-NmapInstalled
    if ($NmapPath) {
        if ($FullScan) {
            Write-Log "Running full security scan with Nmap..." "SCAN"
            Invoke-NmapScan -Target $TargetNetwork -NmapPath $NmapPath -ScanType "aggressive"
            Invoke-NmapScan -Target $TargetNetwork -NmapPath $NmapPath -ScanType "vuln"
        }
        else {
            Write-Log "Running basic Nmap scan..." "SCAN"
            Invoke-NmapScan -Target $TargetNetwork -NmapPath $NmapPath -ScanType "basic"
        }
    }
    
    # Port testing
    Write-Log "Testing common ports..." "SCAN"
    Test-OpenPorts -ComputerName "localhost"
    
    # Report generation
    Generate-HTMLReport
    
    Write-Log "========================================" "HEADER"
    Write-Log "Security assessment completed!" "HEADER"
    Write-Log "Log file: $LogFile" "HEADER"
    Write-Log "Report: $ReportFile" "HEADER"
    Write-Log "========================================" "HEADER"
}

# Run main function
Main

# Cleanup
Write-Log "Script execution finished" "INFO"
Write-Log "For detailed results, see: $LogFile" "INFO"
