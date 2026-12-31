import cors from 'cors';
import express from 'express';
import rateLimit from 'express-rate-limit';
import helmet from 'helmet';
import { getAuth } from 'firebase-admin/auth';
import { models as defaultModels } from './models.js';

const classifications = new Set([
  'haram',
  'doubtful',
  'labelled_halal',
  'not_verified',
]);

class ApiError extends Error {
  constructor(status, code, message) {
    super(message);
    this.status = status;
    this.code = code;
  }
}

function requiredText(value, field, maxLength) {
  if (typeof value !== 'string' || value.trim().length === 0) {
    throw new ApiError(400, 'invalid_request', `${field} is required.`);
  }
  const normalized = value.trim();
  if (normalized.length > maxLength) {
    throw new ApiError(400, 'invalid_request', `${field} is too long.`);
  }
  return normalized;
}

function optionalText(value, field, maxLength) {
  if (value == null) return '';
  if (typeof value !== 'string' || value.trim().length > maxLength) {
    throw new ApiError(400, 'invalid_request', `${field} is invalid.`);
  }
  return value.trim();
}

function barcodeValue(value) {
  const barcode = requiredText(value, 'barcode', 64);
  if (!/^[0-9A-Za-z-]+$/.test(barcode)) {
    throw new ApiError(400, 'invalid_request', 'Barcode is invalid.');
  }
  return barcode;
}

function classificationValue(value) {
  const classification = value ?? 'not_verified';
  if (!classifications.has(classification)) {
    throw new ApiError(400, 'invalid_request', 'Classification is invalid.');
  }
  return classification;
}

function productSnapshot(body) {
  return {
    barcode: barcodeValue(body.barcode),
    productName: requiredText(body.productName, 'productName', 300),
    brand: optionalText(body.brand, 'brand', 300),
    imageUrl: optionalText(body.imageUrl, 'imageUrl', 2048),
    classification: classificationValue(body.classification),
  };
}

function asyncRoute(handler) {
  return (req, res, next) => Promise.resolve(handler(req, res, next)).catch(next);
}

