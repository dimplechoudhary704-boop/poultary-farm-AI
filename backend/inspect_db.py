import sqlite3, os
p = 'users.db'
print('DB path:', os.path.abspath(p))
print('exists:', os.path.exists(p))
if os.path.exists(p):
    conn = sqlite3.connect(p)
    cur = conn.cursor()
    cur.execute("SELECT name, type, sql FROM sqlite_master WHERE type IN ('table','index') ORDER BY name;")
    for row in cur.fetchall():
        print('OBJECT:', row[0], row[1])
    print('\n-- egg_production PRAGMA --')
    try:
        cur.execute("PRAGMA table_info('egg_production')")
        for col in cur.fetchall():
            print(col)
    except Exception as e:
        print('egg_production pragma error', e)
    print('\n-- feed_stock PRAGMA --')
    try:
        cur.execute("PRAGMA table_info('feed_stock')")
        for col in cur.fetchall():
            print(col)
    except Exception as e:
        print('feed_stock pragma error', e)
    conn.close()
else:
    print('No DB file found')
