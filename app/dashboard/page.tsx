'use client'

import { useState, useEffect } from 'react'
import { useRouter } from 'next/navigation'
import { getAuthToken, fetchWithAuth } from '@/lib/utils'
import Sidebar from '@/components/Dashboard/Sidebar'
import MemberSection from '@/components/Dashboard/MemberSection'
import AnalyticsSection from '@/components/Dashboard/AnalyticsSection'
import PackageSection from '@/components/Dashboard/PackageSection'
import MailEditorSection from '@/components/Dashboard/MailEditorSection'
import ReminderSection from '@/components/Dashboard/ReminderSection'

export default function DashboardPage() {
  const router = useRouter()
  const [activeSection, setActiveSection] = useState('member')
  const [isAuthenticated, setIsAuthenticated] = useState(false)
  const [isLoading, setIsLoading] = useState(true)

  useEffect(() => {
    checkAuth()
  }, [])

  const checkAuth = async () => {
    const token = getAuthToken()
    if (!token) {
      router.push('/login')
      return
    }

    try {
      const response = await fetch('/api/auth/verify', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ token }),
      })

      const data = await response.json()
      if (data.valid) {
        setIsAuthenticated(true)
      } else {
        router.push('/login')
      }
    } catch (error) {
      console.error('Auth check error:', error)
      router.push('/login')
    } finally {
      setIsLoading(false)
    }
  }

  if (isLoading) {
    return (
      <div className="min-h-screen flex items-center justify-center">
        <div className="text-center">
          <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-primary-600 mx-auto"></div>
          <p className="mt-4 text-gray-600 dark:text-gray-400">Loading...</p>
        </div>
      </div>
    )
  }

  if (!isAuthenticated) {
    return null
  }

  return (
    <div className="min-h-screen" style={{ backgroundColor: 'hsl(180, 12%, 8%)' }}>
      <div className="flex">
        <Sidebar activeSection={activeSection} onSectionChange={setActiveSection} />

        <main className="flex-1 md:ml-64 p-6">
          <div className="mb-6">
            <h1 className="text-3xl font-bold text-gray-900 dark:text-white capitalize">
              {activeSection === 'member' && 'Members'}
              {activeSection === 'analytic' && 'Analytics'}
              {activeSection === 'package' && 'Package'}
              {activeSection === 'maileditor' && 'Mail'}
              {activeSection === 'reminder' && 'Reminder'}
            </h1>
          </div>

          {activeSection === 'member' && <MemberSection />}
          {activeSection === 'analytic' && <AnalyticsSection />}
          {activeSection === 'package' && <PackageSection />}
          {activeSection === 'maileditor' && <MailEditorSection />}
          {activeSection === 'reminder' && <ReminderSection />}
        </main>
      </div>
    </div>
  )
}