export function createApp({
  dataModels = defaultModels,
  verifyIdToken = (token, checkRevoked) =>
    getAuth().verifyIdToken(token, checkRevoked),
  deleteFirebaseUser = (uid) => getAuth().deleteUser(uid),
  isDatabaseReady = () => true,
} = {}) {
  const app = express();
  app.disable('x-powered-by');
  app.use(helmet());
  app.use(cors());
  app.use(express.json({ limit: '2mb' }));
  app.use(
    '/api/v1',
    rateLimit({
      windowMs: 60 * 1000,
      limit: 90,
      standardHeaders: 'draft-7',
      legacyHeaders: false,
    }),
  );

  app.get('/api/v1/health', (_req, res) => {
    res.status(isDatabaseReady() ? 200 : 503).json({
      status: isDatabaseReady() ? 'ok' : 'database_unavailable',
      database: isDatabaseReady() ? 'connected' : 'disconnected',
    });
  });

  const authenticate = asyncRoute(async (req, _res, next) => {
    const header = req.get('authorization') ?? '';
    const match = /^Bearer\s+(\S+)$/i.exec(header);
    if (!match) throw new ApiError(401, 'unauthorized', 'Sign-in is required.');

    try {
      const decoded = await verifyIdToken(match[1], true);
      if (typeof decoded.uid !== 'string' || decoded.uid.length === 0) {
        throw new Error('Missing Firebase user id.');
      }
      req.authenticatedUser = {
        uid: decoded.uid,
        phone: typeof decoded.phone_number === 'string'
          ? decoded.phone_number
          : '',
      };
      next();
    } catch {
      next(new ApiError(401, 'invalid_token', 'The sign-in token is invalid or expired.'));
    }
  });

  app.get(
    '/api/v1/profile',
    authenticate,
    asyncRoute(async (req, res) => {
      const profile = await dataModels.UserProfile.findOne({
        firebaseUid: req.authenticatedUser.uid,
      }).lean();
      if (!profile) throw new ApiError(404, 'profile_not_found', 'Profile has not been set up.');
      res.json({
        profile: {
          name: profile.name,
          city: profile.city ?? '',
          phone: profile.phone ?? '',
        },
      });
    }),
  );

  app.put(
    '/api/v1/profile',
    authenticate,
    asyncRoute(async (req, res) => {
      const name = requiredText(req.body?.name, 'name', 100);
      const city = optionalText(req.body?.city, 'city', 100);
      const profile = await dataModels.UserProfile.findOneAndUpdate(
        { firebaseUid: req.authenticatedUser.uid },
        {
          $set: {
            name,
            city,
            phone: req.authenticatedUser.phone,
          },
        },
        { upsert: true, new: true, runValidators: true },
      ).lean();
      res.json({
        profile: { name: profile.name, city: profile.city ?? '', phone: profile.phone ?? '' },
      });
    }),
  );

  app.get(
    '/api/v1/favorites',
    authenticate,
    asyncRoute(async (req, res) => {
      const favorites = await dataModels.Favorite.find({
        firebaseUid: req.authenticatedUser.uid,
      })
        .sort({ updatedAt: -1 })
        .lean();
      res.json({ favorites });
    }),
  );

  app.post(
    '/api/v1/favorites',
    authenticate,
    asyncRoute(async (req, res) => {
      const favorite = productSnapshot(req.body ?? {});
      const saved = await dataModels.Favorite.findOneAndUpdate(
        { firebaseUid: req.authenticatedUser.uid, barcode: favorite.barcode },
        { $set: { ...favorite, firebaseUid: req.authenticatedUser.uid } },
        { upsert: true, new: true, runValidators: true },
      ).lean();
      res.status(200).json({ favorite: saved });
    }),
  );

  app.delete(
    '/api/v1/favorites/:barcode',
    authenticate,
    asyncRoute(async (req, res) => {
      await dataModels.Favorite.findOneAndDelete({
        firebaseUid: req.authenticatedUser.uid,
        barcode: barcodeValue(req.params.barcode),
      });
      res.status(204).end();
    }),
  );

  app.get(
    '/api/v1/history',
    authenticate,
    asyncRoute(async (req, res) => {
      const scans = await dataModels.Scan.find({
        firebaseUid: req.authenticatedUser.uid,
      })
        .sort({ scannedAt: -1 })
        .lean();
      res.json({ scans });
    }),
  );

  app.post(
    '/api/v1/history',
    authenticate,
    asyncRoute(async (req, res) => {
      const scan = scanSnapshot(req.body ?? {});
      const saved = await dataModels.Scan.findOneAndUpdate(
        { firebaseUid: req.authenticatedUser.uid, barcode: scan.barcode },
        { $set: { ...scan, firebaseUid: req.authenticatedUser.uid } },
        { upsert: true, new: true, runValidators: true },
      ).lean();
      res.status(200).json({ scan: saved });
    }),
  );

  app.delete(
    '/api/v1/history',
    authenticate,
    asyncRoute(async (req, res) => {
      await dataModels.Scan.deleteMany({
        firebaseUid: req.authenticatedUser.uid,
      });
      res.status(204).end();
    }),
  );

  app.post(
    '/api/v1/history/sync',
    authenticate,
    asyncRoute(async (req, res) => {
      const items = req.body?.items;
      if (!Array.isArray(items) || items.length > 500) {
        throw new ApiError(400, 'invalid_request', 'Provide up to 500 history records.');
      }
      const uid = req.authenticatedUser.uid;
      const byBarcode = new Map();
      for (const rawItem of items) {
        const scan = scanSnapshot(rawItem ?? {});
        byBarcode.set(scan.barcode, scan);
      }
      const operations = [...byBarcode.values()].map((scan) => ({
        updateOne: {
          filter: { firebaseUid: uid, barcode: scan.barcode },
          update: {
            $set: { ...scan, firebaseUid: uid },
          },
          upsert: true,
        },
      }));
      if (operations.length > 0) {
        await dataModels.Scan.bulkWrite(operations, { ordered: false });
      }
      res.json({ synced: operations.length });
    }),
  );

  app.post(
    '/api/v1/feedback',
    authenticate,
    asyncRoute(async (req, res) => {
      const message = requiredText(req.body?.message, 'message', 3000);
      const barcode = optionalText(req.body?.barcode, 'barcode', 64);
      const feedback = await dataModels.Feedback.create({
        firebaseUid: req.authenticatedUser.uid,
        barcode,
        message,
        status: 'pending',
      });
      res.status(201).json({ id: feedback.id, status: feedback.status });
    }),
  );

  app.post(
    '/api/v1/submissions',
    authenticate,
    asyncRoute(async (req, res) => {
      const body = req.body ?? {};
      const imageBase64 = optionalText(body.imageBase64, 'imageBase64', 1_000_000);
      if (imageBase64 && !/^data:image\/(?:jpeg|png|webp);base64,[A-Za-z0-9+/=]+$/.test(imageBase64)) {
        throw new ApiError(400, 'invalid_request', 'Product image must be a supported image data URL.');
      }
      const nutrition = body.nutrition ?? {};
      if (typeof nutrition !== 'object' || Array.isArray(nutrition)) {
        throw new ApiError(400, 'invalid_request', 'Nutrition details are invalid.');
      }
      const submission = await dataModels.ProductSubmission.create({
        firebaseUid: req.authenticatedUser.uid,
        barcode: barcodeValue(body.barcode),
        productName: requiredText(body.productName, 'productName', 300),
        brand: optionalText(body.brand, 'brand', 300),
        quantity: optionalText(body.quantity, 'quantity', 100),
        categories: optionalText(body.categories, 'categories', 500),
        ingredients: requiredText(body.ingredients, 'ingredients', 12000),
        nutrition: Object.fromEntries(
          Object.entries(nutrition).map(([key, value]) => [
            requiredText(key, 'nutrition field', 40),
            optionalText(String(value), 'nutrition value', 40),
          ]),
        ),
        imageBase64,
        status: 'pending',
      });
      res.status(201).json({ id: submission.id, status: 'pending' });
    }),
  );

  app.delete(
    '/api/v1/account',
    authenticate,
    asyncRoute(async (req, res) => {
      const uid = req.authenticatedUser.uid;
      await Promise.all([
        dataModels.UserProfile.deleteOne({ firebaseUid: uid }),
        dataModels.Favorite.deleteMany({ firebaseUid: uid }),
        dataModels.Scan.deleteMany({ firebaseUid: uid }),
        dataModels.Feedback.deleteMany({ firebaseUid: uid }),
        dataModels.ProductSubmission.deleteMany({ firebaseUid: uid }),
      ]);
      await deleteFirebaseUser(uid);
      res.status(204).end();
    }),
  );

  app.use((req, _res, next) => {
    next(new ApiError(404, 'not_found', `No route for ${req.method} ${req.path}.`));
  });

  app.use((error, _req, res, _next) => {
    if (error instanceof ApiError) {
      return res.status(error.status).json({ error: error.code, message: error.message });
    }
    if (error?.name === 'ValidationError' || error?.name === 'CastError') {
      return res.status(400).json({ error: 'invalid_request', message: 'Request data is invalid.' });
    }
    if (error?.code === 11000) {
      return res.status(409).json({ error: 'already_exists', message: 'That record already exists.' });
    }
    if (error?.type === 'entity.too.large') {
      return res.status(413).json({ error: 'payload_too_large', message: 'Request payload is too large.' });
    }
    return res.status(500).json({ error: 'internal_error', message: 'The request could not be completed.' });
  });

  return app;
}

function scanSnapshot(body) {
  const scannedAt = body.scanDate ?? body.scannedAt;
  const date = scannedAt == null ? new Date() : new Date(scannedAt);
  if (Number.isNaN(date.getTime())) {
    throw new ApiError(400, 'invalid_request', 'Scan date is invalid.');
  }
  return {
    barcode: barcodeValue(body.barcode),
    productName: optionalText(body.productName, 'productName', 300) || 'Unknown product',
    brand: optionalText(body.brand, 'brand', 300),
    imageUrl: optionalText(body.imageUrl, 'imageUrl', 2048),
    nutriScore: optionalText(body.nutriScore, 'nutriScore', 8),
    classification: classificationValue(body.classification),
    scannedAt: date,
  };
}
