# Rebuild from the unmodified FoodData Central SR Legacy CSV archive.
import csv,io,json,sys,zipfile
from pathlib import Path
items = """168935|Cơm trắng|Tinh bột|Gạo dài nấu với muối|🍚
169704|Cơm gạo lứt|Tinh bột|Gạo dài đã nấu|🍚
168914|Bún gạo|Tinh bột|Sợi gạo đã luộc, chưa thêm nước dùng|🍜
172675|Bánh mì Pháp|Tinh bột|Bánh mì không nhân|🥖
174925|Bánh mì nướng|Tinh bột|Bánh mì trắng không nhân|🍞
168484|Khoai lang|Tinh bột|Luộc bỏ vỏ|🍠
170440|Khoai tây|Tinh bột|Luộc bỏ vỏ, không muối|🥔
169999|Bắp ngọt|Tinh bột|Luộc không muối|🌽
173424|Trứng gà luộc|Đạm|Luộc chín, bỏ vỏ|🥚
173423|Trứng ốp la|Đạm|Trứng gà chiên|🍳
171477|Ức gà nướng|Đạm|Thịt không da|🍗
175168|Cá hồi nướng|Đạm|Cá Đại Tây Dương nuôi, nướng khô|🐟
175180|Tôm chín|Đạm|Thịt tôm đã nấu|🍤
172475|Đậu hũ|Đạm|Đậu phụ cứng, kết tủa bằng canxi sulfat|⬜
171284|Sữa chua|Sữa|Nguyên kem, không thêm vị|🥛
171265|Sữa tươi|Sữa|3,25% béo, bổ sung vitamin D|🥛
170317|Pizza phô mai|Món ăn|Đế thường, loại đông lạnh đã nướng|🍕
173944|Chuối|Trái cây|Tươi, bỏ vỏ|🍌
171688|Táo|Trái cây|Tươi, cả vỏ|🍎
169097|Cam|Trái cây|Tươi, phần ăn được|🍊
171705|Bơ|Trái cây|Tươi, phần thịt quả|🥑
167762|Dâu tây|Trái cây|Tươi|🍓
167765|Dưa hấu|Trái cây|Tươi|🍉
169118|Lê|Trái cây|Tươi|🍐
169124|Dứa|Trái cây|Thơm, khóm, tươi|🍍
169910|Xoài|Trái cây|Tươi|🥭
169926|Đu đủ|Trái cây|Tươi|🍈
174683|Nho|Trái cây|Nho đỏ hoặc xanh, tươi|🍇
168409|Dưa leo|Rau củ|Dưa chuột tươi cả vỏ|🥒
170457|Cà chua|Rau củ|Chín đỏ, tươi|🍅
169986|Súp lơ trắng|Rau củ|Bông cải trắng, chưa nấu|🥦
170379|Bông cải xanh|Rau củ|Súp lơ xanh, chưa nấu|🥦
170393|Cà rốt|Rau củ|Tươi|🥕
170162|Hạt điều|Các loại hạt|Chưa rang|🥜
170567|Hạnh nhân|Các loại hạt|Nhân hạt|🥜
172430|Đậu phộng|Các loại hạt|Lạc, chưa rang|🥜"""
archive=zipfile.ZipFile(sys.argv[1])
def rows(name):
    path=next(p for p in archive.namelist() if p.endswith('/'+name+'.csv'))
    return csv.DictReader(io.TextIOWrapper(archive.open(path),encoding='utf-8-sig'))
data={i:{} for i in (line.split('|')[0] for line in items.splitlines())}
for r in rows('food_nutrient'):
    if r['fdc_id'] in data and r['nutrient_id'] in ('1008','1003','1005','1004'):
        data[r['fdc_id']][r['nutrient_id']]=float(r['amount'])
foods=[]
for line in items.splitlines():
    i,name,category,prep,icon=line.split('|')
    foods.append(dict(id=i,name=name,category=category,prep=prep,icon=icon,source='USDA SR Legacy 04/2018 · FDC '+i,values=[data[i].get(k) for k in ('1008','1003','1005','1004')]))
assert all(f['values'][0] is not None for f in foods)
(Path(__file__).resolve().parents[1] / 'data/nutrition.json').write_text(json.dumps(foods,ensure_ascii=False,indent=2),encoding='utf8')
print(len(foods),foods[0])
