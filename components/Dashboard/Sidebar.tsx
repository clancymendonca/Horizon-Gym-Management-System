'use client'

import { useState } from 'react'
import Link from 'next/link'
import Image from 'next/image'
import { useRouter } from 'next/navigation'
import { removeAuthToken } from '@/lib/utils'

interface SidebarProps {
  activeSection: string
  onSectionChange: (section: string) => void
}

export default function Sidebar({ activeSection, onSectionChange }: SidebarProps) {
  const [isDarkMode, setIsDarkMode] = useState(false)
  const [isSubmenuOpen, setIsSubmenuOpen] = useState(false)
  const router = useRouter()

  const menuItems = [
    { id: 'member', icon: '🏠', label: 'Members' },
    { id: 'analytic', icon: '📊', label: 'Analytics' },
    { id: 'package', icon: '📦', label: 'Package' },
    { id: 'maileditor', icon: '✉️', label: 'Mail' },
    { id: 'reminder', icon: '⏰', label: 'Reminder' },
  ]

  const handleLogout = () => {
    removeAuthToken()
    router.push('/')
  }

  const toggleDarkMode = () => {
    setIsDarkMode(!isDarkMode)
    document.documentElement.classList.toggle('dark')
  }

  return (
    <aside className="fixed left-0 top-0 h-full w-64 bg-gray-800 dark:bg-gray-900 text-white z-40 transform transition-transform duration-300 md:translate-x-0 -translate-x-full md:static">
      <div className="flex items-center justify-between p-4 border-b border-gray-700">
        <Link href="/" className="flex items-center space-x-2">
          <Image
            src="/assets/img/landingpage/logo-nav-inverted.png"
            alt="Horizon Gym"
            width={32}
            height={32}
            className="object-contain"
          />
          <span className="font-bold">HORIZON GYM</span>
        </Link>
        <button
          onClick={() => {
            const sidebar = document.querySelector('aside')
            sidebar?.classList.toggle('-translate-x-full')
          }}
          className="md:hidden text-white"
        >
          <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
          </svg>
        </button>
      </div>

      <nav className="p-4 space-y-2">
        {menuItems.map((item) => (
          <button
            key={item.id}
            onClick={() => onSectionChange(item.id)}
            className={`w-full flex items-center space-x-3 px-4 py-3 rounded-lg transition-colors ${
              activeSection === item.id
                ? 'bg-primary-600 text-white'
                : 'text-gray-300 hover:bg-gray-700'
            }`}
          >
            <span className="text-xl">{item.icon}</span>
            <span>{item.label}</span>
          </button>
        ))}

        <div className="pt-4 border-t border-gray-700">
          <button
            onClick={() => setIsSubmenuOpen(!isSubmenuOpen)}
            className="w-full flex items-center justify-between px-4 py-3 rounded-lg text-gray-300 hover:bg-gray-700 transition-colors"
          >
            <div className="flex items-center space-x-3">
              <span>⚙️</span>
              <span>Settings</span>
            </div>
            <svg
              className={`w-4 h-4 transition-transform ${isSubmenuOpen ? 'rotate-180' : ''}`}
              fill="none"
              stroke="currentColor"
              viewBox="0 0 24 24"
            >
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 9l-7 7-7-7" />
            </svg>
          </button>

          {isSubmenuOpen && (
            <div className="mt-2 ml-4 space-y-2">
              <button
                onClick={toggleDarkMode}
                className="w-full flex items-center justify-between px-4 py-2 rounded-lg text-gray-300 hover:bg-gray-700 transition-colors"
              >
                <span>Dark Mode</span>
                <div
                  className={`w-12 h-6 rounded-full transition-colors ${
                    isDarkMode ? 'bg-primary-600' : 'bg-gray-600'
                  }`}
                >
                  <div
                    className={`w-5 h-5 bg-white rounded-full transition-transform ${
                      isDarkMode ? 'translate-x-6' : 'translate-x-0.5'
                    } mt-0.5`}
                  />
                </div>
              </button>
              <button
                onClick={handleLogout}
                className="w-full flex items-center space-x-3 px-4 py-2 rounded-lg text-gray-300 hover:bg-gray-700 transition-colors"
              >
                <span>🚪</span>
                <span>Logout</span>
              </button>
            </div>
          )}
        </div>
      </nav>
    </aside>
  )
}
