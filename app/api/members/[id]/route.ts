import { NextRequest, NextResponse } from 'next/server'
import { supabaseAdmin } from '@/lib/supabase'
import { verifyToken } from '@/lib/auth'

export const dynamic = 'force-dynamic'

async function verifyAuth(request: NextRequest) {
  const authHeader = request.headers.get('authorization')
  if (!authHeader?.startsWith('Bearer ')) {
    return null
  }
  const token = authHeader.substring(7)
  const result = verifyToken(token)
  return result.valid ? result.payload : null
}

// GET single member
export async function GET(
  request: NextRequest,
  { params }: { params: { id: string } }
) {
  try {
    const auth = await verifyAuth(request)
    if (!auth) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
    }

    const { data, error } = await supabaseAdmin
      .from('member_details')
      .select('*')
      .eq('memberId', params.id)
      .single()

    if (error) {
      throw error
    }

    return NextResponse.json({ success: true, data })
  } catch (error: any) {
    console.error('Error fetching member:', error)
    return NextResponse.json(
      { error: error.message || 'Failed to fetch member' },
      { status: 500 }
    )
  }
}

// DELETE member
export async function DELETE(
  request: NextRequest,
  { params }: { params: { id: string } }
) {
  try {
    const auth = await verifyAuth(request)
    if (!auth) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
    }

    const { error } = await supabaseAdmin
      .from('member_details')
      .delete()
      .eq('memberId', params.id)

    if (error) {
      throw error
    }

    return NextResponse.json({ success: true })
  } catch (error: any) {
    console.error('Error deleting member:', error)
    return NextResponse.json(
      { error: error.message || 'Failed to delete member' },
      { status: 500 }
    )
  }
}

// PUT update member (for renewal)
export async function PUT(
  request: NextRequest,
  { params }: { params: { id: string } }
) {
  try {
    const auth = await verifyAuth(request)
    if (!auth) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
    }

    const body = await request.json()
    const { renewaldate, membershipPackage, memberName } = body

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
    const joinDateTime = new Date(renewaldate)
    const expiryDate = new Date(joinDateTime)
    const duration = packageData.package_duration

    const monthsMatch = duration.match(/(\d+)\s*MONTH/i)
    if (monthsMatch) {
      const months = parseInt(monthsMatch[1])
      expiryDate.setMonth(expiryDate.getMonth() + months)
    }

    const packageExpiry = expiryDate.toISOString().split('T')[0]

    const { data, error } = await supabaseAdmin
      .from('member_details')
      .update({
        joinDate: renewaldate,
        membershipPackage,
        memberName,
        packageExpiry,
      })
      .eq('memberId', params.id)
      .select()
      .single()

    if (error) {
      throw error
    }

    return NextResponse.json({ success: true, data })
  } catch (error: any) {
    console.error('Error updating member:', error)
    return NextResponse.json(
      { error: error.message || 'Failed to update member' },
      { status: 500 }
    )
  }
}
