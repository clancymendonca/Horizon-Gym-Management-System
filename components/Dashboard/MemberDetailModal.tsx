'use client'

import Image from 'next/image'
import { Member } from '@/types'

interface MemberDetailModalProps {
  member: Member
  onClose: () => void
}

export default function MemberDetailModal({ member, onClose }: MemberDetailModalProps) {
  return (
    <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50 p-4">
      <div className="dark:bg-gray-800 rounded-lg shadow-xl max-w-2xl w-full max-h-[90vh] overflow-y-auto" style={{ backgroundColor: 'hsl(180, 12%, 8%)' }}>
        <div className="flex items-center justify-between p-6 border-b" style={{ borderColor: 'hsl(180, 4%, 20%)' }}>
          <h2 className="text-2xl font-bold dark:text-white" style={{ color: 'hsl(180, 4%, 98%)' }}>Member Details</h2>
          <button
            onClick={onClose}
            className="text-gray-400 hover:text-gray-600 dark:hover:text-gray-200"
          >
            <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
            </svg>
          </button>
        </div>

        <div className="p-6">
          <div className="flex flex-col items-center mb-6">
            {member.memberImage ? (
              <Image
                src={member.memberImage.startsWith('http') ? member.memberImage : `/uploads/${member.memberImage}`}
                alt={member.memberName}
                width={125}
                height={125}
                className="rounded-full object-cover"
                onError={(e) => {
                  const target = e.target as HTMLImageElement
                  target.src = '/placeholder-avatar.svg'
                }}
              />
            ) : (
              <div className="w-32 h-32 rounded-full bg-gray-300 dark:bg-gray-600 flex items-center justify-center">
                <span className="text-4xl text-gray-600 dark:text-gray-300">
                  {member.memberName.charAt(0).toUpperCase()}
                </span>
              </div>
            )}
          </div>

          <div className="space-y-4">
            <div className="flex justify-between items-center py-2 border-b" style={{ borderColor: 'hsl(180, 4%, 20%)' }}>
              <span className="font-semibold dark:text-gray-300" style={{ color: 'hsl(180, 4%, 72%)' }}>Member ID:</span>
              <span className="dark:text-white" style={{ color: 'hsl(180, 4%, 98%)' }}>{member.memberId}</span>
            </div>
            <div className="flex justify-between items-center py-2 border-b" style={{ borderColor: 'hsl(180, 4%, 20%)' }}>
              <span className="font-semibold text-gray-700 dark:text-gray-300">Member Name:</span>
              <span className="text-gray-900 dark:text-white">{member.memberName}</span>
            </div>
            <div className="flex justify-between items-center py-2 border-b" style={{ borderColor: 'hsl(180, 4%, 20%)' }}>
              <span className="font-semibold text-gray-700 dark:text-gray-300">Join Date:</span>
              <span className="text-gray-900 dark:text-white">
                {new Date(member.joinDate).toLocaleDateString()}
              </span>
            </div>
            <div className="flex justify-between items-center py-2 border-b" style={{ borderColor: 'hsl(180, 4%, 20%)' }}>
              <span className="font-semibold text-gray-700 dark:text-gray-300">Membership Package:</span>
              <span className="text-gray-900 dark:text-white">{member.membershipPackage}</span>
            </div>
            <div className="flex justify-between items-center py-2 border-b" style={{ borderColor: 'hsl(180, 4%, 20%)' }}>
              <span className="font-semibold text-gray-700 dark:text-gray-300">Expiry Date:</span>
              <span className="text-gray-900 dark:text-white">
                {new Date(member.packageExpiry).toLocaleDateString()}
              </span>
            </div>
            {member.memberPhone && (
              <div className="flex justify-between items-center py-2 border-b" style={{ borderColor: 'hsl(180, 4%, 20%)' }}>
                <span className="font-semibold text-gray-700 dark:text-gray-300">Phone Number:</span>
                <span className="text-gray-900 dark:text-white">{member.memberPhone}</span>
              </div>
            )}
            {member.memberEmail && (
              <div className="flex justify-between items-center py-2 border-b" style={{ borderColor: 'hsl(180, 4%, 20%)' }}>
                <span className="font-semibold text-gray-700 dark:text-gray-300">Email:</span>
                <span className="text-gray-900 dark:text-white">{member.memberEmail}</span>
              </div>
            )}
            {member.memberAge && (
              <div className="flex justify-between items-center py-2 border-b" style={{ borderColor: 'hsl(180, 4%, 20%)' }}>
                <span className="font-semibold text-gray-700 dark:text-gray-300">Age:</span>
                <span className="text-gray-900 dark:text-white">{member.memberAge}</span>
              </div>
            )}
            {member.memberAddress && (
              <div className="flex justify-between items-center py-2 border-b" style={{ borderColor: 'hsl(180, 4%, 20%)' }}>
                <span className="font-semibold text-gray-700 dark:text-gray-300">Address:</span>
                <span className="text-gray-900 dark:text-white">{member.memberAddress}</span>
              </div>
            )}
            {member.memberGender && (
              <div className="flex justify-between items-center py-2 border-b" style={{ borderColor: 'hsl(180, 4%, 20%)' }}>
                <span className="font-semibold text-gray-700 dark:text-gray-300">Gender:</span>
                <span className="text-gray-900 dark:text-white capitalize">{member.memberGender}</span>
              </div>
            )}
          </div>

          <div className="mt-6">
            <button
              onClick={onClose}
              className="btn btn-primary w-full"
            >
              Go Back
            </button>
          </div>
        </div>
      </div>
    </div>
  )
}
