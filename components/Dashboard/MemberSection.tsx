'use client'

import { useState, useEffect } from 'react'
import Image from 'next/image'
import toast from 'react-hot-toast'
import { fetchWithAuth } from '@/lib/utils'
import { Member } from '@/types'
import AddMemberModal from './AddMemberModal'
import MemberDetailModal from './MemberDetailModal'
import RenewMemberModal from './RenewMemberModal'

export default function MemberSection() {
  const [members, setMembers] = useState<Member[]>([])
  const [totalCount, setTotalCount] = useState(0)
  const [isAddModalOpen, setIsAddModalOpen] = useState(false)
  const [selectedMember, setSelectedMember] = useState<Member | null>(null)
  const [isDetailModalOpen, setIsDetailModalOpen] = useState(false)
  const [renewMember, setRenewMember] = useState<Member | null>(null)
  const [isLoading, setIsLoading] = useState(true)

  useEffect(() => {
    loadMembers()
    loadCount()
  }, [])

  const loadMembers = async () => {
    try {
      const response = await fetchWithAuth('/api/members')
      const data = await response.json()
      if (data.success) {
        setMembers(data.data)
      }
    } catch (error) {
      console.error('Error loading members:', error)
      toast.error('Failed to load members')
    } finally {
      setIsLoading(false)
    }
  }

  const loadCount = async () => {
    try {
      const response = await fetchWithAuth('/api/members/count')
      const data = await response.json()
      if (data.success) {
        setTotalCount(data.count)
      }
    } catch (error) {
      console.error('Error loading count:', error)
    }
  }

  const handleDelete = async (id: number) => {
    if (!confirm('Are you sure you want to delete this member?')) {
      return
    }

    try {
      const response = await fetchWithAuth(`/api/members/${id}`, {
        method: 'DELETE',
      })

      if (response.ok) {
        toast.success('Member deleted successfully')
        loadMembers()
        loadCount()
      } else {
        toast.error('Failed to delete member')
      }
    } catch (error) {
      console.error('Error deleting member:', error)
      toast.error('Failed to delete member')
    }
  }

  const handleMemberAdded = () => {
    loadMembers()
    loadCount()
    setIsAddModalOpen(false)
  }

  return (
    <div className="space-y-6">
      {/* Total Members Card */}
      <div className="card">
        <div className="flex items-center justify-between">
          <div>
            <h3 className="text-gray-500 dark:text-gray-400 text-sm font-medium">Total Members</h3>
            <p className="text-3xl font-bold dark:text-white mt-2" style={{ color: 'hsl(180, 4%, 98%)' }}>{totalCount}</p>
          </div>
          <div className="text-4xl">👥</div>
        </div>
      </div>

      {/* Members Table */}
      <div className="card">
        <div className="flex items-center justify-between mb-6">
          <h2 className="text-2xl font-bold dark:text-white" style={{ color: 'hsl(180, 4%, 98%)' }}>Members</h2>
          <button
            onClick={() => setIsAddModalOpen(true)}
            className="btn btn-primary"
          >
            Add Member
          </button>
        </div>

        {isLoading ? (
          <div className="text-center py-8">Loading...</div>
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
                    Membership
                  </th>
                  <th className="px-4 py-3 text-left text-xs font-medium dark:text-gray-300 uppercase tracking-wider" style={{ color: 'hsl(180, 4%, 65%)' }}>
                    Actions
                  </th>
                </tr>
              </thead>
              <tbody className="divide-y dark:divide-gray-700" style={{ backgroundColor: 'hsl(180, 12%, 8%)', '--tw-divide-opacity': '1', borderColor: 'hsl(180, 4%, 20%)' } as React.CSSProperties}>
                {members.map((member) => (
                  <tr key={member.memberId} className="dark:hover:bg-gray-700" style={{ '--hover-bg': 'hsla(180, 12%, 12%, 1)' } as React.CSSProperties & { '--hover-bg': string }}>
                    <td className="px-4 py-4 whitespace-nowrap text-sm dark:text-white" style={{ color: 'hsl(180, 4%, 98%)' }}>
                      {member.memberId}
                    </td>
                    <td className="px-4 py-4 whitespace-nowrap">
                      {member.memberImage ? (
                        <Image
                          src={member.memberImage.startsWith('http') ? member.memberImage : `/uploads/${member.memberImage}`}
                          alt={member.memberName}
                          width={40}
                          height={40}
                          className="rounded-full object-cover"
                          onError={(e) => {
                            const target = e.target as HTMLImageElement
                            target.src = '/placeholder-avatar.svg'
                          }}
                        />
                      ) : (
                        <div className="w-10 h-10 rounded-full bg-gray-300 dark:bg-gray-600 flex items-center justify-center">
                          <span className="text-gray-600 dark:text-gray-300">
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
                    <td className="px-4 py-4 whitespace-nowrap text-sm font-medium space-x-2">
                      <button
                        onClick={() => {
                          setRenewMember(member)
                        }}
                        className="text-green-600 hover:text-green-900 dark:text-green-400 dark:hover:text-green-300"
                      >
                        Renew
                      </button>
                      <button
                        onClick={() => handleDelete(member.memberId)}
                        className="text-red-600 hover:text-red-900 dark:text-red-400 dark:hover:text-red-300"
                      >
                        Delete
                      </button>
                      <button
                        onClick={() => {
                          setSelectedMember(member)
                          setIsDetailModalOpen(true)
                        }}
                        className="text-blue-600 hover:text-blue-900 dark:text-blue-400 dark:hover:text-blue-300"
                      >
                        View
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      {/* Modals */}
      {isAddModalOpen && (
        <AddMemberModal
          onClose={() => setIsAddModalOpen(false)}
          onSuccess={handleMemberAdded}
        />
      )}

      {isDetailModalOpen && selectedMember && (
        <MemberDetailModal
          member={selectedMember}
          onClose={() => {
            setIsDetailModalOpen(false)
            setSelectedMember(null)
          }}
        />
      )}

      {renewMember && (
        <RenewMemberModal
          member={renewMember}
          onClose={() => setRenewMember(null)}
          onSuccess={() => {
            setRenewMember(null)
            loadMembers()
          }}
        />
      )}
    </div>
  )
}
