import tempfile, unittest
from pathlib import Path
from PIL import Image
from train import manifest

class TestManifest(unittest.TestCase):
    def test_split(self):
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp)
            for i in range(2):
                folder=root/str(i)
                folder.mkdir()
                for j in range(10):
                    Image.new("RGB",(16,16),(i,j,42)).save(folder/f'{j}.png')
            rows,labels=manifest(root,42)
            self.assertEqual(rows,manifest(root,42)[0])
            self.assertEqual(labels,['0','1'])
            self.assertEqual(len(set(r[-1] for r in rows)),20)
            (root/'1'/'extra.png').write_bytes((root/'0'/'1.png').read_bytes())
            with self.assertRaises(ValueError):
                manifest(root,42)

if __name__=='__main__':
    unittest.main()
