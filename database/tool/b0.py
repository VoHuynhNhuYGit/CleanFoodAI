"""Rebuild local seed. Run after catalog.py and survey.py."""
from pathlib import Path
import json,re
root=Path(__file__).resolve().parents[1]
def load(path):
    return json.loads((root/path).read_text(encoding='utf8'))
def save(path,data):
    (root/path).write_text(json.dumps(data,ensure_ascii=False,indent=2),encoding='utf8')
ingredients=load('recipes/ingredients.json')
portions=load('recipes/portions.json')
names=dict(re.findall(r"'([^']+)': '([^']+)'",(root.parent/'frontend/lib/features/recognition/names.dart').read_text(encoding='utf8')))
foods=[x for x in load('data/nutrition.json') if not (9900000 <= int(x['id']) <= 9900102)]
mapping={'pho':'2707124','ca-ri-ga':'2706437'}
reference={'kho-muc-nuong':[291,60.1,2.5,4.5],'nem-chua':[137,21.7,4.3,3.7],'trung-vit-lon':[182,13.6,4,12.4]}
assert len(foods)==57 and len(names)==103 and set(portions)==set(names)
labels=(root.parent/'frontend/assets/models/labels.txt').read_text(encoding='utf8').splitlines()
assert list(portions)==labels
for i,(label,weights) in enumerate(portions.items()):
    if label in mapping: continue
    if weights:
        assert sum(weights.values())==100,label
        values=[round(sum(ingredients[k]['values'][j]*w for k,w in weights.items())/100,2) for j in range(4)]
        source='Ước tính · Công thức mẫu B0 %03d · USDA SR Legacy'%i
        prep='Ước tính theo nguyên liệu mẫu, có thể khác khẩu phần thực tế.'
    elif label in reference:
        values=reference[label]
        source='Monkey · Bảng thành phần dinh dưỡng thực phẩm'
        prep='Tham khảo mực khô trước nướng' if i==73 else 'Tham khảo trên 100 g phần ăn được'
    else:
        assert label in ('nam-pia','thit-trau-gac-bep','tiet-canh')
        values=[None]*4
        source='Chưa có số liệu · Hãy thêm món cá nhân'
        prep='Chưa xác minh dinh dưỡng'
    key=str(9900000+i)
    mapping[label]=key
    foods.append(dict(id=key,name=names[label],category='Món Việt',prep=prep,icon='🍲',source=source,values=values))
assert len(set(x['id'] for x in foods))==158 and len(mapping)==103
save('data/nutrition.json',foods)
save('data/mapping.json',mapping)
