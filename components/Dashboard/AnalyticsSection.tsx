'use client'

import { useState, useEffect } from 'react'
import { fetchWithAuth } from '@/lib/utils'
import { Member, Package } from '@/types'
import { PieChart, Pie, Cell, BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer } from 'recharts'

const COLORS = ['#0088FE', '#00C49F', '#FFBB28', '#FF8042', '#8884d8', '#82ca9d']

export default function AnalyticsSection() {
  const [members, setMembers] = useState<Member[]>([])
  const [packages, setPackages] = useState<Package[]>([])
  const [isLoading, setIsLoading] = useState(true)

  useEffect(() => {
    loadData()
  }, [])

  const loadData = async () => {
    try {
      const [membersRes, packagesRes] = await Promise.all([
        fetchWithAuth('/api/members'),
        fetchWithAuth('/api/packages'),
      ])

      const membersData = await membersRes.json()
      const packagesData = await packagesRes.json()

      if (membersData.success) {
        setMembers(membersData.data)
      }
      if (packagesData.success) {
        setPackages(packagesData.data)
      }
    } catch (error) {
      console.error('Error loading analytics data:', error)
    } finally {
      setIsLoading(false)
    }
  }

  // Package distribution data
  const packageDistribution = packages.map((pkg) => {
    const count = members.filter((m) => m.membershipPackage === pkg.package_name).length
    return {
      name: pkg.package_name,
      value: count,
    }
  })

  // Gender distribution
  const genderDistribution = [
    {
      name: 'Male',
      value: members.filter((m) => m.memberGender === 'male').length,
    },
    {
      name: 'Female',
      value: members.filter((m) => m.memberGender === 'female').length,
    },
    {
      name: 'Other',
      value: members.filter((m) => m.memberGender === 'other' || !m.memberGender).length,
    },
  ]

  // Monthly join data
  const monthlyJoins = members.reduce((acc: any, member) => {
    const month = new Date(member.joinDate).toLocaleDateString('en-US', { month: 'short', year: 'numeric' })
    acc[month] = (acc[month] || 0) + 1
    return acc
  }, {})

  const monthlyData = Object.entries(monthlyJoins)
    .map(([month, count]) => ({ month, count }))
    .sort((a, b) => new Date(a.month).getTime() - new Date(b.month).getTime())
    .slice(-12) // Last 12 months

  if (isLoading) {
    return <div className="text-center py-8">Loading analytics...</div>
  }

  return (
    <div className="grid md:grid-cols-2 gap-6">
      {/* Package Distribution */}
      <div className="card">
        <h3 className="text-xl font-bold text-gray-900 dark:text-white mb-4">
          Package Distribution
        </h3>
        <ResponsiveContainer width="100%" height={300}>
          <PieChart>
            <Pie
              data={packageDistribution}
              cx="50%"
              cy="50%"
              labelLine={false}
              label={({ name, percent }) => `${name}: ${(percent * 100).toFixed(0)}%`}
              outerRadius={80}
              fill="#8884d8"
              dataKey="value"
            >
              {packageDistribution.map((entry, index) => (
                <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
              ))}
            </Pie>
            <Tooltip />
          </PieChart>
        </ResponsiveContainer>
      </div>

      {/* Gender Distribution */}
      <div className="card">
        <h3 className="text-xl font-bold text-gray-900 dark:text-white mb-4">
          Gender Distribution
        </h3>
        <ResponsiveContainer width="100%" height={300}>
          <PieChart>
            <Pie
              data={genderDistribution}
              cx="50%"
              cy="50%"
              labelLine={false}
              label={({ name, percent }) => `${name}: ${(percent * 100).toFixed(0)}%`}
              outerRadius={80}
              fill="#8884d8"
              dataKey="value"
            >
              {genderDistribution.map((entry, index) => (
                <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
              ))}
            </Pie>
            <Tooltip />
          </PieChart>
        </ResponsiveContainer>
      </div>

      {/* Monthly Joins */}
      <div className="card md:col-span-2">
        <h3 className="text-xl font-bold text-gray-900 dark:text-white mb-4">
          Monthly Member Joins
        </h3>
        <ResponsiveContainer width="100%" height={300}>
          <BarChart data={monthlyData}>
            <CartesianGrid strokeDasharray="3 3" />
            <XAxis dataKey="month" />
            <YAxis />
            <Tooltip />
            <Legend />
            <Bar dataKey="count" fill="#0088FE" />
          </BarChart>
        </ResponsiveContainer>
      </div>
    </div>
  )
}
