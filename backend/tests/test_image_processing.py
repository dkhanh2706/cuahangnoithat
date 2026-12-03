import io
import os
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from PIL import Image

from services.image_processing import ImageRejected, process_image, variant_paths


def make_image(size=(2400, 1200), fmt="JPEG", mode="RGB", exif_orientation=None):
    buf = io.BytesIO()
    img = Image.new(mode, size, "red")
    kwargs = {}
    if exif_orientation:
        exif = Image.Exif()
        exif[0x0112] = exif_orientation
        kwargs["exif"] = exif
    img.save(buf, fmt, **kwargs)
    return buf.getvalue()


class ImageProcessingTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)

    def size_of(self, name):
        with Image.open(os.path.join(self.tmp.name, name)) as img:
            return img.format, img.size

    def test_creates_webp_full_and_variants_without_upscaling(self):
        name = process_image(make_image(), self.tmp.name, "abc")
        self.assertEqual(name, "abc_1600.webp")
        self.assertEqual(self.size_of(name), ("WEBP", (1600, 800)))
        self.assertEqual(self.size_of("abc_900.webp")[1], (900, 450))
        self.assertEqual(self.size_of("abc_400.webp")[1], (400, 200))
        small = process_image(make_image((500, 300)), self.tmp.name, "s")
        self.assertEqual(self.size_of(small)[1], (500, 300))

    def test_exif_rotation_applied(self):
        name = process_image(make_image((1000, 400), exif_orientation=6), self.tmp.name, "r")
        self.assertEqual(self.size_of(name)[1], (400, 1000))

    def test_png_with_alpha_and_palette_accepted(self):
        process_image(make_image(mode="RGBA", fmt="PNG"), self.tmp.name, "a")
        process_image(make_image(mode="P", fmt="PNG"), self.tmp.name, "p")

    def test_rejects_fake_tiny_and_oversized(self):
        for data in (b"not an image", make_image((100, 100)), make_image(fmt="GIF"), b"0" * (10 * 1024 * 1024 + 1)):
            with self.assertRaises(ImageRejected):
                process_image(data, self.tmp.name, "x")
        self.assertEqual(os.listdir(self.tmp.name).count("x_1600.webp"), 0)

    def test_variant_paths_only_for_processed_images(self):
        self.assertEqual(variant_paths("uploads/products/a_1600.webp"),
                         ["uploads/products/a_400.webp", "uploads/products/a_900.webp"])
        self.assertEqual(variant_paths("uploads/products/old.jpg"), [])


if __name__ == "__main__":
    unittest.main()
