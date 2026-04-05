#!/bin/bash

# ============================================
#   Bash Port Scanner
#   Description: Scans open ports on a host
# ============================================

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Banner
echo -e "${CYAN}"
echo "╔══════════════════════════════════════╗"
echo "║        Bash Port Scanner             ║"
echo "╚══════════════════════════════════════╝"
echo -e "${NC}"

# Usage instructions
usage() {
    echo -e "${YELLOW}Usage:${NC}"
    echo "  $0 <host> <start_port> <end_port> [timeout]"
    echo ""
    echo -e "${YELLOW}Examples:${NC}"
    echo "  $0 scanme.nmap.org 1 1024"
    echo "  $0 192.168.1.1 20 100 1"
    exit 1
}

# Validate arguments
if [ $# -lt 3 ]; then
    echo -e "${RED}[ERROR] Missing arguments.${NC}"
    usage
fi

HOST=$1
START_PORT=$2
END_PORT=$3
TIMEOUT=${4:-1}   # Default timeout = 1 second

# Validate port range
if ! [[ "$START_PORT" =~ ^[0-9]+$ ]] || ! [[ "$END_PORT" =~ ^[0-9]+$ ]]; then
    echo -e "${RED}[ERROR] Ports must be numbers.${NC}"
    exit 1
fi

if [ "$START_PORT" -gt "$END_PORT" ]; then
    echo -e "${RED}[ERROR] Start port must be less than or equal to end port.${NC}"
    exit 1
fi

if [ "$START_PORT" -lt 1 ] || [ "$END_PORT" -gt 65535 ]; then
    echo -e "${RED}[ERROR] Ports must be between 1 and 65535.${NC}"
    exit 1
fi

# Resolve host
echo -e "${CYAN}[*] Target   : ${HOST}${NC}"
echo -e "${CYAN}[*] Port Range: ${START_PORT} - ${END_PORT}${NC}"
echo -e "${CYAN}[*] Timeout  : ${TIMEOUT}s${NC}"
echo -e "${CYAN}[*] Scan started at: $(date)${NC}"
echo "----------------------------------------"

OPEN_PORTS=()

# Common port-to-service mapping
get_service() {
    case $1 in
        21)   echo "FTP" ;;
        22)   echo "SSH" ;;
        23)   echo "Telnet" ;;
        25)   echo "SMTP" ;;
        53)   echo "DNS" ;;
        80)   echo "HTTP" ;;
        110)  echo "POP3" ;;
        143)  echo "IMAP" ;;
        443)  echo "HTTPS" ;;
        3306) echo "MySQL" ;;
        3389) echo "RDP" ;;
        5432) echo "PostgreSQL" ;;
        6379) echo "Redis" ;;
        8080) echo "HTTP-Alt" ;;
        8443) echo "HTTPS-Alt" ;;
        27017) echo "MongoDB" ;;
        *)    echo "Unknown" ;;
    esac
}

# Port scanning function
scan_port() {
    local port=$1
    (echo >/dev/tcp/"$HOST"/"$port") >/dev/null 2>&1
    if [ $? -eq 0 ]; then
        service=$(get_service "$port")
        echo -e "${GREEN}[OPEN]${NC}  Port $port  -->  $service"
        OPEN_PORTS+=("$port")
    fi
}

# Main scan loop
for ((port = START_PORT; port <= END_PORT; port++)); do
    # Run each scan with a timeout
    timeout "$TIMEOUT" bash -c "echo >/dev/tcp/$HOST/$port" >/dev/null 2>&1
    if [ $? -eq 0 ]; then
        service=$(get_service "$port")
        echo -e "${GREEN}[OPEN]${NC}  Port $port  -->  $service"
        OPEN_PORTS+=("$port")
    fi
done

# Summary
echo "----------------------------------------"
echo -e "${CYAN}[*] Scan completed at: $(date)${NC}"
echo -e "${YELLOW}[*] Total open ports found: ${#OPEN_PORTS[@]}${NC}"

if [ ${#OPEN_PORTS[@]} -gt 0 ]; then
    echo -e "${GREEN}[*] Open ports: ${OPEN_PORTS[*]}${NC}"
else
    echo -e "${RED}[*] No open ports found in range ${START_PORT}-${END_PORT}.${NC}"
fi