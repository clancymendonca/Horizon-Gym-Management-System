import bcrypt from 'bcryptjs'
import jwt from 'jsonwebtoken'
import { supabaseAdmin } from './supabase'

const JWT_SECRET = process.env.JWT_SECRET || 'your-secret-key-change-in-production'

export interface AuthResult {
  success: boolean
  token?: string
  error?: string
}

export async function authenticateUser(username: string, password: string): Promise<AuthResult> {
  try {
    // Query admin user from database
    const { data, error } = await supabaseAdmin
      .from('admin_users')
      .select('*')
      .eq('username', username.toLowerCase())
      .single()

    if (error || !data) {
      return { success: false, error: 'Invalid username or password' }
    }

    // Verify password
    const isValid = await bcrypt.compare(password.toLowerCase(), data.password_hash)
    
    if (!isValid) {
      return { success: false, error: 'Invalid username or password' }
    }

    // Generate JWT token
    const token = jwt.sign(
      { userId: data.id, username: data.username },
      JWT_SECRET,
      { expiresIn: '7d' }
    )

    return { success: true, token }
  } catch (error) {
    console.error('Authentication error:', error)
    return { success: false, error: 'Authentication failed' }
  }
}

export function verifyToken(token: string): { valid: boolean; payload?: any } {
  try {
    const payload = jwt.verify(token, JWT_SECRET)
    return { valid: true, payload }
  } catch (error) {
    return { valid: false }
  }
}
