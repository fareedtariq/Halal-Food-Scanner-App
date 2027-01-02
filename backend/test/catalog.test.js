import assert from 'node:assert/strict';
import { once } from 'node:events';
import express from 'express';
import { afterEach, test } from 'node:test';
import { createCatalogRouter } from '../src/catalog.js';

const servers = new Set();

async function startTestServer(collection) {
  const app = express();
  app.use('/api/v1', createCatalogRouter(collection));
  const server = app.listen(0, '127.0.0.1');
  servers.add(server);
  await once(server, 'listening');
  return `http://127.0.0.1:${server.address().port}/api/v1`;
}

afterEach(async () => {
  await Promise.all(
    [...servers].map((server) => new Promise((resolve, reject) => {
      server.close((error) => {
        if (error) reject(error);
        else resolve();
      });
    })),
  );
  servers.clear();
});

test('barcode endpoint returns a product and keeps response fields scoped', async () => {
  let lookup;
  const collection = {
    findOne: async (filter, options) => {
      lookup = { filter, options };
      return {
        code: '0123456789012',
        product_name: 'Sample food',
        brands: 'Sample brand',
        secret_internal_field: 'not exposed',
      };
    },
  };
  const baseUrl = await startTestServer(collection);

  const response = await fetch(`${baseUrl}/products/0123456789012`);
  const body = await response.json();

  assert.equal(response.status, 200);
  assert.equal(lookup.filter.code, '0123456789012');
  assert.equal(body.status, 'product_found');
  assert.equal(body.product.product_name, 'Sample food');
  assert.equal(body.product.secret_internal_field, undefined);
});

test('barcode endpoint returns a clear database miss', async () => {
  const baseUrl = await startTestServer({ findOne: async () => null });

  const response = await fetch(`${baseUrl}/products/0000000000000`);
  const body = await response.json();

  assert.equal(response.status, 404);
  assert.equal(body.status, 'product_not_found');
});

test('search endpoint uses the text index and pagination', async () => {
  let filter;
  let skip;
  let limit;
  let sort;
  const products = Array.from({ length: 3 }, (_, index) => ({
    code: `${index}`,
    product_name: `Sample ${index}`,
  }));
  const cursor = {
    skip(value) { skip = value; return this; },
    limit(value) { limit = value; return this; },
    sort(value) { sort = value; return this; },
    async toArray() { return products; },
  };
  const baseUrl = await startTestServer({
    find(value, options) {
      filter = value;
      assert.equal(options.projection.product_name, 1);
      return cursor;
    },
  });

  const response = await fetch(`${baseUrl}/products/search?q=sample&page=2&pageSize=2`);
  const body = await response.json();

  assert.equal(response.status, 200);
  assert.deepEqual(filter, { $text: { $search: 'sample' } });
  assert.equal(skip, 2);
  assert.equal(limit, 3);
  assert.deepEqual(sort, { score: { $meta: 'textScore' } });
  assert.equal(body.products.length, 2);
  assert.equal(body.hasMore, true);
});

test('search endpoint rejects unreasonable query and page values', async () => {
  const baseUrl = await startTestServer({
    find() { throw new Error('query should not execute'); },
  });

  const tooLong = await fetch(`${baseUrl}/products/search?q=${'a'.repeat(121)}`);
  const invalidPage = await fetch(`${baseUrl}/products/search?q=food&page=0`);

  assert.equal(tooLong.status, 400);
  assert.equal(invalidPage.status, 400);
});
