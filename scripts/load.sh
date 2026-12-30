#!/usr/bin/env bash
# Builds shop_big (1 orders table) and shop_many (16) on the old server.
# ROWS=40000000 ./scripts/load.sh   the full size; the default is a small test copy
set -euo pipefail
ROWS=${ROWS:-100000}
HERE=$(cd "$(dirname "$0")" && pwd)

psql "$SOURCE_URL/postgres" \
  -c "CREATE ROLE shop_owner" -c "CREATE ROLE report_reader" \
  -c "CREATE DATABASE shop_big" -c "CREATE DATABASE shop_many"

psql "$SOURCE_URL/shop_big" -f "$HERE/setup.sql"
psql "$SOURCE_URL/shop_many" -f "$HERE/setup.sql"

psql "$SOURCE_URL/shop_big" -v rows="$ROWS" -v tables=1 \
  -f "$HERE/orders.sql"
psql "$SOURCE_URL/shop_many" -v rows="$ROWS" -v tables=16 \
  -f "$HERE/orders.sql"
