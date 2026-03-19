'use client'

import { useState } from 'react'
import { X } from 'lucide-react'

interface ChipInputProps {
  label: string
  placeholder: string
  value: string[]
  onChange: (value: string[]) => void
  hint?: string
}

export function ChipInput({ label, placeholder, value, onChange, hint }: ChipInputProps) {
  const [draft, setDraft] = useState('')

  function addChip(raw: string) {
    const item = raw.trim()
    if (!item) return
    if (value.includes(item)) return
    onChange([...value, item])
    setDraft('')
  }

  function removeChip(item: string) {
    onChange(value.filter((entry) => entry !== item))
  }

  return (
    <div className="space-y-2">
      <label className="text-sm font-medium text-white">{label}</label>
      <div className="rounded-2xl border border-white/10 bg-panelAlt px-3 py-3">
        <div className="flex flex-wrap gap-2">
          {value.map((item) => (
            <span key={item} className="inline-flex items-center gap-2 rounded-full border border-white/10 bg-white/[0.04] px-3 py-1 text-xs text-white/70">
              {item}
              <button type="button" onClick={() => removeChip(item)} className="text-white/40 transition hover:text-white">
                <X className="h-3.5 w-3.5" />
              </button>
            </span>
          ))}
          <input
            value={draft}
            onChange={(event) => setDraft(event.target.value)}
            onKeyDown={(event) => {
              if (event.key === 'Enter' || event.key === ',') {
                event.preventDefault()
                addChip(draft)
              }
              if (event.key === 'Backspace' && !draft && value.length) {
                removeChip(value[value.length - 1])
              }
            }}
            onBlur={() => addChip(draft)}
            placeholder={placeholder}
            className="min-w-[200px] flex-1 bg-transparent py-1 text-sm text-white outline-none placeholder:text-white/25"
          />
        </div>
      </div>
      {hint ? <p className="text-xs text-white/35">{hint}</p> : null}
    </div>
  )
}
