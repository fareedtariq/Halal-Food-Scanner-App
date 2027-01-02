import express from 'express';
import { MongoClient } from 'mongodb';
import { createCatalogRouter } from './catalog.js';

const port = Number.parseInt(process.env.PORT ?? '3000', 10);
const host = process.env.HOST ?? '127.0.0.1';
const databaseName = process.env.MONGODB_DATABASE ?? 'off';
const collectionName = process.env.MONGODB_COLLECTION ?? 'products';
const mongoUri = process.env.MONGODB_URI ?? 'mongodb://127.0.0.1:27017';

if (!Number.isInteger(port) || port < 1 || port > 65535) {
  throw new Error('PORT must be a valid TCP port.');
}

const mongoClient = new MongoClient(mongoUri, {
  serverSelectionTimeoutMS: 5000,
  maxPoolSize: 20,
});

await mongoClient.connect();
const database = mongoClient.db(databaseName);
const collection = database.collection(collectionName);
let collectionExists = await database
  .listCollections({ name: collectionName }, { nameOnly: true })
  .hasNext();
let indexesReady = false;

async function ensureCatalogIndexes() {
  if (!collectionExists) return;

  const indexes = await collection.listIndexes().toArray();
  const hasBarcodeIndex = indexes.some(
    (index) => index.key?.code === 1,
  );
  const hasTextIndex = indexes.some(
    (index) => Object.values(index.key ?? {}).includes('text'),
  );

  if (!hasBarcodeIndex) {
    await collection.createIndex({ code: 1 }, { name: 'halalscans_code_lookup' });
  }
  if (!hasTextIndex) {
    await collection.createIndex(
      { product_name: 'text', brands: 'text' },
      {
        name: 'halalscans_product_name_brand_text',
        default_language: 'english',
      },
    );
  }
  indexesReady = true;
}

try {
  await ensureCatalogIndexes();
} catch (error) {
  console.error('Catalog index setup failed:', error);
}

const app = express();
app.disable('x-powered-by');
app.use(express.json({ limit: '32kb' }));

app.get('/api/v1/health', async (_request, response) => {
  try {
    collectionExists = await database
      .listCollections({ name: collectionName }, { nameOnly: true })
      .hasNext();
    const productCount = collectionExists
      ? await collection.estimatedDocumentCount()
      : 0;
    response.json({
      status: 'ok',
      database: databaseName,
      collection: collectionName,
      collectionExists,
      indexesReady,
      productCount,
    });
  } catch (error) {
    response.status(503).json({ status: 'unavailable', error: error.message });
  }
});

app.use('/api/v1', (request, response, next) => {
  if (!collectionExists) {
    return response.status(503).json({
      error: 'The product catalog has not been restored into MongoDB yet.',
    });
  }
  return next();
}, createCatalogRouter(collection));

app.use((error, _request, response, _next) => {
  console.error('Product API request failed:', error);
  if (error?.code === 27 || error?.codeName === 'IndexNotFound') {
    return response.status(503).json({
      error: 'Product search index is not ready yet.',
    });
  }
  return response.status(500).json({ error: 'Product catalog request failed.' });
});

const server = app.listen(port, host, () => {
  console.log(`HalalScans catalog API listening at http://${host}:${port}`);
  if (!collectionExists) {
    console.warn(
      `MongoDB is connected, but ${databaseName}.${collectionName} is empty or not restored.`,
    );
  }
});

async function shutdown(signal) {
  console.log(`Received ${signal}; shutting down catalog API.`);
  server.close(async () => {
    await mongoClient.close();
    process.exit(0);
  });
}

process.on('SIGINT', () => void shutdown('SIGINT'));
process.on('SIGTERM', () => void shutdown('SIGTERM'));
