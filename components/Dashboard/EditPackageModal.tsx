'use client'

import { useState, FormEvent } from 'react'
import toast from 'react-hot-toast'
import { fetchWithAuth } from '@/lib/utils'
import { Package } from '@/types'

interface EditPackageModalProps {
  pkg: Package
  onClose: () => void
  onSuccess: () => void
}

export default function EditPackageModal({ pkg, onClose, onSuccess }: EditPackageModalProps) {
  const [formData, setFormData] = useState({
    packageName: pkg.package_name,
    packagePrice: pkg.package_price.toString(),
    packageDuration: pkg.package_duration,
  })
  const [isLoading, setIsLoading] = useState(false)

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault()
    setIsLoading(true)

    try {
      const response = await fetchWithAuth(`/api/packages/${pkg.packageid}`, {
        method: 'PUT',
        body: JSON.stringify({
          packageName: formData.packageName,
          packagePrice: parseFloat(formData.packagePrice),
          packageDuration: formData.packageDuration,
        }),
      })

      const data = await response.json()

      if (response.ok && data.success) {
        toast.success('Package updated successfully!')
        onSuccess()
      } else {
        toast.error(data.error || 'Failed to update package')
      }
    } catch (error) {
      console.error('Error updating package:', error)
      toast.error('Failed to update package')
    } finally {
      setIsLoading(false)
    }
  }

  return (
    <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50 p-4">
      <div className="dark:bg-gray-800 rounded-lg shadow-xl max-w-md w-full" style={{ backgroundColor: 'hsl(180, 12%, 8%)' }}>
        <div className="flex items-center justify-between p-6 border-b" style={{ borderColor: 'hsl(180, 4%, 20%)' }}>
          <h2 className="text-2xl font-bold dark:text-white" style={{ color: 'hsl(180, 4%, 98%)' }}>Edit Package</h2>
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
              Package Name
            </label>
            <input
              type="text"
              required
              value={formData.packageName}
              onChange={(e) => setFormData({ ...formData, packageName: e.target.value })}
              className="input"
              placeholder="Package Name"
            />
          </div>

          <div>
            <label className="block text-sm font-medium dark:text-gray-300 mb-1" style={{ color: 'hsl(180, 4%, 72%)' }}>
              Duration
            </label>
            <select
              required
              value={formData.packageDuration}
              onChange={(e) => setFormData({ ...formData, packageDuration: e.target.value })}
              className="input"
            >
              <option>1 MONTH</option>
              <option>3 MONTHS</option>
              <option>6 MONTHS</option>
              <option>12 MONTHS</option>
            </select>
          </div>

          <div>
            <label className="block text-sm font-medium dark:text-gray-300 mb-1" style={{ color: 'hsl(180, 4%, 72%)' }}>
              Price
            </label>
            <input
              type="number"
              step="0.01"
              required
              value={formData.packagePrice}
              onChange={(e) => setFormData({ ...formData, packagePrice: e.target.value })}
              className="input"
              placeholder="Price"
            />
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
              {isLoading ? 'Updating...' : 'Submit'}
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}
