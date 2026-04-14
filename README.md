# Mini Security Monitoring Stack

A lightweight security monitoring lab built with Elasticsearch, Kibana, Filebeat, Winlogbeat, Zeek, and ElastAlert2. It collects Linux, Windows, and network telemetry, then applies detection rules for suspicious activity such as SSH brute force attempts, port scans, and suspicious PowerShell execution.

This stack collects and detects from:
- Linux logs via Filebeat (`/var/log/*`)
- Zeek network logs from PCAPs or live capture
- Windows logs via Winlogbeat and Sysmon

## Prerequisites
- Docker Desktop on macOS
- Approximately 4 GB free RAM

## Run
```bash
git clone https://github.com/ssahay19/security-monitoring-stack.git
cd security-monitoring-stack
mkdir -p pcap
# Optionally place .pcap files into pcap/
docker compose up -d
```

## Kibana: 
http://localhost:5601

Add index patterns: 


filebeat-*, winlogbeat-*

## Services
Elasticsearch: http://localhost:9200
Kibana: http://localhost:5601
Filebeat: ships host logs + Zeek logs
Zeek: reads pcap/ or listens on interface; writes to zeek-logs
Elastalert2: writes alerts to /opt/elastalert/alerts.log

## Windows (Winlogbeat + Sysmon)
Sysmon (Sysinternals): copy windows/sysmon-config.xml and run as admin PowerShell:
`.\Sysmon64.exe -accepteula -i .\sysmon-config.xml`

Winlogbeat: copy windows/winlogbeat.yml, set <YOUR_DOCKER_HOST_IP> to your Mac's IP (e.g., 192.168.65.2), then:
`Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope Process -Force
.\install-service-winlogbeat.ps1
Start-Service winlogbeat`

## Test detections

SSH brute force: many failed SSH attempts to populate /var/log/auth.log.
Port scan: nmap -sS <target>; ensure Zeek sees traffic (drop PCAPs in pcap/).
Suspicious PowerShell: run base64/IEX/DownloadString-style commands on Windows.
## Notes
Live capture inside Docker on macOS is limited; PCAP ingestion is recommended.
Elasticsearch security disabled for local lab only.
