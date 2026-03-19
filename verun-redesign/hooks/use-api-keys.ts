'use client'

import { useCallback, useEffect, useState } from 'react'

import { createApiKey, fetchApiKeys, revokeApiKey } from '@/lib/api'
import type { APIKeyRecord } from '@/lib/types'

export function useApiKeys({ userId, orgId }: { userId?: string; orgId?: string }) {
  const [keys, setKeys] = useState<APIKeyRecord[]>([])
  const [createdKey, setCreatedKey] = useState<APIKeyRecord | null>(null)
  const [loading, setLoading] = useState(true)
  const [creating, setCreating] = useState(false)
  const [deletingId, setDeletingId] = useState<string | null>(null)
  const [error, setError] = useState<string | null>(null)

  const load = useCallback(async () => {
    if (!userId) return

    setLoading(true)
    setError(null)

    try {
      const data = await fetchApiKeys({ userId })
      setKeys(data)
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to load API keys')
    } finally {
      setLoading(false)
    }
  }, [userId])

  useEffect(() => {
    load()
  }, [load])

  async function handleCreate(name: string) {
    if (!userId) return

    setCreating(true)
    setError(null)

    try {
      const created = await createApiKey({ name, userId, orgId })
      setCreatedKey(created)
      await load()
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to create API key')
    } finally {
      setCreating(false)
    }
  }

  async function handleRevoke(keyId: string) {
    setDeletingId(keyId)
    setError(null)

    try {
      await revokeApiKey(keyId)
      setKeys((current) => current.filter((item) => item.id !== keyId))
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to revoke API key')
    } finally {
      setDeletingId(null)
    }
  }

  return {
    keys,
    createdKey,
    loading,
    creating,
    deletingId,
    error,
    refresh: load,
    createKey: handleCreate,
    revokeKey: handleRevoke
  }
}
