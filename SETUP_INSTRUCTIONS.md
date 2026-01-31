# Setup Instructions - Step by Step

## ✅ Step 1: Assets Moved (COMPLETED)
Assets folder has been copied to `public/assets/`

## 📋 Step 2: Set Up Supabase

### 2.1 Create Supabase Account
1. Go to [https://supabase.com](https://supabase.com)
2. Sign up for a free account
3. Click "New Project"

### 2.2 Create Project
1. Enter project name: `horizon-gym` (or any name)
2. Enter a database password (save this securely!)
3. Choose a region closest to you
4. Click "Create new project"
5. Wait 2-3 minutes for the project to be created

### 2.3 Get Your Credentials
1. Once project is ready, go to **Settings** (gear icon) → **API**
2. You'll see:
   - **Project URL** (e.g., `https://xxxxx.supabase.co`)
   - **anon public** key (starts with `eyJ...`)
   - **service_role secret** key (starts with `eyJ...` - keep this secret!)

### 2.4 Create Database Tables
1. In Supabase dashboard, click **SQL Editor** (left sidebar)
2. Click **New Query**
3. Open the file `supabase/schema.sql` from this project
4. Copy ALL the SQL code
5. Paste it into the SQL Editor
6. Click **Run** (or press Ctrl+Enter)
7. You should see "Success. No rows returned"

## 🔐 Step 3: Configure Environment Variables

1. Create a file named `.env.local` in the project root
2. Copy this template and fill in your values:

```env
NEXT_PUBLIC_SUPABASE_URL=https://your-project-id.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_anon_key_here
SUPABASE_SERVICE_ROLE_KEY=your_service_role_key_here
JWT_SECRET=9f9959073faf1187b514d853d1b4a75413ce75025234a83a77d6def7cbcf2f7f
```

**Replace:**
- `your-project-id` with your actual Supabase project ID
- `your_anon_key_here` with your anon public key
- `your_service_role_key_here` with your service_role secret key
- The JWT_SECRET is already generated (you can use it or generate a new one)

## 👤 Step 4: Set Up Admin User

After creating `.env.local` with your Supabase credentials, run:

```bash
node scripts/setup-admin.js
```

This will create an admin user with:
- **Username**: `admin`
- **Password**: `admin`

⚠️ **Important**: Change these credentials in production!

## 🚀 Step 5: Start the Development Server

```bash
npm run dev
```

The application will start at: **http://localhost:3000**

## 🎯 Step 6: Test the Application

1. **Landing Page**: http://localhost:3000
2. **Login Page**: http://localhost:3000/login
   - Username: `admin`
   - Password: `admin`
3. **Dashboard**: http://localhost:3000/dashboard (after login)

## 🔧 Troubleshooting

### "Missing Supabase environment variables"
- Make sure `.env.local` exists in the project root
- Check that all variables are filled in correctly
- Restart the dev server after creating/editing `.env.local`

### "Error setting up admin"
- Make sure you've run the SQL schema in Supabase
- Verify your `SUPABASE_SERVICE_ROLE_KEY` is correct
- Check that the `admin_users` table exists in Supabase

### "Failed to fetch members"
- Verify your Supabase credentials in `.env.local`
- Check browser console for detailed errors
- Make sure database tables were created successfully

### Images not loading
- Images should be in `public/assets/img/`
- Check that the assets were copied correctly
- Verify image paths in the code match your file structure

## 📝 Next Steps

1. ✅ Assets moved to public folder
2. ⏳ Set up Supabase project
3. ⏳ Run database schema
4. ⏳ Create `.env.local` file
5. ⏳ Run admin setup script
6. ⏳ Start development server

## 🎉 You're All Set!

Once you complete steps 2-5, your application will be ready to use!
