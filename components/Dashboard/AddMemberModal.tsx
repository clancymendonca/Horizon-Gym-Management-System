'use client'

import { useState, useEffect, FormEvent } from 'react'
import toast from 'react-hot-toast'
import { fetchWithAuth } from '@/lib/utils'
import { Package } from '@/types'

interface AddMemberModalProps {
  onClose: () => void
  onSuccess: () => void
}

export default function AddMemberModal({ onClose, onSuccess }: AddMemberModalProps) {
  const [packages, setPackages] = useState<Package[]>([])
  const [formData, setFormData] = useState({
    memberName: '',
    joinDate: '',
    membershipPackage: '',
    memberPhone: '',
    memberEmail: '',
    dateOfBirth: '',
    memberAddress: '',
    memberGender: 'male',
    memberImage: null as File | null,
  })
  const [isLoading, setIsLoading] = useState(false)

  useEffect(() => {
    loadPackages()
  }, [])

  const loadPackages = async () => {
    try {
      const response = await fetchWithAuth('/api/packages')
      const data = await response.json()
      if (data.success && data.data.length > 0) {
        setPackages(data.data)
        setFormData((prev) => ({
          ...prev,
          membershipPackage: data.data[0].package_name,
        }))
      }
    } catch (error) {
      console.error('Error loading packages:', error)
    }
  }

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault()
    setIsLoading(true)

    try {
      // For now, we'll skip image upload (you can add it later with proper file handling)
      const response = await fetchWithAuth('/api/members', {
        method: 'POST',
        body: JSON.stringify({
          ...formData,
          memberImage: null, // Handle image upload separately if needed
        }),
      })

      const data = await response.json()

      if (response.ok && data.success) {
        toast.success('Member added successfully!')
        onSuccess()
      } else {
        toast.error(data.error || 'Failed to add member')
      }
    } catch (error) {
      console.error('Error adding member:', error)
      toast.error('Failed to add member')
    } finally {
      setIsLoading(false)
    }
  }

  return (
    <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50 p-4">
      <div className="dark:bg-gray-800 rounded-lg shadow-xl max-w-2xl w-full max-h-[90vh] overflow-y-auto" style={{ backgroundColor: 'hsl(180, 12%, 8%)' }}>
        <div className="flex items-center justify-between p-6 border-b" style={{ borderColor: 'hsl(180, 4%, 20%)' }}>
          <h2 className="text-2xl font-bold dark:text-white" style={{ color: 'hsl(180, 4%, 98%)' }}>Add Member</h2>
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
              Member Name
            </label>
            <input
              type="text"
              required
              value={formData.memberName}
              onChange={(e) => setFormData({ ...formData, memberName: e.target.value })}
              className="input"
              placeholder="Member Name"
            />
          </div>

          <div>
            <label className="block text-sm font-medium dark:text-gray-300 mb-1" style={{ color: 'hsl(180, 4%, 72%)' }}>
              Join Date
            </label>
            <input
              type="date"
              required
              value={formData.joinDate}
              onChange={(e) => setFormData({ ...formData, joinDate: e.target.value })}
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

          <div>
            <label className="block text-sm font-medium dark:text-gray-300 mb-1" style={{ color: 'hsl(180, 4%, 72%)' }}>
              Phone Number
            </label>
            <input
              type="tel"
              value={formData.memberPhone}
              onChange={(e) => setFormData({ ...formData, memberPhone: e.target.value })}
              className="input"
              placeholder="Phone"
            />
          </div>

          <div>
            <label className="block text-sm font-medium dark:text-gray-300 mb-1" style={{ color: 'hsl(180, 4%, 72%)' }}>
              Email
            </label>
            <input
              type="email"
              value={formData.memberEmail}
              onChange={(e) => setFormData({ ...formData, memberEmail: e.target.value })}
              className="input"
              placeholder="Email"
            />
          </div>

          <div>
            <label className="block text-sm font-medium dark:text-gray-300 mb-1" style={{ color: 'hsl(180, 4%, 72%)' }}>
              Date of Birth
            </label>
            <input
              type="date"
              value={formData.dateOfBirth}
              onChange={(e) => setFormData({ ...formData, dateOfBirth: e.target.value })}
              className="input"
            />
          </div>

          <div>
            <label className="block text-sm font-medium dark:text-gray-300 mb-1" style={{ color: 'hsl(180, 4%, 72%)' }}>
              Address
            </label>
            <input
              type="text"
              value={formData.memberAddress}
              onChange={(e) => setFormData({ ...formData, memberAddress: e.target.value })}
              className="input"
              placeholder="Address"
            />
          </div>

          <div>
            <label className="block text-sm font-medium dark:text-gray-300 mb-1" style={{ color: 'hsl(180, 4%, 72%)' }}>
              Gender
            </label>
            <select
              value={formData.memberGender}
              onChange={(e) => setFormData({ ...formData, memberGender: e.target.value })}
              className="input"
            >
              <option value="male">Male</option>
              <option value="female">Female</option>
              <option value="other">Other</option>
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
              {isLoading ? 'Submitting...' : 'Submit'}
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}
