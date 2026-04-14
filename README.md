### Mini Security Monitoring Stack (Elastic + Zeek + Beats + Elastalert2)

This stack collects and detects from:
- Linux logs via Filebeat (`/var/log/*`)
- Zeek network logs (PCAPs or live capture)
- Windows logs via Winlogbeat + Sysmon (run on Windows)

### Prereqs
- Docker Desktop on macOS
- ~4 GB RAM free

### Run
```bash
cd /Users/srishti/Desktop/first_project
mkdir -p pcap
# Optionally place .pcap files into pcap/
docker compose up -d
```
Kibana: `http://localhost:5601`
- Add index patterns: `filebeat-*`, `winlogbeat-*`

### Services
- Elasticsearch: `http://localhost:9200`
- Kibana: `http://localhost:5601`
- Filebeat: ships host logs + Zeek logs
- Zeek: reads `pcap/` or listens on interface; writes to `zeek-logs`
- Elastalert2: writes alerts to `/opt/elastalert/alerts.log`

### Windows (Winlogbeat + Sysmon)
1) Sysmon (Sysinternals): copy `windows/sysmon-config.xml` and run as admin PowerShell:
```powershell
.\Sysmon64.exe -accepteula -i .\sysmon-config.xml
```
2) Winlogbeat: copy `windows/winlogbeat.yml`, set `<YOUR_DOCKER_HOST_IP>` to your Mac's IP (e.g., `192.168.65.2`), then:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope Process -Force
.\install-service-winlogbeat.ps1
Start-Service winlogbeat
```

### Test detections
- SSH brute force: many failed SSH attempts to populate `/var/log/auth.log`.
- Port scan: `nmap -sS <target>`; ensure Zeek sees traffic (drop PCAPs in `pcap/`).
- Suspicious PowerShell: run base64/IEX/DownloadString-style commands on Windows.

### Notes
- Live capture inside Docker on macOS is limited; PCAP ingestion is recommended.
- Elasticsearch security disabled for local lab only.
