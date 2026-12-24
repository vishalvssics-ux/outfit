# Looma (`flutter_outfit`) Backend

Node.js, Express, and MongoDB (Mongoose) backend for the **Looma** (`flutter_outfit`) Flutter application.

## Folder Structure

```text
flutteroutfitbackend/
├── config/
│   └── db.js                   # MongoDB connection
├── controllers/
│   ├── authController.js       # Register, login, social sign-in, forgot/verify/reset password, logout
│   ├── closetController.js     # Closet CRUD, search/filter, favorites, wear tracking
│   ├── homeController.js       # Home dashboard, weather greeting, wardrobe snapshot, pairings
│   ├── notificationController.js # Notifications list, mark read, delete
│   ├── outfitController.js     # Outfits CRUD, today's AI pick, bookmark save, wear log
│   ├── scanController.js       # Outfit scanner, history, save pieces to closet, generate pairings
│   └── userController.js       # Profile, photo upload, style tags, daily alerts, change password
├── middleware/
│   ├── auth.js                 # JWT Bearer authentication middleware
│   ├── errorHandler.js         # 404 & centralized error handler
│   └── upload.js               # Multer image upload middleware (avatars, closet, scans)
├── models/
│   ├── Clothing.js
│   ├── Notification.js
│   ├── OtpVerification.js
│   ├── Outfit.js
│   ├── OutfitScan.js
│   ├── Pairing.js
│   └── User.js
├── routes/
│   ├── authRoutes.js
│   ├── closetRoutes.js
│   ├── homeRoutes.js
│   ├── index.js
│   ├── notificationRoutes.js
│   ├── outfitRoutes.js
│   ├── scanRoutes.js
│   └── userRoutes.js
├── utils/
│   ├── jwt.js
│   ├── mailer.js
│   └── validators.js
├── uploads/                    # Uploaded images (served at /uploads)
├── app.js
├── server.js
├── seed.js
├── .env.example
└── package.json
```

## Quick Start

1. Make sure MongoDB is running locally (default `mongodb://127.0.0.1:27017/flutter_outfit`) or set `MONGODB_URI` in `.env`.
2. Install dependencies:
   ```bash
   cd flutteroutfitbackend
   npm install
   ```
3. (Optional) Seed demo data (Maya Lin account + closet + AI pick + pairings + scan):
   ```bash
   npm run seed
   ```
   Demo credentials: `maya@looma.style` / `Password123`
4. Start the server:
   ```bash
   npm run dev
   ```

## API Endpoints

All protected endpoints expect `Authorization: Bearer <token>`.

### Health
- `GET /api/health`

### Authentication (`/api/auth`)
- `POST /api/auth/register` — `{ fullName, email, password, agreeToTerms }`
- `POST /api/auth/login` — `{ email, password }`
- `POST /api/auth/social` — `{ provider: "google"|"apple", email, fullName, providerId, avatarUrl }`
- `POST /api/auth/forgot-password` — `{ email }` (sends 6-digit OTP; returns `devOtp` in development when SMTP is not configured)
- `POST /api/auth/resend-otp` — `{ email }`
- `POST /api/auth/verify-otp` — `{ email, code }` (returns `resetToken`)
- `POST /api/auth/reset-password` — `{ email, resetToken, newPassword, confirmPassword }`
- `POST /api/auth/logout` *(protected)*

### User Profile & Preferences (`/api/users`) *(protected)*
- `GET /api/users/profile` — User profile + stats (`items`, `outfits`, `saved`)
- `PUT /api/users/profile` — Update `fullName`, `username`, `email`, `bio`, `styleTags`, `styleTitle`
- `POST /api/users/profile/photo` — Multipart upload (`photo` field)
- `PATCH /api/users/preferences` — Update `dailyOutfitAlerts`, `styleTags`, `styleTitle`
- `PUT /api/users/change-password` — `{ currentPassword, newPassword, confirmPassword }`

### Home Dashboard & Pairings (`/api/home`) *(protected)*
- `GET /api/home` — Greeting, weather, today's AI pick, closet pairings, wardrobe snapshot
- `GET /api/home/pairings` — List all closet pairings
- `POST /api/home/pairings` — Create a pairing suggestion
- `GET /api/home/pairings/:id` — Get pairing details
- `PATCH /api/home/pairings/:id/save` — Toggle saved state on a pairing

### Closet (`/api/closet`) *(protected)*
- `GET /api/closet` — Query params: `?category=Tops&search=white&favorite=true`
- `POST /api/closet` — Add clothing item (JSON or multipart `image` field)
- `GET /api/closet/:id` — Get single clothing item
- `PUT /api/closet/:id` — Edit clothing item (JSON or multipart `image` field)
- `PATCH /api/closet/:id/favorite` — Toggle favorite heart
- `PATCH /api/closet/:id/wear` — Increment wear count
- `DELETE /api/closet/:id` — Delete clothing item

### Outfits (`/api/outfits`) *(protected)*
- `GET /api/outfits` — Query params: `?saved=true&aiPick=true&occasion=...`
- `GET /api/outfits/today` — Get or auto-generate today's AI outfit pick
- `POST /api/outfits` — Create outfit
- `GET /api/outfits/:id` — Get single outfit
- `PUT /api/outfits/:id` — Update outfit
- `PATCH /api/outfits/:id/save` — Toggle bookmark save
- `PATCH /api/outfits/:id/wear` — Log outfit wear
- `DELETE /api/outfits/:id` — Delete outfit

### Outfit Scanner (`/api/scans`) *(protected)*
- `GET /api/scans` — Scan history (`?mode=full_outfit|single_item`)
- `POST /api/scans` — Create scan (JSON or multipart `image` field, `mode`, `flashUsed`, `detectedPieces`)
- `GET /api/scans/:id` — Get scan details
- `POST /api/scans/:id/save-to-closet` — Save detected pieces into closet
- `POST /api/scans/:id/pairings` — Generate outfit pairings from scan
- `DELETE /api/scans/:id` — Delete scan from history

### Notifications (`/api/notifications`) *(protected)*
- `GET /api/notifications` — List notifications + `unreadCount`
- `POST /api/notifications` — Create notification
- `PATCH /api/notifications/read-all` — Mark all as read
- `PATCH /api/notifications/:id/read` — Mark one as read
- `DELETE /api/notifications/:id` — Delete notification
