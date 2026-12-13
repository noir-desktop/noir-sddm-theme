import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(__file__))

import check_contrast


class TestContrast(unittest.TestCase):
    def test_white_on_black(self):
        self.assertAlmostEqual(
            check_contrast.ratio(
                check_contrast.luminance(255, 255, 255),
                check_contrast.luminance(0, 0, 0),
            ),
            21.0,
            places=1,
        )

    def test_foreground_on_background(self):
        ratio = check_contrast.ratio(
            check_contrast.luminance(0xF4, 0xF4, 0xF5),
            check_contrast.luminance(0x0B, 0x0B, 0x0C),
        )
        self.assertGreaterEqual(ratio, 15)

    def test_oversize(self):
        with tempfile.NamedTemporaryFile(delete=False) as tmp:
            tmp.write(b"x" * 10)
            path = tmp.name
        try:
            self.assertEqual(check_contrast.oversize([path], 5), [path])
            self.assertEqual(check_contrast.oversize([path], 10), [])
        finally:
            os.unlink(path)


if __name__ == "__main__":
    unittest.main()
