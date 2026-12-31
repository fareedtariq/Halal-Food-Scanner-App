import mongoose from 'mongoose';

const { Schema } = mongoose;

const profileSchema = new Schema(
  {
    firebaseUid: { type: String, required: true, unique: true, index: true },
    name: { type: String, required: true, trim: true, maxlength: 100 },
    city: { type: String, default: '', trim: true, maxlength: 100 },
    phone: { type: String, default: '', trim: true, maxlength: 32 },
  },
  { timestamps: true },
);

const favoriteSchema = new Schema(
  {
    firebaseUid: { type: String, required: true, index: true },
    barcode: { type: String, required: true, trim: true },
    productName: { type: String, required: true, trim: true, maxlength: 300 },
    brand: { type: String, default: '', trim: true, maxlength: 300 },
    imageUrl: { type: String, default: '', maxlength: 2048 },
    classification: {
      type: String,
      enum: ['haram', 'doubtful', 'labelled_halal', 'not_verified'],
      default: 'not_verified',
    },
  },
  { timestamps: true },
);
favoriteSchema.index({ firebaseUid: 1, barcode: 1 }, { unique: true });

const scanSchema = new Schema(
  {
    firebaseUid: { type: String, required: true, index: true },
    barcode: { type: String, required: true, trim: true },
    productName: { type: String, default: 'Unknown product', maxlength: 300 },
    brand: { type: String, default: '', maxlength: 300 },
    imageUrl: { type: String, default: '', maxlength: 2048 },
    nutriScore: { type: String, default: '', maxlength: 8 },
    classification: {
      type: String,
      enum: ['haram', 'doubtful', 'labelled_halal', 'not_verified'],
      default: 'not_verified',
    },
    scannedAt: { type: Date, required: true },
  },
  { timestamps: true },
);
scanSchema.index({ firebaseUid: 1, barcode: 1 }, { unique: true });

const feedbackSchema = new Schema(
  {
    firebaseUid: { type: String, required: true, index: true },
    barcode: { type: String, default: '', maxlength: 64 },
    message: { type: String, required: true, maxlength: 3000 },
    status: { type: String, enum: ['pending', 'reviewed'], default: 'pending' },
  },
  { timestamps: true },
);

const submissionSchema = new Schema(
  {
    firebaseUid: { type: String, required: true, index: true },
    barcode: { type: String, required: true, maxlength: 64 },
    productName: { type: String, required: true, maxlength: 300 },
    brand: { type: String, default: '', maxlength: 300 },
    quantity: { type: String, default: '', maxlength: 100 },
    categories: { type: String, default: '', maxlength: 500 },
    ingredients: { type: String, required: true, maxlength: 12000 },
    nutrition: { type: Map, of: String, default: {} },
    imageBase64: { type: String, default: '', select: false },
    status: { type: String, enum: ['pending', 'reviewed'], default: 'pending' },
  },
  { timestamps: true },
);

export const UserProfile =
  mongoose.models.UserProfile ??
  mongoose.model('UserProfile', profileSchema);
export const Favorite =
  mongoose.models.Favorite ?? mongoose.model('Favorite', favoriteSchema);
export const Scan =
  mongoose.models.Scan ?? mongoose.model('Scan', scanSchema);
export const Feedback =
  mongoose.models.Feedback ?? mongoose.model('Feedback', feedbackSchema);
export const ProductSubmission =
  mongoose.models.ProductSubmission ??
  mongoose.model('ProductSubmission', submissionSchema);

export const models = { UserProfile, Favorite, Scan, Feedback, ProductSubmission };
