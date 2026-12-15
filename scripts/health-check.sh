#!/usr/bin/env bash
set -Eeuo pipefail

echo "== Desktop processes =="
pgrep -a Xtigervnc || true
pgrep -af websockify || true

echo
echo "== Listening ports =="
ss -lntp | grep -E ':(5901|6080)\b' || true

echo
echo "== noVNC HTTP check =="
curl --fail --silent --show-error http://127.0.0.1:6080/vnc.html \
  -o /dev/null
echo "PASS: noVNC page responds on port 6080"
