import { clsx, type ClassValue } from 'clsx'
import { twMerge } from 'tailwind-merge'

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs))
}

export function formatDate(dateString?: string | null) {
  if (!dateString) return '—'
  const normalized = dateString.endsWith('Z') ? dateString : `${dateString}Z`
  const date = new Date(normalized)

  if (Number.isNaN(date.getTime())) return '—'

  return new Intl.DateTimeFormat('en-GB', {
    day: '2-digit',
    month: 'short',
    year: 'numeric'
  }).format(date)
}

export function formatDateTime(dateString?: string | null) {
  if (!dateString) return '—'
  const normalized = dateString.endsWith('Z') ? dateString : `${dateString}Z`
  const date = new Date(normalized)

  if (Number.isNaN(date.getTime())) return '—'

  return new Intl.DateTimeFormat('en-GB', {
    day: '2-digit',
    month: 'short',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  }).format(date)
}

export function formatRelative(dateString?: string | null) {
  if (!dateString) return 'Unknown'
  const date = new Date(dateString.endsWith('Z') ? dateString : `${dateString}Z`)
  if (Number.isNaN(date.getTime())) return 'Unknown'

  const diff = Date.now() - date.getTime()
  const minutes = Math.floor(diff / 60000)
  const hours = Math.floor(minutes / 60)
  const days = Math.floor(hours / 24)

  if (minutes < 1) return 'Just now'
  if (minutes < 60) return `${minutes}m ago`
  if (hours < 24) return `${hours}h ago`
  if (days < 7) return `${days}d ago`
  return formatDate(dateString)
}

export function getRiskTone(score: number, level?: string | null) {
  if (level === 'critical' || score < 50) {
    return {
      label: 'Blocked',
      dot: 'bg-danger/90',
      badge: 'border-danger/25 bg-danger/10 text-danger',
      ring: 'stroke-danger'
    }
  }

  if (level === 'high' || score < 80) {
    return {
      label: 'Conditional',
      dot: 'bg-warning/90',
      badge: 'border-warning/25 bg-warning/10 text-warning',
      ring: 'stroke-warning'
    }
  }

  return {
    label: 'Approved',
    dot: 'bg-success/90',
    badge: 'border-success/25 bg-success/10 text-success',
    ring: 'stroke-success'
  }
}

export function titleCase(input?: string | null) {
  if (!input) return '—'
  return input
    .replace(/[_-]/g, ' ')
    .split(' ')
    .filter(Boolean)
    .map((word) => word.charAt(0).toUpperCase() + word.slice(1))
    .join(' ')
}

export function clampScore(score?: number | null) {
  return Math.max(0, Math.min(100, Number(score ?? 0)))
}

export function isBlocked(score?: number | null, level?: string | null, criticalIssues = 0) {
  return clampScore(score) < 50 || level === 'critical' || criticalIssues > 0
}

export function getEffortLabel(effort?: string | null) {
  const normalized = (effort || '').toLowerCase()
  if (normalized === 'quick') return '< 1 hour'
  if (normalized === 'moderate') return 'Few hours'
  if (normalized === 'significant') return 'Days of work'
  return effort || 'Moderate'
}

export function safeJson(value: unknown) {
  try {
    return JSON.stringify(value, null, 2)
  } catch {
    return '{\n  "error": "Unable to render JSON"\n}'
  }
}
