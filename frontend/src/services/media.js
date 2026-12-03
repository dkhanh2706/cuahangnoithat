import api from "./api";

export function productImageUrl(url) {
  return url ? new URL(url, api.defaults.baseURL).href : null;
}

// Ảnh đã xử lý (…_1600.webp) có sẵn bản _400/_900; ảnh cũ thì trả undefined để dùng src thường.
export function imageSrcSet(url) {
  const match = url?.match(/^(.*)_1600\.webp$/);
  return match ? `${match[1]}_400.webp 400w, ${match[1]}_900.webp 900w, ${url} 1600w` : undefined;
}
