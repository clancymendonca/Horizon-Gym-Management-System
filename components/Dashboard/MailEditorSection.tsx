'use client'

import { useState, useRef } from 'react'
import toast from 'react-hot-toast'
import { fetchWithAuth } from '@/lib/utils'

export default function MailEditorSection() {
  const [content, setContent] = useState('')
  const editorRef = useRef<HTMLDivElement>(null)

  const formatText = (command: string, value?: string) => {
    document.execCommand(command, false, value)
    editorRef.current?.focus()
  }

  const handleSend = async () => {
    if (!content.trim()) {
      toast.error('Please enter a message')
      return
    }

    try {
      // In a real implementation, you would send this to an API endpoint
      // that handles email sending (e.g., using Nodemailer, SendGrid, etc.)
      toast.success('Email functionality would be implemented with a backend service')
      // For now, just show success
      setContent('')
    } catch (error) {
      console.error('Error sending email:', error)
      toast.error('Failed to send email')
    }
  }

  return (
    <div className="card">
      <h2 className="text-2xl font-bold dark:text-white mb-6" style={{ color: 'hsl(180, 4%, 98%)' }}>Mail Editor</h2>

      {/* Toolbar */}
      <div className="flex flex-wrap gap-2 p-4 dark:bg-gray-700 rounded-lg mb-4" style={{ backgroundColor: 'hsl(180, 12%, 12%)' }}>
        <button
          onClick={() => formatText('bold')}
          className="btn btn-secondary text-sm"
          title="Bold"
        >
          <strong>B</strong>
        </button>
        <button
          onClick={() => formatText('italic')}
          className="btn btn-secondary text-sm"
          title="Italic"
        >
          <em>I</em>
        </button>
        <button
          onClick={() => formatText('underline')}
          className="btn btn-secondary text-sm"
          title="Underline"
        >
          <u>U</u>
        </button>
        <div className="border-l dark:border-gray-600 mx-2" style={{ borderColor: 'hsl(180, 4%, 20%)' }} />
        <button
          onClick={() => formatText('justifyLeft')}
          className="btn btn-secondary text-sm"
          title="Align Left"
        >
          ⬅
        </button>
        <button
          onClick={() => formatText('justifyCenter')}
          className="btn btn-secondary text-sm"
          title="Align Center"
        >
          ⬌
        </button>
        <button
          onClick={() => formatText('justifyRight')}
          className="btn btn-secondary text-sm"
          title="Align Right"
        >
          ➡
        </button>
        <div className="border-l dark:border-gray-600 mx-2" style={{ borderColor: 'hsl(180, 4%, 20%)' }} />
        <button
          onClick={() => formatText('insertUnorderedList')}
          className="btn btn-secondary text-sm"
          title="Bullet List"
        >
          •
        </button>
        <button
          onClick={() => formatText('insertOrderedList')}
          className="btn btn-secondary text-sm"
          title="Numbered List"
        >
          1.
        </button>
      </div>

      {/* Editor */}
      <div
        ref={editorRef}
        contentEditable
        className="min-h-[300px] p-4 border dark:border-gray-600 rounded-lg dark:bg-gray-800 focus:outline-none focus:ring-2 focus:ring-primary-500"
        style={{ backgroundColor: 'hsl(180, 12%, 8%)', borderColor: 'hsl(180, 4%, 20%)' }}
        onInput={(e) => setContent(e.currentTarget.innerHTML)}
        dangerouslySetInnerHTML={{ __html: content }}
      />

      {/* Send Button */}
      <div className="mt-6 flex justify-end">
        <button onClick={handleSend} className="btn btn-primary">
          <span className="mr-2">✉️</span>
          Send
        </button>
      </div>
    </div>
  )
}
