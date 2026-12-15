"""Offline MobileNetV2 experiment. Never reads app-private user photos."""
from pathlib import Path
import csv
import hashlib
import json
import argparse
import random
from PIL import Image, ImageOps


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def manifest(root, seed):
    """Use an official train/validation/test layout or grouped class directories."""
    phases = ['train', 'validation', 'test']
    official = any((root / phase).is_dir() for phase in phases)
    if official and not all((root / phase).is_dir() for phase in phases):
        raise ValueError("Incomplete official split")
    folders = [root / phase for phase in phases] if official else [root]
    examples, seen, sources = [], {}, {}
    rng = random.Random(seed)
    for folder in folders:
        for label in sorted(folder.iterdir()):
            if not label.is_dir():
                continue
            groups = {}
            for p in sorted(label.rglob('*')):
                if p.suffix.lower() not in {'.jpg', '.jpeg', '.png'}:
                    continue
                with Image.open(p) as im:
                    pixels = ImageOps.exif_transpose(im).convert("RGB")
                    checksum = hashlib.sha256(pixels.tobytes()).hexdigest()
                if checksum in seen:
                    raise ValueError(f"Duplicate image {p} and {seen[checksum]}")
                seen[checksum] = p
                # Photos of the same scene use source__frame.jpg.
                group = p.stem.split('__')[0] if '__' in p.stem else checksum
                groups.setdefault(group, []).append((p,checksum))
            keys = list(groups)
            rng.shuffle(keys)
            n = len(keys)
            if not official and n < 7:
                raise ValueError(f"Need at least seven independent groups for {label}")
            holdout = max(1,round(n * .15))
            for i, group in enumerate(keys):
                split = folder.name if official else ('test' if i < holdout else 'validation' if i < 2*holdout else 'train')
                if sources.setdefault(group, split) != split:
                    raise ValueError('Source crosses split: '+group)
                for p,sha in groups[group]:
                    examples.append((p.relative_to(root).as_posix(),label.name,split,sha))
    labels = sorted({r[1] for r in examples})
    if len(labels)<2 or any(set(labels)!={r[1] for r in examples if r[2]==s} for s in phases):
        raise ValueError('At least two classes are required in every split')
    return examples,labels


def run(args):
    if not args.license_note.strip():
        raise ValueError('Supply the verified dataset terms')
    rows, labels = manifest(args.dataset,args.seed)
    out=args.out
    out.mkdir(parents=True,exist_ok=False)
    with (out/'manifest.csv').open('w',encoding='utf8',newline='') as f:
        writer=csv.writer(f)
        writer.writerow(['relative_path','class','split','rgb_sha256'])
        writer.writerows(rows)
    (out/'labels.txt').write_text('\n'.join(labels),encoding='utf8')
    (out/'provenance.json').write_text(json.dumps(dict(seed=args.seed,license=args.license_note,source=args.source),ensure_ascii=False),encoding='utf8')
    if args.check_only:
        return
    import numpy as np
    import tensorflow as tf
    from sklearn.metrics import classification_report, confusion_matrix
    tf.keras.utils.set_random_seed(args.seed)
    def dataset(split):
        def generate():
            for filename,name,part,_ in rows:
                if part==split:
                    with Image.open(args.dataset/filename) as raw:
                        image=ImageOps.exif_transpose(raw).convert('RGB').resize((224,224),Image.Resampling.BILINEAR)
                        yield np.asarray(image,dtype=np.float32),labels.index(name)
        stream=tf.data.Dataset.from_generator(generate,output_signature=(tf.TensorSpec([224,224,3],tf.float32),tf.TensorSpec([],tf.int32)))
        if split=='train':
            stream=stream.shuffle(128,seed=args.seed)
        return stream.batch(16).prefetch(1)
    base=tf.keras.applications.MobileNetV2(include_top=False,weights='imagenet',input_shape=(224,224,3),pooling='avg')
    base.trainable=False
    inp=tf.keras.Input((224,224,3))
    normalized=tf.keras.layers.Rescaling(1/127.5,offset=-1)(inp)
    outp=tf.keras.layers.Dense(len(labels),activation='softmax')(base(normalized,training=False))
    net=tf.keras.Model(inp,outp)
    augment=tf.keras.Sequential([tf.keras.layers.RandomFlip('horizontal'),tf.keras.layers.RandomRotation(.04)])
    train=dataset('train').map(lambda x,y:(augment(x,training=True),y))
    valid=dataset('validation')
    def fit(lr,epochs):
        net.compile(optimizer=tf.keras.optimizers.Adam(lr),loss='sparse_categorical_crossentropy',metrics=['accuracy'])
        net.fit(train,validation_data=valid,epochs=epochs,callbacks=[tf.keras.callbacks.EarlyStopping(patience=3,restore_best_weights=True)])
    fit(.001,args.epochs)
    if args.tune:
        base.trainable=True
        for layer in base.layers[:-20]:
            layer.trainable=False
        fit(.00001,args.tune)
    net.save(out/'food.keras')
    net.export(str(out/'saved_model'))
    converter=tf.lite.TFLiteConverter.from_saved_model(str(out/'saved_model'))
    if args.fp16:
        converter.optimizations=[tf.lite.Optimize.DEFAULT]
        converter.target_spec.supported_types=[tf.float16]
    model=out/'food_model.tflite'
    model.write_bytes(converter.convert())
    runtime=tf.lite.Interpreter(model_path=str(model))
    runtime.allocate_tensors()
    x=runtime.get_input_details()[0]
    y=runtime.get_output_details()[0]
    assert x['shape'].tolist()==[1,224,224,3] and y['shape'].tolist()==[1,len(labels)]
    meta=dict(input_shape=x['shape'].tolist(),input_dtype=x['dtype'].__name__,labels=labels,version=out.name,sha256=digest(model),output='probabilities',normalization='embedded',pixels='RGB 0..255',resize='stretch bilinear',threshold=None,tensorflow=tf.__version__)
    (out/'model_metadata.json').write_text(json.dumps(meta,indent=2),encoding='utf8')
    truth,probs,errors=[],[],[]
    for images,targets in dataset('test'):
        expected=net(images,training=False).numpy()
        for a,b,p in zip(images.numpy(),targets.numpy(),expected):
            runtime.set_tensor(x['index'],a[None])
            runtime.invoke()
            q=runtime.get_tensor(y['index'])[0]
            truth.append(int(b))
            probs.append(q)
            errors.append(float(np.max(np.abs(p-q))))
    predictions=np.argmax(probs,axis=1)
    report=classification_report(truth,predictions,target_names=labels,output_dict=True,zero_division=0)
    report['confusion_matrix']=confusion_matrix(truth,predictions).tolist()
    report['top_k']=float(np.mean([t in np.argsort(v)[-min(3,len(labels)):] for t,v in zip(truth,probs)]))
    report['max_probability_delta']=max(errors)
    report['model_bytes']=model.stat().st_size
    (out/'evaluation.json').write_text(json.dumps(report,indent=2),encoding='utf8')
    if max(errors)>args.tolerance:
        raise ValueError('Parity check failed')


if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('dataset',type=Path)
    parser.add_argument('out',type=Path)
    parser.add_argument('--source',required=True)
    parser.add_argument('--license-note',required=True)
    parser.add_argument('--seed',type=int,default=42)
    parser.add_argument('--epochs',type=int,default=10)
    parser.add_argument('--tune',type=int,default=0)
    parser.add_argument('--fp16',action='store_true')
    parser.add_argument('--tolerance',type=float,default=.001)
    parser.add_argument('--check-only',action='store_true')
    run(parser.parse_args())
