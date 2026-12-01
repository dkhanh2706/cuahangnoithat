// Run from frontend: node --test tests/product-filters.test.mjs
import test from "node:test";
import assert from "node:assert/strict";
import { withFilterFields, availableOptions, matchesRoom } from "../src/data/productFilters.js";

test("only choices with products are offered", () => {
  const products = withFilterFields(
    [{ id: 1, category_id: 9, material: "Gốm", color: "Xám tro", stock_quantity: 0 }],
    [{ id: 9, name: "Đèn" }],
    { "phong-bep-nordic-island": { products: [{ id: 1 }] } },
  );
  assert.equal(products[0].category, "den");
  assert.equal(products[0].stock, 0);
  assert.ok(matchesRoom(products[0], "phong-an"));
  const options = availableOptions(products);
  assert.deepEqual(options.rooms.map((o) => o.slug), ["all", "phong-an"]);
  assert.deepEqual(options.categories.map((o) => o.slug), ["all", "den"]);
  assert.deepEqual(options.materials, ["Tất cả", "Gốm"]);
  assert.deepEqual(options.colors.map((o) => o.name), ["Tất cả", "Xám tro"]);
  assert.deepEqual(options.styles, ["Tất cả", "Hiện đại"]);
});

test("empty catalog offers only the reset choices", () => {
  assert.ok(Object.values(availableOptions([])).every((list) => list.length === 1));
});
