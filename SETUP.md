# Quick Setup Guide

## Prerequisites

- Node.js 18+ installed
- npm or yarn
- A Supabase account (free tier available at [supabase.com](https://supabase.com))

## Step-by-Step Setup

### 1. Install Dependencies

```bash
npm install
```

### 2. Set Up Supabase

1. Go to [supabase.com](https://supabase.com) and create a new project
2. Wait for the project to be created (takes a few minutes)
3. Go to **Settings** → **API** to get your credentials:
   - Project URL
   - `anon` `public` key
   - `service_role` `secret` key

### 3. Create Database Tables

1. In Supabase dashboard, go to **SQL Editor**
2. Click **New Query**
3. Copy and paste the contents of `supabase/schema.sql`
4. Click **Run** to execute the SQL

### 4. Configure Environment Variables

1. Copy the example file:
   ```bash
   cp .env.local.example .env.local
   ```

2. Edit `.env.local` and add your Supabase credentials:
   ```env
   NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
   NEXT_PUBLIC_SUPABASE_ANON_KEY=your_anon_key_here
   SUPABASE_SERVICE_ROLE_KEY=your_service_role_key_here
   JWT_SECRET=your_random_secret_key_here
   ```

   **Generate JWT_SECRET:**
   ```bash
   node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
   ```

### 5. Set Up Admin User

Run the setup script to create the default admin user:

```bash
node scripts/setup-admin.js
```

This creates:
- Username: `admin`
- Password: `admin`

⚠️ **Change these credentials in production!**

### 6. Move Assets (Optional)

If you want to keep your existing images:

1. Copy `assets/` folder to `public/assets/`
2. The images should be accessible at `/assets/img/...`

### 7. Start Development Server

```bash
npm run dev
```

### 8. Access the Application

- **Landing Page**: http://localhost:3000
- **Login Page**: http://localhost:3000/login
- **Dashboard**: http://localhost:3000/dashboard (after login)

## Default Login

- **Username**: `admin`
- **Password**: `admin`

## Troubleshooting

### "Missing Supabase environment variables"
- Make sure `.env.local` exists and has all required variables
- Restart the development server after adding environment variables

### "Authentication failed"
- Run `node scripts/setup-admin.js` to create the admin user
- Check that the password hash was created correctly in Supabase

### "Failed to fetch members"
- Check that the database tables were created correctly
- Verify your Supabase credentials in `.env.local`
- Check browser console for detailed error messages

### Images not loading
- Make sure images are in the `public/` folder
- Update image paths in the database if you moved them
- Check that image file names match exactly (case-sensitive)

## Production Deployment

### On Vercel (Recommended)

1. Push your code to GitHub
2. Import project in Vercel
3. Add environment variables in Vercel dashboard
4. Deploy

### Environment Variables for Production

Make sure to set these in your hosting platform:
- `NEXT_PUBLIC_SUPABASE_URL`
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`
- `SUPABASE_SERVICE_ROLE_KEY`
- `JWT_SECRET`

### Security Checklist

- [ ] Change default admin credentials
- [ ] Use a strong JWT_SECRET
- [ ] Enable Row Level Security (RLS) in Supabase if needed
- [ ] Set up proper CORS policies
- [ ] Use HTTPS in production
- [ ] Regularly update dependencies

## Next Steps

- Implement email functionality (see `components/Dashboard/MailEditorSection.tsx`)
- Set up image upload to Supabase Storage
- Customize the design to match your brand
- Add more features as needed
