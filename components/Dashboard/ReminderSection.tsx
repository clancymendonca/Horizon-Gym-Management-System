'use client'

import { useState, useEffect } from 'react'
import Image from 'next/image'
import toast from 'react-hot-toast'
import { fetchWithAuth } from '@/lib/utils'
import { Member } from '@/types'

export default function ReminderSection() {
  const [expiredMembers, setExpiredMembers] = useState<Member[]>([])
  const [isLoading, setIsLoading] = useState(true)

  useEffect(() => {
    loadExpiredMembers()
  }, [])

  const loadExpiredMembers = async () => {
    try {
      const response = await fetchWithAuth('/api/members')
      const data = await response.json()
      if (data.success) {
        const today = new Date()
        today.setHours(0, 0, 0, 0)

        const expired = data.data.filter((member: Member) => {
          const expiryDate = new Date(member.packageExpiry)
          expiryDate.setHours(0, 0, 0, 0)
          return expiryDate <= today
        })

        setExpiredMembers(expired)
      }
    } catch (error) {
      console.error('Error loading expired members:', error)
      toast.error('Failed to load expired members')
    } finally {
      setIsLoading(false)
    }
  }

  const handleSendReminder = async () => {
    if (expiredMembers.length === 0) {
      toast.error('No expired members to send reminders to')
      return
    }

    try {
      // In a real implementation, you would send this to an API endpoint
      // that handles email sending to expired members
      toast.success(`Reminders would be sent to ${expiredMembers.length} expired members`)
    } catch (error) {
      console.error('Error sending reminders:', error)
      toast.error('Failed to send reminders')
    }
  }

  const calculateDaysExpired = (expiryDate: string) => {
    const today = new Date()
    today.setHours(0, 0, 0, 0)
    const expiry = new Date(expiryDate)
    expiry.setHours(0, 0, 0, 0)
    const diffTime = today.getTime() - expiry.getTime()
    const diffDays = Math.floor(diffTime / (1000 * 60 * 60 * 24))
    return diffDays
  }

  if (isLoading) {
    return <div className="text-center py-8">Loading reminders...</div>
  }

  return (
    <div className="space-y-6">
      <div className="card">
        <div className="flex items-center justify-between mb-6">
          <h2 className="text-2xl font-bold dark:text-white" style={{ color: 'hsl(180, 4%, 98%)' }}>Expired Memberships</h2>
          <button
            onClick={handleSendReminder}
            className="btn btn-primary"
            disabled={expiredMembers.length === 0}
          >
            <span className="mr-2">✉️</span>
            Send Reminder
          </button>
        </div>

        {expiredMembers.length === 0 ? (
          <div className="text-center py-8 text-gray-500 dark:text-gray-400">
            No expired memberships found.
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead className="dark:bg-gray-700" style={{ backgroundColor: 'hsl(180, 12%, 12%)' }}>
                <tr>
                  <th className="px-4 py-3 text-left text-xs font-medium dark:text-gray-300 uppercase tracking-wider" style={{ color: 'hsl(180, 4%, 65%)' }}>
                    ID
                  </th>
                  <th className="px-4 py-3 text-left text-xs font-medium dark:text-gray-300 uppercase tracking-wider" style={{ color: 'hsl(180, 4%, 65%)' }}>
                    Image
                  </th>
                  <th className="px-4 py-3 text-left text-xs font-medium dark:text-gray-300 uppercase tracking-wider" style={{ color: 'hsl(180, 4%, 65%)' }}>
                    Name
                  </th>
                  <th className="px-4 py-3 text-left text-xs font-medium dark:text-gray-300 uppercase tracking-wider" style={{ color: 'hsl(180, 4%, 65%)' }}>
                    Join Date
                  </th>
                  <th className="px-4 py-3 text-left text-xs font-medium dark:text-gray-300 uppercase tracking-wider" style={{ color: 'hsl(180, 4%, 65%)' }}>
                    Package Name
                  </th>
                  <th className="px-4 py-3 text-left text-xs font-medium dark:text-gray-300 uppercase tracking-wider" style={{ color: 'hsl(180, 4%, 65%)' }}>
                    Expiry Date
                  </th>
                  <th className="px-4 py-3 text-left text-xs font-medium dark:text-gray-300 uppercase tracking-wider" style={{ color: 'hsl(180, 4%, 65%)' }}>
                    Status
                  </th>
                </tr>
              </thead>
              <tbody className="dark:bg-gray-800 divide-y dark:divide-gray-700" style={{ backgroundColor: 'hsl(180, 12%, 8%)', borderColor: 'hsl(180, 4%, 20%)' } as React.CSSProperties}>
                {expiredMembers.map((member) => (
                  <tr key={member.memberId} className="dark:hover:bg-gray-700" style={{ '--hover-bg': 'hsla(180, 12%, 12%, 1)' } as React.CSSProperties & { '--hover-bg': string }}>
                    <td className="px-4 py-4 whitespace-nowrap text-sm dark:text-white" style={{ color: 'hsl(180, 4%, 98%)' }}>
                      {member.memberId}
                    </td>
                    <td className="px-4 py-4 whitespace-nowrap">
                      {member.memberImage ? (
                        <Image
                          src={member.memberImage.startsWith('http') ? member.memberImage : `/uploads/${member.memberImage}`}
                          alt={member.memberName}
                          width={25}
                          height={25}
                          className="rounded-full object-cover"
                          onError={(e) => {
                            const target = e.target as HTMLImageElement
                            target.src = '/placeholder-avatar.svg'
                          }}
                        />
                      ) : (
                        <div className="w-6 h-6 rounded-full bg-gray-300 dark:bg-gray-600 flex items-center justify-center">
                          <span className="text-xs text-gray-600 dark:text-gray-300">
                            {member.memberName.charAt(0).toUpperCase()}
                          </span>
                        </div>
                      )}
                    </td>
                    <td className="px-4 py-4 whitespace-nowrap text-sm dark:text-white" style={{ color: 'hsl(180, 4%, 98%)' }}>
                      {member.memberName}
                    </td>
                    <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-500 dark:text-gray-400">
                      {new Date(member.joinDate).toLocaleDateString()}
                    </td>
                    <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-500 dark:text-gray-400">
                      {member.membershipPackage}
                    </td>
                    <td className="px-4 py-4 whitespace-nowrap text-sm text-gray-500 dark:text-gray-400">
                      {new Date(member.packageExpiry).toLocaleDateString()}
                    </td>
                    <td className="px-4 py-4 whitespace-nowrap text-sm font-medium text-red-600 dark:text-red-400">
                      EXPIRED ({calculateDaysExpired(member.packageExpiry)} days ago)
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  )
}
