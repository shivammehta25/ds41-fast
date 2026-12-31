#!/usr/bin/env bash
# Offline launcher regression checks. No SSH or hardware needed.
set -euo pipefail
cd "$(dirname "$0")/.."
conf=$(mktemp)
trap 'rm -f "$conf"' EXIT
preview() { scripts/cluster_start.sh --config "$conf" --dry-run 2>&1; }
reject() { if preview >/dev/null; then echo "unexpected accepted config" >&2; exit 1; fi; }
cp dummy.conf "$conf"
out=$(preview)
[[ "$out" == *"127.0.0.1:8888"* && "$out" != *"--allow-remote-bind"* ]]
[[ "$out" == *"DS41_TP2_EXTRA_HEADROOM_MIB=6144"* ]]
sed 's/^# DS41_/DS41_/' dummy.conf >"$conf"
preview >/dev/null
for ip in 0.0.0.0 192.0.2.1 10.0.0.3; do
    sed "s/DS41_TP2_HTTP_IP=.*/DS41_TP2_HTTP_IP=$ip/" dummy.conf >"$conf"
    reject
done
sed 's/192.0.2.1:/10.0.0.1:/;s/DS41_TP2_HTTP_IP=.*/DS41_TP2_HTTP_IP=10.0.0.1/' dummy.conf >"$conf"
out=$(preview)
[[ "$out" == *"--allow-remote-bind"* && "$out" == *"10.0.0.1:8888"* ]]
for bad in -1 65537 01 6144M; do
    sed "s/HEADROOM_MIB=6144/HEADROOM_MIB=$bad/" dummy.conf >"$conf"
    reject
done
sed 's/AVG_CAP=auto/AVG_CAP=250/' dummy.conf >"$conf"
reject
echo "TP2 configuration checks passed"
