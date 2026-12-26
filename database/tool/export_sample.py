"""Export an empty-user database for inspection without modifying live data."""
import json, sqlite3, sys, unicodedata
from pathlib import Path
root=Path(__file__).resolve().parents[1]
target=Path(sys.argv[1])
if target.exists(): raise FileExistsError(target)
db=sqlite3.connect(target)
db.execute('PRAGMA foreign_keys=ON')
for script in ['data/schema.sql','migrations/002.sql']:
    db.executescript((root/script).read_text(encoding='utf8'))
db.execute('PRAGMA user_version=2')
with db:
    for row in json.loads((root/'data/nutrition.json').read_text(encoding='utf8')):
        name=row['name']
        search=''.join(c for c in unicodedata.normalize('NFD',name.lower().replace('đ','d')) if not unicodedata.combining(c))
        key=row['id']
        db.execute('INSERT INTO foods VALUES(?,NULL,?,?,?,?,?,0)',(key,name,search,row['category'],row['prep'],row['icon']))
        method='unknown' if row['values'][0] is None else 'estimated' if row['source'].startswith('Ước tính') else 'direct'
        db.execute('INSERT INTO nutrition_sources VALUES(?,?,?)',(key,row['source'],method))
        db.execute('INSERT INTO food_nutrients VALUES(?,?,?)',(key,json.dumps(row['values']),row['source']))
    db.execute("INSERT INTO metadata VALUES('seed','b0-v2')")
assert not db.execute('PRAGMA foreign_key_check').fetchall()
assert db.execute('PRAGMA integrity_check').fetchone()==('ok',)
print(db.execute('SELECT method,count(*) FROM nutrition_sources GROUP BY method').fetchall())
db.close()
