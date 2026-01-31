import { NextRequest, NextResponse } from 'next/server'
import { supabaseAdmin } from '@/lib/supabase'
import { verifyToken } from '@/lib/auth'

export const dynamic = 'force-dynamic'

// Helper to verify authentication
async function verifyAuth(request: NextRequest) {
  const authHeader = request.headers.get('authorization')
  if (!authHeader?.startsWith('Bearer ')) {
    return null
  }
  const token = authHeader.substring(7)
  const result = verifyToken(token)
  return result.valid ? result.payload : null
}

// GET all members
export async function GET(request: NextRequest) {
  try {
    const auth = await verifyAuth(request)
    if (!auth) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
    }

    const { data, error } = await supabaseAdmin
      .from('member_details')
      .select('*')
      .order('memberId', { ascending: false })

    if (error) {
      throw error
    }

    return NextResponse.json({ success: true, data })
  } catch (error: any) {
    console.error('Error fetching members:', error)
    return NextResponse.json(
      { error: error.message || 'Failed to fetch members' },
      { status: 500 }
    )
  }
}

// POST create new member
export async function POST(request: NextRequest) {
  try {
    const auth = await verifyAuth(request)
    if (!auth) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
    }

    const body = await request.json()
    const {
      memberName,
      joinDate,
      membershipPackage,
      memberPhone,
      memberEmail,
      memberAddress,
      memberGender,
      dateOfBirth,
      memberImage,
    } = body

    // Calculate age from date of birth
    let memberAge: number | undefined
    if (dateOfBirth) {
      const dob = new Date(dateOfBirth)
      const today = new Date()
      memberAge = today.getFullYear() - dob.getFullYear()
      const monthDiff = today.getMonth() - dob.getMonth()
      if (monthDiff < 0 || (monthDiff === 0 && today.getDate() < dob.getDate())) {
        memberAge--
      }
    }

    // Get package duration
    const { data: packageData, error: packageError } = await supabaseAdmin
      .from('package_details')
      .select('package_duration')
      .eq('package_name', membershipPackage)
      .single()

    if (packageError || !packageData) {
      return NextResponse.json(
        { error: 'Invalid membership package' },
        { status: 400 }
      )
    }

    // Calculate expiry date
    const joinDateTime = new Date(joinDate)
    const expiryDate = new Date(joinDateTime)
    const duration = packageData.package_duration

    // Parse duration (e.g., "1 MONTH", "3 MONTHS")
    const monthsMatch = duration.match(/(\d+)\s*MONTH/i)
    if (monthsMatch) {
      const months = parseInt(monthsMatch[1])
      expiryDate.setMonth(expiryDate.getMonth() + months)
    }

    const packageExpiry = expiryDate.toISOString().split('T')[0]

    const { data, error } = await supabaseAdmin
      .from('member_details')
      .insert({
        memberName,
        joinDate,
        membershipPackage,
        memberPhone,
        memberEmail,
        memberAddress,
        memberGender,
        dateOfBirth,
        memberAge,
        memberImage: memberImage || null,
        packageExpiry,
      })
      .select()
      .single()

    if (error) {
      throw error
    }

    return NextResponse.json({ success: true, data }, { status: 201 })
  } catch (error: any) {
    console.error('Error creating member:', error)
    return NextResponse.json(
      { error: error.message || 'Failed to create member' },
      { status: 500 }
    )
  }
}
