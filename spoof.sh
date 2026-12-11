#!/usr/bin/env bash
# Toggle the DNS spoof of the firmware host:  sudo ./spoof.sh on|off|status
source "$(dirname "$0")/lib/common.sh"
case "${1:-status}" in
  on|off) need_root "./spoof.sh $1"; render_dnsmasq "$1"; restart_dnsmasq
          say "DNS spoof is now $1";;
  stop)   need_root "./spoof.sh stop"; pkill -F "$RUN/dnsmasq.pid" 2>/dev/null || true
          rm -f "$RUN/spoof.state"; say "DNS server stopped";;
  status) echo "spoof: $(cat "$RUN/spoof.state" 2>/dev/null || echo unknown)"
          if [ "$LAN_MODE" = 1 ]; then
            echo "dns server: $AP_IP ($(pgrep -F "$RUN/dnsmasq.pid" >/dev/null 2>&1 && echo running || echo stopped))"
            echo "s3-us-west-2.amazonaws.com -> $(dig +short +time=2 +tries=1 @"$AP_IP" s3-us-west-2.amazonaws.com | tail -1)"
          fi;;
  *) echo "usage: $0 on|off|stop|status"; exit 1;;
esac
