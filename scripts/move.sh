#!/usr/bin/env bash
# ./move.sh <database> <pipe|file|folder> <jobs> <run>
set -euo pipefail
DB=$1; WAY=$2; JOBS=$3; RUN=$4
SRC="$SOURCE_URL/$DB"; DST="$TARGET_URL/$DB"
OUT="dump_$DB"; LOG="logs/$DB-$WAY-$JOBS-$RUN.log"
FLAGS="--no-owner --no-privileges --exit-on-error"
mkdir -p logs; rm -rf "$OUT"
psql "$TARGET_URL/postgres" -qc "DROP DATABASE IF EXISTS $DB"
psql "$TARGET_URL/postgres" -qc "CREATE DATABASE $DB"
START=$(date +%s); MID=$START
case $WAY in
  pipe)
    pg_dump -Fc "$SRC" 2>>"$LOG" \
      | pg_restore $FLAGS -d "$DST" 2>>"$LOG" ;;
  file)
    pg_dump -Fc -f "$OUT" "$SRC" 2>>"$LOG"
    MID=$(date +%s)
    pg_restore $FLAGS -j "$JOBS" -d "$DST" "$OUT" 2>>"$LOG" ;;
  folder)
    pg_dump -Fd -j "$JOBS" -f "$OUT" "$SRC" 2>>"$LOG"
    MID=$(date +%s)
    pg_restore $FLAGS -j "$JOBS" -d "$DST" "$OUT" 2>>"$LOG" ;;
esac
END=$(date +%s)
SIZE=$(du -sm "$OUT" 2>/dev/null | cut -f1 || true)
echo "$DB,$WAY,$JOBS,$RUN,$((MID-START)),$((END-MID)),\
$((END-START)),${SIZE:-0}" | tee -a results.csv
