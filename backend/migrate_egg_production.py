import sqlite3
import os

DB = 'users.db'
if not os.path.exists(DB):
    print('No DB found:', DB)
    raise SystemExit(1)

conn = sqlite3.connect(DB)
cur = conn.cursor()
cur.execute("PRAGMA table_info('egg_production')")
cols = [r[1] for r in cur.fetchall()]
print('Existing columns:', cols)

added = False
if 'date' not in cols:
    try:
        cur.execute("ALTER TABLE egg_production ADD COLUMN date DATE")
        print('Added column: date')
        added = True
    except Exception as e:
        print('Failed to add date:', e)

if 'eggs_count' not in cols:
    try:
        cur.execute("ALTER TABLE egg_production ADD COLUMN eggs_count INTEGER")
        print('Added column: eggs_count')
        added = True
    except Exception as e:
        print('Failed to add eggs_count:', e)

if added:
    # Populate new columns from old columns if present
    try:
        # Use produced_at -> date, quantity -> eggs_count
        cur.execute("UPDATE egg_production SET date = date(produced_at) WHERE produced_at IS NOT NULL")
        cur.execute("UPDATE egg_production SET eggs_count = quantity WHERE quantity IS NOT NULL")
        conn.commit()
        print('Populated new columns from existing data')
    except Exception as e:
        print('Failed to populate new columns:', e)

cur.execute("PRAGMA table_info('egg_production')")
print('Final columns:', [r[1] for r in cur.fetchall()])
conn.close()
