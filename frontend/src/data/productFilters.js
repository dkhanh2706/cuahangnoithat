import { FILTER_ROOMS, FILTER_CATEGORIES, FILTER_MATERIALS, FILTER_COLORS, FILTER_STYLES } from "./catalogFilters.js";
import { COLLECTIONS } from "./collections.js";

const CATEGORY_SLUGS = { Sofa: "sofa", "Bàn": "ban", "Ghế": "ghe", "Giường": "giuong", "Tủ": "tu-ke", "Đèn": "den" };

// The API has no room, style or category slug; derive them from categories and collection memberships.
export function withFilterFields(products, categories, memberships) {
  const slugById = new Map(categories.map((c) => [c.id, CATEGORY_SLUGS[c.name]]));
  return products.map((product) => {
    const inCollections = COLLECTIONS.filter((c) =>
      memberships[c.slug]?.products.some((item) => item.id === product.id));
    return {
      ...product,
      category: slugById.get(product.category_id),
      // The kitchen collection belongs to the "Phòng ăn & Bếp" filter.
      rooms: inCollections.map((c) => (c.room_slug === "phong-bep" ? "phong-an" : c.room_slug)),
      styles: inCollections.map((c) => c.style),
      stock: product.stock_quantity,
    };
  });
}

export const matchesRoom = (product, room) => product.rooms.includes(room);
export const matchesCategory = (product, category) => product.category === category;
export const matchesMaterial = (product, material) => product.material === material;
export const matchesColor = (product, color) => product.color === color;
export const matchesStyle = (product, style) => product.styles.includes(style);

// Only offer choices that return at least one product; "all" always stays.
export function availableOptions(products) {
  const keep = (options, value, all, matches) =>
    options.filter((option) => value(option) === all || products.some((p) => matches(p, value(option))));
  return {
    rooms: keep(FILTER_ROOMS, (o) => o.slug, "all", matchesRoom),
    categories: keep(FILTER_CATEGORIES, (o) => o.slug, "all", matchesCategory),
    materials: keep(FILTER_MATERIALS, (o) => o, "Tất cả", matchesMaterial),
    colors: keep(FILTER_COLORS, (o) => o.name, "Tất cả", matchesColor),
    styles: keep(FILTER_STYLES, (o) => o, "Tất cả", matchesStyle),
  };
}
