'use client'

import { useState, useEffect, FormEvent } from 'react'
import toast from 'react-hot-toast'
import { fetchWithAuth } from '@/lib/utils'
import { Member, Package } from '@/types'

interface RenewMemberModalProps {
  member: Member
  onClose: () => void
  onSuccess: () => void
}

export default function RenewMemberModal({ member, onClose, onSuccess }: RenewMemberModalProps) {
  const [packages, setPackages] = useState<Package[]>([])
  const [formData, setFormData] = useState({
    renewaldate: new Date().toISOString().split('T')[0],
    membershipPackage: member.membershipPackage,
  })
  const [isLoading, setIsLoading] = useState(false)

  useEffect(() => {
    loadPackages()
  }, [])

  const loadPackages = async () => {
    try {
      const response = await fetchWithAuth('/api/packages')
      const data = await response.json()
      if (data.success) {
        setPackages(data.data)
      }
    } catch (error) {
      console.error('Error loading packages:', error)
    }
  }

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault()
    setIsLoading(true)

    try {
      const response = await fetchWithAuth(`/api/members/${member.memberId}`, {
        method: 'PUT',
        body: JSON.stringify({
          memberId: member.memberId,
          memberName: member.memberName,
          renewaldate: formData.renewaldate,
          membershipPackage: formData.membershipPackage,
        }),
      })

      const data = await response.json()

      if (response.ok && data.success) {
        toast.success('Membership renewed successfully!')
        onSuccess()
      } else {
        toast.error(data.error || 'Failed to renew membership')
      }
    } catch (error) {
      console.error('Error renewing membership:', error)
      toast.error('Failed to renew membership')
    } finally {
      setIsLoading(false)
    }
  }

  return (
    <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50 p-4">
      <div className="dark:bg-gray-800 rounded-lg shadow-xl max-w-md w-full" style={{ backgroundColor: 'hsl(180, 12%, 8%)' }}>
        <div className="flex items-center justify-between p-6 border-b" style={{ borderColor: 'hsl(180, 4%, 20%)' }}>
          <h2 className="text-2xl font-bold dark:text-white" style={{ color: 'hsl(180, 4%, 98%)' }}>Update Membership</h2>
          <button
            onClick={onClose}
            className="text-gray-400 hover:text-gray-600 dark:hover:text-gray-200"
          >
            <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
            </svg>
          </button>
        </div>

        <form onSubmit={handleSubmit} className="p-6 space-y-4">
          <div>
            <label className="block text-sm font-medium dark:text-gray-300 mb-1" style={{ color: 'hsl(180, 4%, 72%)' }}>
              Member ID
            </label>
            <input
              type="text"
              value={member.memberId}
              disabled
              className="input dark:bg-gray-700"
              style={{ backgroundColor: 'hsl(180, 12%, 12%)' }}
            />
          </div>

          <div>
            <label className="block text-sm font-medium dark:text-gray-300 mb-1" style={{ color: 'hsl(180, 4%, 72%)' }}>
              Member Name
            </label>
            <input
              type="text"
              value={member.memberName}
              disabled
              className="input dark:bg-gray-700"
              style={{ backgroundColor: 'hsl(180, 12%, 12%)' }}
            />
          </div>

          <div>
            <label className="block text-sm font-medium dark:text-gray-300 mb-1" style={{ color: 'hsl(180, 4%, 72%)' }}>
              Renewal Date
            </label>
            <input
              type="date"
              required
              value={formData.renewaldate}
              onChange={(e) => setFormData({ ...formData, renewaldate: e.target.value })}
              className="input"
            />
          </div>

          <div>
            <label className="block text-sm font-medium dark:text-gray-300 mb-1" style={{ color: 'hsl(180, 4%, 72%)' }}>
              Membership Package
            </label>
            <select
              required
              value={formData.membershipPackage}
              onChange={(e) => setFormData({ ...formData, membershipPackage: e.target.value })}
              className="input"
            >
              {packages.map((pkg) => (
                <option key={pkg.packageid} value={pkg.package_name}>
                  {pkg.package_name} - {pkg.package_duration}
                </option>
              ))}
            </select>
          </div>

          <div className="flex justify-end space-x-4 pt-4">
            <button
              type="button"
              onClick={onClose}
              className="btn btn-secondary"
              disabled={isLoading}
            >
              Cancel
            </button>
            <button
              type="submit"
              className="btn btn-primary"
              disabled={isLoading}
            >
              {isLoading ? 'Updating...' : 'Update'}
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}
