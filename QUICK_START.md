# Quick Start Guide

Get your Horizon Gym Management System up and running in 5 minutes!

## 1. Install Dependencies

```bash
npm install
```

## 2. Set Up Supabase

1. Create account at [supabase.com](https://supabase.com)
2. Create a new project
3. Go to **SQL Editor** → Run `supabase/schema.sql`
4. Go to **Settings** → **API** → Copy your credentials

## 3. Configure Environment

Create `.env.local`:

```env
NEXT_PUBLIC_SUPABASE_URL=your_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_anon_key
SUPABASE_SERVICE_ROLE_KEY=your_service_key
JWT_SECRET=generate_with: node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

## 4. Set Up Admin

```bash
node scripts/setup-admin.js
```

## 5. Move Assets (Optional)

```bash
# Copy assets to public folder
cp -r assets public/assets
```

## 6. Run

```bash
npm run dev
```

Visit: http://localhost:3000

**Login**: admin / admin

## Done! 🎉

For detailed setup, see [SETUP.md](./SETUP.md)
