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

// PUT update package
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
    const { packageName, packagePrice, packageDuration } = body

    const { data, error } = await supabaseAdmin
      .from('package_details')
      .update({
        package_name: packageName,
        package_price: packagePrice,
        package_duration: packageDuration,
        updated_at: new Date().toISOString(),
      })
      .eq('packageid', params.id)
      .select()
      .single()

    if (error) {
      throw error
    }

    return NextResponse.json({ success: true, data })
  } catch (error: any) {
    console.error('Error updating package:', error)
    return NextResponse.json(
      { error: error.message || 'Failed to update package' },
      { status: 500 }
    )
  }
}
