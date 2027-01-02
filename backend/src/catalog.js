import express from 'express';

const PRODUCT_FIELDS = [
  'code',
  'product_name',
  'brands',
  'quantity',
  'categories',
  'categories_tags',
  'labels',
  'labels_tags',
  'ingredients_text',
  'ingredients_text_en',
  'ingredients',
  'ingredients_analysis_tags',
  'allergens_tags',
  'traces_tags',
  'additives_tags',
  'nutriments',
  'nutriscore_grade',
  'nova_group',
  'ecoscore_grade',
  'image_front_url',
  'image_front_small_url',
  'image_ingredients_url',
  'image_ingredients_small_url',
  'image_nutrition_url',
  'image_nutrition_small_url',
  'completeness',
  'data_quality_tags',
  'last_modified_t',
  'unique_scans_n',
  'popularity_key',
];

const PRODUCT_PROJECTION = Object.fromEntries(
  PRODUCT_FIELDS.map((field) => [field, 1]),
);

function publicProduct(product) {
  if (!product) return null;
  const result = {};
  for (const field of PRODUCT_FIELDS) {
    if (product[field] !== undefined) result[field] = product[field];
  }
  return result;
}

export function createCatalogRouter(collection) {
  const router = express.Router();

  router.get('/products/search', async (request, response, next) => {
    const query = typeof request.query.q === 'string'
      ? request.query.q.trim()
      : '';
    const page = Number.parseInt(request.query.page ?? '1', 10);
    const requestedPageSize = Number.parseInt(request.query.pageSize ?? '20', 10);

    if (query.length > 120) {
      return response.status(400).json({ error: 'Search query is too long.' });
    }
    if (!Number.isInteger(page) || page < 1 || page > 10000) {
      return response.status(400).json({ error: 'Invalid page number.' });
    }
    if (!Number.isInteger(requestedPageSize) || requestedPageSize < 1) {
      return response.status(400).json({ error: 'Invalid page size.' });
    }

    const pageSize = Math.min(requestedPageSize, 50);
    const filter = query
      ? { $text: { $search: query } }
      : { product_name: { $type: 'string', $ne: '' } };
    const cursor = collection
      .find(filter, { projection: PRODUCT_PROJECTION })
      .skip((page - 1) * pageSize)
      .limit(pageSize + 1);

    if (query) cursor.sort({ score: { $meta: 'textScore' } });
    else cursor.sort({ unique_scans_n: -1 });

    try {
      const results = await cursor.toArray();
      const hasMore = results.length > pageSize;
      if (hasMore) results.pop();
      return response.json({
        products: results.map(publicProduct),
        page,
        pageSize,
        hasMore,
      });
    } catch (error) {
      return next(error);
    }
  });

  router.get('/products/:barcode', async (request, response, next) => {
    const barcode = request.params.barcode.trim();
    if (!barcode || barcode.length > 64) {
      return response.status(400).json({ error: 'Invalid barcode.' });
    }

    try {
      const product = await collection.findOne(
        { code: barcode },
        { projection: PRODUCT_PROJECTION },
      );
      if (!product) {
        return response.status(404).json({ status: 'product_not_found' });
      }
      return response.json({ status: 'product_found', product: publicProduct(product) });
    } catch (error) {
      return next(error);
    }
  });

  return router;
}

export { PRODUCT_FIELDS, PRODUCT_PROJECTION };
