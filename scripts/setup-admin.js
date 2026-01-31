/**
 * Setup script to create admin user with hashed password
 * Run this with: node scripts/setup-admin.js
 * 
 * Note: This requires the Supabase service role key to be set in environment variables
 */

const bcrypt = require('bcryptjs')
const { createClient } = require('@supabase/supabase-js')
require('dotenv').config({ path: '.env.local' })

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL
const supabaseServiceKey = process.env.SUPABASE_SERVICE_ROLE_KEY

if (!supabaseUrl || !supabaseServiceKey) {
  console.error('Error: Missing Supabase environment variables')
  console.error('Please set NEXT_PUBLIC_SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY in .env.local')
  process.exit(1)
}

const supabase = createClient(supabaseUrl, supabaseServiceKey)

async function setupAdmin() {
  try {
    const username = 'admin'
    const password = 'admin'
    
    // Hash the password
    const passwordHash = await bcrypt.hash(password.toLowerCase(), 10)
    
    // Check if admin already exists
    const { data: existingAdmin } = await supabase
      .from('admin_users')
      .select('*')
      .eq('username', username.toLowerCase())
      .single()
    
    if (existingAdmin) {
      // Update existing admin
      const { error } = await supabase
        .from('admin_users')
        .update({ password_hash: passwordHash })
        .eq('username', username.toLowerCase())
      
      if (error) {
        throw error
      }
      
      console.log('✅ Admin user password updated successfully!')
      console.log(`   Username: ${username}`)
      console.log(`   Password: ${password}`)
    } else {
      // Create new admin
      const { error } = await supabase
        .from('admin_users')
        .insert({
          username: username.toLowerCase(),
          password_hash: passwordHash,
        })
      
      if (error) {
        throw error
      }
      
      console.log('✅ Admin user created successfully!')
      console.log(`   Username: ${username}`)
      console.log(`   Password: ${password}`)
    }
    
    console.log('\n⚠️  IMPORTANT: Change the default password in production!')
    
  } catch (error) {
    console.error('❌ Error setting up admin:', error.message)
    process.exit(1)
  }
}

setupAdmin()
