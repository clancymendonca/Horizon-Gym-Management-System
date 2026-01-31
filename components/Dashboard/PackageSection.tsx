'use client'

import { useState, useEffect } from 'react'
import toast from 'react-hot-toast'
import { fetchWithAuth } from '@/lib/utils'
import { Package } from '@/types'
import EditPackageModal from './EditPackageModal'

export default function PackageSection() {
  const [packages, setPackages] = useState<Package[]>([])
  const [editingPackage, setEditingPackage] = useState<Package | null>(null)
  const [isLoading, setIsLoading] = useState(true)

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
      toast.error('Failed to load packages')
    } finally {
      setIsLoading(false)
    }
  }

  const handlePackageUpdated = () => {
    loadPackages()
    setEditingPackage(null)
  }

  if (isLoading) {
    return <div className="text-center py-8">Loading packages...</div>
  }

  return (
    <div className="grid md:grid-cols-2 lg:grid-cols-3 gap-6">
      {packages.map((pkg) => (
        <div key={pkg.packageid} className="card">
          <div className="space-y-4">
            <div>
              <h3 className="text-xl font-bold text-gray-900 dark:text-white mb-2">
                {pkg.package_name}
              </h3>
              <div className="space-y-2 text-sm">
                <div className="flex justify-between">
                  <span className="text-gray-600 dark:text-gray-400">Price:</span>
                  <span className="font-semibold text-gray-900 dark:text-white">
                    ₹{pkg.package_price.toFixed(2)}
                  </span>
                </div>
                <div className="flex justify-between">
                  <span className="text-gray-600 dark:text-gray-400">Duration:</span>
                  <span className="font-semibold text-gray-900 dark:text-white">
                    {pkg.package_duration}
                  </span>
                </div>
              </div>
            </div>
            <button
              onClick={() => setEditingPackage(pkg)}
              className="btn btn-primary w-full"
            >
              Edit
            </button>
          </div>
        </div>
      ))}

      {editingPackage && (
        <EditPackageModal
          pkg={editingPackage}
          onClose={() => setEditingPackage(null)}
          onSuccess={handlePackageUpdated}
        />
      )}
    </div>
  )
}
