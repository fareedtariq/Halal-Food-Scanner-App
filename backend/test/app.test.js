import { after, before, test } from 'node:test';
import assert from 'node:assert/strict';
import request from 'supertest';
import { createApp } from '../src/app.js';
import { readConfig } from '../src/config.js';

const calls = [];
const models = {
  UserProfile: {
    findOne: (filter) => ({
      lean: async () => {
        calls.push(['profile-read', filter]);
        return null;
      },
    }),
    findOneAndUpdate: (filter, update) => ({
      lean: async () => {
        calls.push(['profile-save', filter, update]);
        return { name: update.$set.name, city: update.$set.city, phone: update.$set.phone };
      },
    }),
    deleteOne: async (filter) => calls.push(['profile-delete', filter]),
  },
  Favorite: {
    find: () => ({ sort: () => ({ lean: async () => [] }) }),
    findOneAndUpdate: (filter, update) => ({
      lean: async () => ({ ...filter, ...update.$set }),
    }),
    findOneAndDelete: async (filter) => calls.push(['favorite-delete', filter]),
    deleteMany: async (filter) => calls.push(['favorite-delete-all', filter]),
  },
  Scan: {
    find: () => ({ sort: () => ({ lean: async () => [] }) }),
    findOneAndUpdate: (filter, update) => ({
      lean: async () => ({ ...filter, ...update.$set }),
    }),
    bulkWrite: async (operations) => calls.push(['history-sync', operations]),
    deleteMany: async (filter) => calls.push(['scan-delete-all', filter]),
  },
  Feedback: {
    create: async (data) => ({ id: 'feedback-id', status: data.status }),
    deleteMany: async (filter) => calls.push(['feedback-delete-all', filter]),
  },
  ProductSubmission: {
    create: async (data) => ({ id: 'submission-id', status: data.status }),
    deleteMany: async (filter) => calls.push(['submission-delete-all', filter]),
  },
};

const app = createApp({
  dataModels: models,
  verifyIdToken: async (token) => {
    if (token !== 'valid-test-token') throw new Error('Invalid test token.');
    return { uid: 'user-from-token', phone_number: '+15555550123' };
  },
  deleteFirebaseUser: async (uid) => calls.push(['firebase-delete', uid]),
});

before(() => calls.splice(0));
after(() => calls.splice(0));

test('requires a valid Firebase bearer token on private endpoints', async () => {
  const response = await request(app).get('/api/v1/profile');
  assert.equal(response.status, 401);
  assert.equal(response.body.error, 'unauthorized');
});

test('stores profile under verified uid and ignores caller uid and phone', async () => {
  const response = await request(app)
    .put('/api/v1/profile')
    .set('Authorization', 'Bearer valid-test-token')
    .send({ name: 'Amina Example', city: '', firebaseUid: 'other-user', phone: '+19999999999' });

  assert.equal(response.status, 200);
  assert.deepEqual(calls.at(-1), [
    'profile-save',
    { firebaseUid: 'user-from-token' },
    { $set: { name: 'Amina Example', city: '', phone: '+15555550123' } },
  ]);
});

test('rejects halal keyword-style classification values instead of asserting halal', async () => {
  const response = await request(app)
    .post('/api/v1/favorites')
    .set('Authorization', 'Bearer valid-test-token')
    .send({
      barcode: '0123456789012',
      productName: 'Food',
      classification: 'halal',
    });

  assert.equal(response.status, 400);
});

test('deduplicates guest-history sync items and scopes upserts to verified uid', async () => {
  const response = await request(app)
    .post('/api/v1/history/sync')
    .set('Authorization', 'Bearer valid-test-token')
    .send({
      items: [
        { barcode: '0123456789012', productName: 'Older name', scanDate: '2026-01-01' },
        { barcode: '0123456789012', productName: 'Latest name', scanDate: '2026-01-02' },
      ],
    });

  assert.equal(response.status, 200);
  assert.deepEqual(response.body, { synced: 1 });
  const [, operations] = calls.at(-1);
  assert.equal(operations.length, 1);
  assert.deepEqual(operations[0].updateOne.filter, {
    firebaseUid: 'user-from-token',
    barcode: '0123456789012',
  });
  assert.deepEqual(operations[0].updateOne.update.$set.firebaseUid, 'user-from-token');
  assert.equal(operations[0].updateOne.update.$set.productName, 'Latest name');
  assert.equal(operations[0].updateOne.update.$setOnInsert, undefined);
});

test('clears only the signed-in user history', async () => {
  const response = await request(app)
    .delete('/api/v1/history')
    .set('Authorization', 'Bearer valid-test-token');

  assert.equal(response.status, 204);
  assert.deepEqual(calls.at(-1), [
    'scan-delete-all',
    { firebaseUid: 'user-from-token' },
  ]);
});

test('new product submissions remain pending review', async () => {
  const response = await request(app)
    .post('/api/v1/submissions')
    .set('Authorization', 'Bearer valid-test-token')
    .send({
      barcode: '0123456789012',
      productName: 'Submitted food',
      ingredients: 'Flour, water',
    });

  assert.equal(response.status, 201);
  assert.deepEqual(response.body, { id: 'submission-id', status: 'pending' });
});

test('backend config refuses to start without Firebase and Mongo settings', () => {
  assert.throws(
    () => readConfig({ MONGODB_URI: '', PORT: '3000' }),
    /Missing required backend settings/,
  );
});
