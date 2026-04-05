\# 🔍 Bash Port Scanner



A lightweight, beginner-friendly port scanner written in pure Bash — no external tools required.



\## Features

\- Scans a range of ports on any host/IP

\- Detects common services (HTTP, SSH, FTP, etc.)

\- Color-coded output (open ports in green)

\- Configurable timeout

\- Shows scan summary at the end



\## Usage

```bash

./port\_scanner.sh <host> <start\_port> <end\_port> \[timeout]

```



\## Examples

```bash

\# Scan ports 1–1024 on nmap's test server

./port\_scanner.sh scanme.nmap.org 1 1024



\# Scan ports 20–100 on a local IP with 2s timeout

./port\_scanner.sh 192.168.1.1 20 100 2



\# Scan localhost

./port\_scanner.sh localhost 1 500

```



\## How It Works



Uses Bash's built-in `/dev/tcp` pseudo-device to attempt TCP connections.

If a connection succeeds → port is \*\*OPEN\*\*. No `nmap` or `netcat` needed.



\## ⚠️ Disclaimer



This tool is for \*\*educational and authorized testing only\*\*.

Do not scan systems you don't have permission to test.

