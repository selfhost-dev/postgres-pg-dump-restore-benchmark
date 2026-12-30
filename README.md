# pg_dump and pg_restore, timed

How long does it take to move a Postgres database to a managed one with `pg_dump` and `pg_restore`, which method is fastest, and what breaks on the way?

Built by Himanshu Rathod for Selfhost.dev. **In progress: no results yet.** They will be in `results/`, with the raw logs.

## What is compared

Two databases with the same number of orders, `shop_big` (1 orders table) and `shop_many` (16 orders tables), each moved three ways:

| Method | What it does |
|---|---|
| `pipe` | `pg_dump` straight into `pg_restore`, no file in between |
| `file` | dump to one file, then restore it |
| `folder` | dump to a folder, then restore it, with several jobs at once |

The old server runs PostgreSQL 17 and the new one PostgreSQL 18. The version 18 tools are used throughout.

## Run it

You need `psql`, `pg_dump` and `pg_restore` from PostgreSQL 18.

```bash
cp .env.example .env   # fill in both addresses
source .env

./scripts/load.sh                  # small test copy, 100,000 orders
ROWS=40000000 ./scripts/load.sh    # the full size, on an empty server

./scripts/move.sh shop_big pipe 1 1     # database, method, jobs, run
./scripts/move.sh shop_many folder 4 1
```

**`move.sh` deletes and recreates the database on the new server every time. Never point `TARGET_URL` at anything real.**

Each move adds one line to `results.csv`: database, method, jobs, run, dump seconds, restore seconds, total seconds, dump size in MB. For `pipe` only the total counts, because both halves run together.

| File | What it is |
|---|---|
| `scripts/load.sh` | Builds both databases, using `setup.sql` and `orders.sql` |
| `scripts/everyday.sh` | Every everyday dump and restore command, once. Two of them fail on purpose |
| `scripts/move.sh` | One timed move |
| `scripts/check.sql` | Row counts, indexes, foreign keys and extensions. Run it on both servers and compare |
| `scripts/query.sql` | The query to run before and after `ANALYZE` |
| `scripts/new-row.sql` | Adds one order, to check that new IDs carry on from the old ones |
