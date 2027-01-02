# HalalScans product catalog API

This service serves product search and barcode lookups from MongoDB. Flutter
does not connect to MongoDB directly and does not call Open Food Facts at
runtime.

## Local development

Requirements: Node.js 20.19 or later and MongoDB running on this machine.

1. Copy `.env.example` to `.env` if you need to change the database or API
   binding. `.env` is ignored by Git.
2. Install dependencies with `npm install`.
3. Restore the OFF archive (see below).
4. Start the API with `npm start`.

The Android emulator uses `http://10.0.2.2:3000/api/v1` by default. Other
targets use `http://127.0.0.1:3000/api/v1`. Override this at Flutter launch/build
time with `--dart-define=PRODUCT_API_BASE_URL=http://<host>:3000/api/v1`.

## Restore the Open Food Facts MongoDB archive

Install the official MongoDB Database Tools, then run in PowerShell:

```powershell
mongorestore --gzip --archive="C:\Users\hpfar\Downloads\openfoodfacts-mongodbdump.gz" --nsInclude="off.products"
```

The restore targets `off.products`, matching the API's default database and
collection. Ensure enough free disk space for the restored MongoDB data and
indexes before starting: the compressed archive expands substantially. Do not
restore with `--drop` unless you intend to delete an existing `off` catalog.
The API reports `collectionExists` and an estimated product count at
`GET /api/v1/health`.

The dump includes MongoDB indexes. The service checks for a barcode index and a
text index on product names and brands, creating either index if absent.
Building a missing text index on the full catalog can take time and disk space.

## Endpoints

- `GET /api/v1/health`
- `GET /api/v1/products/search?q=<text>&page=1&pageSize=20`
- `GET /api/v1/products/<barcode>`

Search returns at most 50 products per page and only app-required fields.
Barcode misses return HTTP 404. The API has no Open Food Facts live fallback.

## Data reuse

Attribute Open Food Facts and comply with the ODbL for the database and
CC-BY-SA for product images. Review the current [OFF reuse terms](https://world.openfoodfacts.org/data)
before distributing the app or a modified catalog.
