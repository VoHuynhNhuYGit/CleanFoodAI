from pathlib import Path
import hashlib,json,zipfile,sys
import tflite
b=Path(sys.argv[1]).read_bytes()
model=tflite.Model.GetRootAsModel(b,0)
g=model.Subgraphs(0)
def tensor(index):
    t=g.Tensors(index)
    q=t.Quantization()
    return dict(shape=t.ShapeAsNumpy().tolist(),type=t.Type(),scale=q.Scale(0) if q and q.ScaleLength() else None,zero=q.ZeroPoint(0) if q and q.ZeroPointLength() else None)
meta=dict(version='Google AIY Food V1/1',sha256=hashlib.sha256(b).hexdigest(),input=tensor(g.Inputs(0)),output=tensor(g.Outputs(0)),threshold=None)
print(meta)
z=zipfile.ZipFile(sys.argv[1])
labels=z.read('probability-labels-en.txt').decode().splitlines()
assert len(labels)==meta['output']['shape'][-1]
print([(i,s) for i,s in enumerate(labels) if s.lower() in 'rice,white rice,cooked rice,brown rice,rice noodles,pho,phở,banh mi,bánh mì,banana,apple,pear,orange,watermelon,mango,pineapple,grape,strawberry,grapes,papaya,egg,boiled egg,hard-boiled egg,fried egg,pizza,baguette,cauliflower,chicken breast,carrot,tofu,broccoli,avocado,cucumber,tomato,milk,yogurt,bread,salmon,shrimp,sweet potato,potato,almond,peanut,cashew'.split(',')])
p=Path(__file__).resolve().parents[1] / 'ai/legacy_export'
p.mkdir(exist_ok=True)
(p/'labels.txt').write_text('\n'.join(labels),encoding='utf8')
(p/'food_model.tflite').write_bytes(b)
(p/'model_metadata.json').write_text(json.dumps(meta,indent=2),encoding='utf8')
