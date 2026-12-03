"""Xử lý ảnh sản phẩm: kiểm tra, xoay theo EXIF, giới hạn kích thước, chuyển WebP, tạo bản nhỏ."""
import io
import os

from PIL import Image, ImageOps, UnidentifiedImageError

Image.MAX_IMAGE_PIXELS = 50_000_000  # chặn "decompression bomb"

MAX_UPLOAD_BYTES = 10 * 1024 * 1024
FULL_SIZE = 1600
VARIANT_SIZES = (400, 900)
QUALITY = 85
FULL_SUFFIX = f"_{FULL_SIZE}.webp"


class ImageRejected(ValueError):
    pass


def _save_webp(img, path, max_side):
    copy = img.copy()
    copy.thumbnail((max_side, max_side), Image.LANCZOS)  # chỉ thu nhỏ, không phóng to
    copy.save(path, "WEBP", quality=QUALITY, method=6)


def process_image(data: bytes, folder: str, stem: str) -> str:
    """Lưu ảnh đã xử lý, trả về tên file bản đầy đủ. Ném ImageRejected nếu ảnh không hợp lệ."""
    if len(data) > MAX_UPLOAD_BYTES:
        raise ImageRejected("Ảnh quá lớn (tối đa 10MB)")
    try:
        with Image.open(io.BytesIO(data)) as probe:
            probe.verify()  # nội dung phải thật sự là ảnh, không tin đuôi file
        with Image.open(io.BytesIO(data)) as raw:
            if raw.format not in ("JPEG", "PNG", "WEBP"):
                raise ImageRejected("Chỉ cho phép ảnh JPG, PNG hoặc WEBP")
            img = ImageOps.exif_transpose(raw)  # xoay đúng chiều ảnh chụp từ điện thoại
            img = img.convert("RGBA" if "A" in img.getbands() or "transparency" in img.info else "RGB")
    except ImageRejected:
        raise
    except (UnidentifiedImageError, OSError, Image.DecompressionBombError, SyntaxError):
        raise ImageRejected("File không phải ảnh hợp lệ")
    if min(img.size) < 200:
        raise ImageRejected("Ảnh quá nhỏ (cạnh ngắn tối thiểu 200px)")

    full_name = f"{stem}{FULL_SUFFIX}"
    _save_webp(img, os.path.join(folder, full_name), FULL_SIZE)
    for size in VARIANT_SIZES:
        _save_webp(img, os.path.join(folder, f"{stem}_{size}.webp"), size)
    return full_name


def variant_paths(full_path: str):
    """Các file bản nhỏ đi kèm một ảnh đầy đủ (rỗng với ảnh cũ chưa xử lý)."""
    if not full_path.endswith(FULL_SUFFIX):
        return []
    stem = full_path[: -len(FULL_SUFFIX)]
    return [f"{stem}_{size}.webp" for size in VARIANT_SIZES]
