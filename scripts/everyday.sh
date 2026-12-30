#!/usr/bin/env bash
# Every everyday pg_dump and pg_restore command, once. Use a small copy on your
# own computer. Steps 3 and 9 print errors on purpose, so this never stops early.
set -x

SRC="$SOURCE_URL/shop_big"

# 1. Dump in all 4 formats
pg_dump -f shop.sql "$SRC"
pg_dump -Fc -f shop.dump "$SRC"
pg_dump -Fd -j 4 -f shop_folder "$SRC"
pg_dump -Ft -f shop.tar "$SRC"

# 2. Restore into an existing database, and watch progress
psql "$TARGET_URL/postgres" -c "CREATE DATABASE demo1"
pg_restore -v --no-owner --no-privileges \
  -d "$TARGET_URL/demo1" shop.dump

# 3. Restore again over the same tables: expect errors
pg_restore --no-owner --no-privileges \
  -d "$TARGET_URL/demo1" shop.dump

# 4. Replace what is already there
pg_restore --clean --if-exists --no-owner --no-privileges \
  -d "$TARGET_URL/demo1" shop.dump

# 5. Let pg_restore create the database (named shop_big)
pg_restore -C --no-owner --no-privileges \
  -d "$TARGET_URL/postgres" shop.dump

# 6. Table structure only
psql "$TARGET_URL/postgres" -c "CREATE DATABASE demo2"
pg_restore --schema-only --no-owner --no-privileges \
  -d "$TARGET_URL/demo2" shop.dump

# 7. One table only, then count its indexes
psql "$TARGET_URL/postgres" -c "CREATE DATABASE demo3"
pg_restore -t orders_1 --no-owner --no-privileges \
  -d "$TARGET_URL/demo3" shop.dump
psql "$TARGET_URL/demo3" -c "SELECT count(*) FROM pg_indexes
  WHERE tablename = 'orders_1'"

# 8. Choose what to restore: here, everything except order rows
pg_restore -l shop.dump > list.txt
grep -v 'TABLE DATA public orders_1 ' list.txt > part.txt
psql "$TARGET_URL/postgres" -c "CREATE DATABASE demo4"
pg_restore -L part.txt --no-owner --no-privileges \
  -d "$TARGET_URL/demo4" shop.dump

# 9. Plain SQL file: pg_restore refuses it, psql accepts it
psql "$TARGET_URL/postgres" -c "CREATE DATABASE demo5"
pg_restore -d "$TARGET_URL/demo5" shop.sql
psql -d "$TARGET_URL/demo5" -f shop.sql

# 10. Export the users, which pg_dump leaves out
pg_dumpall -g --no-role-passwords -d "$SOURCE_URL/postgres"
