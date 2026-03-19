'use client'

import { useCallback, useEffect, useState } from 'react'

import { deleteScan, fetchDashboardData } from '@/lib/api'
import type { DashboardStats, ScanSummary } from '@/lib/types'

export function useDashboardData({ userId, orgId }: { userId?: string; orgId?: string }) {
  const [scans, setScans] = useState<ScanSummary[]>([])
  const [stats, setStats] = useState<DashboardStats | null>(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [deletingId, setDeletingId] = useState<string | null>(null)

  const load = useCallback(async () => {
    if (!userId && !orgId) return

    setLoading(true)
    setError(null)

    try {
      const data = await fetchDashboardData({ userId, orgId })
      setScans(data.scans)
      setStats(data.stats)
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to load dashboard')
    } finally {
      setLoading(false)
    }
  }, [userId, orgId])

  useEffect(() => {
    load()
  }, [load])

  async function handleDelete(id: string) {
    setDeletingId(id)

    try {
      await deleteScan(id)
      setScans((current) => current.filter((scan) => scan.id !== id))
      setStats((current) => {
        if (!current) return current

        return {
          ...current,
          total_scans: Math.max(0, current.total_scans - 1),
          completed_scans: Math.max(0, current.completed_scans - 1)
        }
      })
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to delete scan')
    } finally {
      setDeletingId(null)
    }
  }

  return {
    scans,
    stats,
    loading,
    error,
    refresh: load,
    deletingId,
    handleDelete
  }
}
