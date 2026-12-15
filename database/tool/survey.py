# Run after catalog.py with the 2021-2023 FNDDS JSON ZIP.
import sys,zipfile,json
from pathlib import Path
names="""2707124|Phở thịt|Phở có thịt và nước dùng, công thức khảo sát|🍜|Pho
2707125|Phở không thịt|Có nước dùng|🍜|
2706437|Cà ri gà|Không gồm cơm|🍛|Chicken curry
2706092|Gà viên chiên|Chicken nuggets|🍗|Chicken nugget
2707455|Súp miso|Súp miso hoặc đậu hũ|🍲|Miso soup
2708959|Sushi|Loại tổng hợp|🍣|Sushi
2708969|Sushi cá hồi|Cơm với cá hồi|🍣|
2709153|Mì ramen|Loại tổng hợp|🍜|Ramen
2709160|Súp hoành thánh|Gồm nước dùng|🥟|Wonton soup
2708804|Pad Thái|Mì xào kiểu Thái|🍝|Pad thai
2708708|Há cảo hấp|Bánh nhân hấp, tham chiếu dumpling|🥟|
2709456|Khoai tây chiên|Loại tổng hợp|🍟|French fries
2709830|Salad Hy Lạp|Chưa thêm sốt|🥗|Greek salad
2708304|Bánh kếp|Pancake không nhân|🥞|Pancake
2708325|Bánh waffle|Không nhân|🧇|Waffle
2707995|Bánh táo|Apple pie|🥧|Apple pie
2707861|Bánh phô mai|Cheesecake nguyên bản|🍰|Cheesecake
2705702|Tiramisu|Bánh kem cà phê|🍰|Tiramisu
2705630|Kem vani|Kem sữa vị vani|🍨|
2708798|Mì trộn|Lo mein|🍝|Lo mein
2708730|Samosa|Bánh chiên nhân mặn|🥟|Samosa"""
data=json.load(zipfile.ZipFile(sys.argv[1]).open('surveyDownload.json'))
survey={str(x['fdcId']):x for x in next(iter(data.values()))}
p=(Path(__file__).resolve().parents[1] / 'data/nutrition.json')
foods=[x for x in json.loads(p.read_text(encoding='utf8')) if len(x['id'])==6]
mapping={'white rice':'168935'}
for line in names.splitlines():
    i,name,prep,icon,label=line.split('|')
    nutrients=survey[i]['foodNutrients']
    values={n['nutrient']['id']:n['amount'] for n in nutrients}
    if label: mapping[label.lower()]=i
    foods.append(dict(id=i,name=name,category='Món ăn',prep=prep,icon=icon,source='USDA FNDDS 2021–23 · FDC '+i,values=[values.get(k) for k in [1008,1003,1005,1004]]))
    assert foods[-1]['values'][0] is not None
p.write_text(json.dumps(foods,ensure_ascii=False,indent=2),encoding='utf8')
(Path(__file__).resolve().parents[1] / 'data/mapping.json').write_text(json.dumps(mapping,indent=2),encoding='utf8')
print(len(foods),foods[36])
print([s for s in (Path(__file__).resolve().parents[2] / 'frontend/assets/models/labels.txt').read_text(encoding='utf8').splitlines() if s.lower() in mapping])
