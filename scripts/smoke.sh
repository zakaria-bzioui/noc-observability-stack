#!/usr/bin/env bash
# Smoke test: verify every web endpoint of the stack answers.
set -euo pipefail

failures=0

check() {
  local name="$1"
  local url="$2"
  local expected="${3:-200}"
  local code
  code="$(curl -sS -o /dev/null -w '%{http_code}' --max-time 10 "$url" || true)"
  if [ "$code" = "$expected" ]; then
    echo "OK   $name ($url) -> $code"
  else
    echo "FAIL $name ($url) -> $code (expected $expected)"
    failures=$((failures + 1))
  fi
}

check "Grafana" "http://localhost:3000/api/health"
check "Prometheus" "http://localhost:9090/-/ready"
check "Alertmanager" "http://localhost:9093/-/ready"
check "Zabbix web" "http://localhost:8080/"

if [ "$failures" -gt 0 ]; then
  echo "$failures endpoint(s) failed"
  exit 1
fi
echo "All endpoints healthy"
