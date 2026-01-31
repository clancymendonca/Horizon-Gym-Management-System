# Migration Guide: PHP to Next.js

This guide helps you migrate from the original PHP-based system to the new Next.js application.

## Key Changes

### 1. Database Migration

The original system used MySQL. The new system uses **Supabase (PostgreSQL)**.

**Migration Steps:**
1. Export your MySQL data
2. Import into Supabase using the schema in `supabase/schema.sql`
3. Adjust data types if needed (MySQL to PostgreSQL)

### 2. File Structure Changes

**Old Structure:**
```
├── components/
│   ├── dashboard.php
│   ├── add_member.php
│   └── ...
├── assets/
│   ├── css/
│   ├── js/
│   └── img/
└── index.html
```

**New Structure:**
```
├── app/
│   ├── api/          # API routes (replaces PHP files)
│   ├── dashboard/    # Dashboard pages
│   └── login/        # Login page
├── components/       # React components
├── lib/             # Utilities (Supabase client, auth)
├── types/           # TypeScript types
└── public/          # Static assets (images, etc.)
```

### 3. Image Upload Handling

**Old:** Images were uploaded to `components/uploads/`

**New:** 
- For now, image paths are stored in the database
- You can implement file upload to Supabase Storage or a cloud service
- Update the image paths in the database to match your storage solution

### 4. Authentication

**Old:** Simple username/password check in JavaScript

**New:** 
- JWT-based authentication
- Password hashing with bcrypt
- Token stored in localStorage
- Protected API routes

### 5. API Endpoints

**Old PHP Files → New API Routes:**

| Old | New |
|-----|-----|
| `add_member.php` | `POST /api/members` |
| `delete.php` | `DELETE /api/members/[id]` |
| `renew.php` | `PUT /api/members/[id]` |
| `display.php` | `GET /api/members/[id]` |
| `package_update.php` | `PUT /api/packages/[id]` |
| `total_count.php` | `GET /api/members/count` |

### 6. Email Functionality

**Old:** PHP Mailer integration

**New:** 
- Email functionality is stubbed out
- You'll need to implement email sending using:
  - Nodemailer
  - SendGrid
  - Resend
  - Or another email service

### 7. Environment Variables

Create a `.env.local` file with:
```env
NEXT_PUBLIC_SUPABASE_URL=your_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_key
SUPABASE_SERVICE_ROLE_KEY=your_service_key
JWT_SECRET=your_secret
```

## Data Migration Checklist

- [ ] Export member data from MySQL
- [ ] Export package data from MySQL
- [ ] Create Supabase tables using schema.sql
- [ ] Import data into Supabase
- [ ] Verify data integrity
- [ ] Update image paths if needed
- [ ] Set up admin user with setup script
- [ ] Test authentication
- [ ] Test all CRUD operations

## Features Preserved

✅ Member management (Add, View, Edit, Delete, Renew)
✅ Package management
✅ Analytics dashboard
✅ Email editor (UI ready, needs backend implementation)
✅ Reminder system (UI ready, needs backend implementation)
✅ Dark mode
✅ Responsive design

## New Features

✨ TypeScript for type safety
✨ Modern React components
✨ Better error handling
✨ Toast notifications
✨ Improved UI/UX with Tailwind CSS

## Next Steps

1. **Set up Supabase project**
2. **Run database schema**
3. **Migrate your data**
4. **Configure environment variables**
5. **Set up admin user**
6. **Test the application**
7. **Implement email functionality** (if needed)
8. **Deploy to production**

## Support

If you encounter issues during migration, check:
- Supabase dashboard for database errors
- Browser console for frontend errors
- Server logs for API errors
- Environment variables are correctly set
