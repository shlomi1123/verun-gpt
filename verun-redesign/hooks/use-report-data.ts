'use client'

import { useCallback, useEffect, useMemo, useState } from 'react'

import { fetchScan, fetchScanApproval } from '@/lib/api'
import type { Approval, ScanDetail } from '@/lib/types'

export function useReportData(scanId: string) {
  const [scan, setScan] = useState<ScanDetail | null>(null)
  const [approval, setApproval] = useState<Approval | null>(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)

  const load = useCallback(async () => {
    setLoading(true)
    setError(null)

    try {
      const [scanData, approvalData] = await Promise.all([
        fetchScan(scanId),
        fetchScanApproval(scanId).catch(() => ({ status: 'none' } as Approval))
      ])

      setScan(scanData)
      setApproval(approvalData)
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to load report')
    } finally {
      setLoading(false)
    }
  }, [scanId])

  useEffect(() => {
    if (!scanId) return
    load()
  }, [scanId, load])

  const summary = useMemo(() => {
    const issues = scan?.issues ?? []
    const critical = issues.filter((issue) => issue.severity === 'critical').length
    const high = issues.filter((issue) => issue.severity === 'high').length
    const medium = issues.filter((issue) => issue.severity === 'medium').length
    const low = issues.filter((issue) => issue.severity === 'low').length

    return {
      issues,
      critical,
      high,
      medium,
      low,
      remediation: scan?.remediation_plan ?? scan?.static_results?.remediation_plan ?? [],
      sandbox: scan?.static_results?.sandbox ?? null
    }
  }, [scan])

  return {
    scan,
    approval,
    setApproval,
    loading,
    error,
    reload: load,
    ...summary
  }
}
