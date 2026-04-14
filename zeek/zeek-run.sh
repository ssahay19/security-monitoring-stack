#!/bin/bash
set -euo pipefail

mkdir -p /zeek/logs

# If pcap files exist in /pcap-in, process them; otherwise run live on default iface if available
if ls /pcap-in/*.pcap >/dev/null 2>&1; then
  echo "[zeek] Processing pcaps from /pcap-in"
  zeek -C -r /pcap-in/*.pcap local || true
else
  echo "[zeek] No pcaps provided. Running in background capture mode if interface exists."
  IFACE=${ZEEK_IFACE:-eth0}
  if ip link show "$IFACE" >/dev/null 2>&1; then
    zeek -i "$IFACE" local &
    tail -f /dev/null
  else
    echo "[zeek] No capture interface available in container. Exiting."
    sleep 3600
  fi
fi

