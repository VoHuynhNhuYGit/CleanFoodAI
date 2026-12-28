"""Run from any directory with numpy and ai-edge-litert installed."""
from pathlib import Path
import json, hashlib
import numpy as np
from ai_edge_litert.interpreter import Interpreter
root = Path(__file__).resolve().parents[1]
assets = root / 'frontend/assets/models'
native = assets / 'food_model.tflite'
labels = (assets / 'labels.txt').read_text().splitlines()
assert len(set(labels)) == len(labels) == 103
assert hashlib.sha256((assets / 'labels.txt').read_bytes()).hexdigest() == '5f9ed7720296cb2fd2a34e22a385fe9610f037d084a6c48c6dc916ce41f05bcc'
assert hashlib.sha256(native.read_bytes()).hexdigest() == json.loads((assets / 'model_metadata.json').read_text())['sha256']
mapping = json.loads((root / 'database/data/mapping.json').read_text())
assert set(mapping) <= set(labels)
assert set(mapping.values()) <= {food['id'] for food in json.loads((root / 'database/data/nutrition.json').read_text())}
inputs = [np.zeros((1,224,224,3), np.float32), np.random.default_rng(42).integers(0,256,(1,224,224,3)).astype(np.float32)]
def check(path):
    engine = Interpreter(model_path=str(path))
    engine.allocate_tensors()
    x, = engine.get_input_details()
    y, = engine.get_output_details()
    assert tuple(x['shape']) == (1,224,224,3) and tuple(y['shape']) == (1,103)
    assert x['dtype'] == y['dtype'] == np.float32
    results = []
    for image in inputs:
        engine.set_tensor(x['index'], image)
        engine.invoke()
        scores = engine.get_tensor(y['index'])[0]
        assert np.all(scores >= 0) and np.isclose(scores.sum(),1)
        results.append(scores)
        print(path.name, scores.argmax(), scores.max())
    return results
np.testing.assert_allclose(check(native),check(root/'frontend/web/b0_web.tflite'),atol=1e-6)
