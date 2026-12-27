#!/usr/bin/env bash
# Reports whether an application is UP or DOWN from its HTTP status code.
# Usage: ./app_health.sh [URL]
URL=${1:-http://localhost:4499}
LOG_FILE=${LOG_FILE:-app_health.log}

# -k accepts the self-signed certificate, for localhost testing only
opts=(-s -o /dev/null -w '%{http_code}' --max-time 5)
[[ $URL =~ ^https://localhost([:/]|$) ]] && opts+=(-k)

code=$(curl "${opts[@]}" "$URL")

if [[ $code =~ ^[23] ]]; then
    status=UP rc=0
else
    status=DOWN rc=1
fi

echo "$(date '+%F %T') $status $URL (HTTP $code)" | tee -a "$LOG_FILE"
exit $rc
