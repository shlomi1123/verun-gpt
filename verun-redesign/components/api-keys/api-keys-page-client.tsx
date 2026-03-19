'use client'

import { useMemo, useState } from 'react'
import { useOrganization, useUser } from '@clerk/nextjs'
import {
  CheckCircle2,
  ChevronDown,
  ChevronUp,
  Copy,
  KeyRound,
  Loader2,
  Plus,
  RefreshCcw,
  Shield,
  Terminal,
  Trash2
} from 'lucide-react'

import { Button } from '@/components/ui/button'
import { Card, CardContent, CardHeader } from '@/components/ui/card'
import { useApiKeys } from '@/hooks/use-api-keys'
import { API_BASE_URL } from '@/lib/config'
import { formatDateTime, formatRelative } from '@/lib/utils'

function Metric({
  label,
  value,
  icon: Icon
}: {
  label: string
  value: number
  icon: typeof KeyRound
}) {
  return (
    <Card>
      <CardContent className="p-5">
        <div className="flex items-start justify-between gap-3">
          <div>
            <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">{label}</p>
            <p className="mt-4 text-3xl font-semibold tracking-tight text-white">{value}</p>
          </div>
          <div className="flex h-11 w-11 items-center justify-center rounded-2xl border border-white/10 bg-white/[0.03] text-white/70">
            <Icon className="h-5 w-5" />
          </div>
        </div>
      </CardContent>
    </Card>
  )
}

export function ApiKeysPageClient() {
  const { user } = useUser()
  const { organization } = useOrganization()
  const [name, setName] = useState('')
  const [showQuickstart, setShowQuickstart] = useState(false)

  const {
    keys,
    createdKey,
    loading,
    creating,
    deletingId,
    error,
    refresh,
    createKey,
    revokeKey
  } = useApiKeys({ userId: user?.id, orgId: organization?.id })

  const activeKeys = keys.length
  const recentlyUsed = useMemo(() => keys.filter((key) => Boolean(key.last_used_at)).length, [keys])

  const curlSnippet = useMemo(() => {
    const secret = createdKey?.key || 'vk_your_api_key'
    return `curl -X POST ${API_BASE_URL}/v1/scan \\
  -H "Content-Type: application/json" \\
  -H "X-API-Key: ${secret}" \\
  -d '{
    "name": "Support triage agent",
    "framework": "langchain",
    "model": "gpt-4.1",
    "description": "Summarizes tickets and proposes actions"
  }'`
  }, [createdKey?.key])

  const nodeSnippet = useMemo(() => {
    const secret = createdKey?.key || 'vk_your_api_key'
    return `const response = await fetch('${API_BASE_URL}/v1/scan', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'X-API-Key': '${secret}'
  },
  body: JSON.stringify({
    name: 'Support triage agent',
    framework: 'langchain',
    model: 'gpt-4.1',
    description: 'Summarizes tickets and proposes actions'
  })
})`
  }, [createdKey?.key])

  return (
    <div className="mx-auto max-w-7xl space-y-6 py-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div>
          <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Integration access</p>
          <h1 className="mt-2 text-2xl font-semibold tracking-tight text-white">API keys</h1>
          <p className="mt-2 max-w-2xl text-sm leading-6 text-white/45">
            Create CI/CD credentials, monitor active keys, and keep integration setup lightweight for engineering teams.
          </p>
        </div>
        <Button variant="secondary" onClick={refresh}>
          <RefreshCcw className="h-4 w-4" />
          Refresh
        </Button>
      </div>

      <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
        <Metric label="Active keys" value={activeKeys} icon={KeyRound} />
        <Metric label="Used at least once" value={recentlyUsed} icon={Shield} />
        <Metric label="Workspace" value={organization ? 1 : 0} icon={CheckCircle2} />
      </div>

      <div className="grid gap-6 xl:grid-cols-[1.05fr_minmax(0,1fr)]">
        <Card>
          <CardHeader className="border-b border-white/8">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Issue a new secret</p>
              <h2 className="mt-2 text-lg font-semibold text-white">Create key</h2>
            </div>
          </CardHeader>
          <CardContent className="space-y-4 p-5">
            <div className="space-y-2">
              <label className="text-sm font-medium text-white">Label</label>
              <input
                value={name}
                onChange={(event) => setName(event.target.value)}
                placeholder="GitHub Actions · Production"
                className="h-11 w-full rounded-2xl border border-white/10 bg-panelAlt px-4 text-sm text-white outline-none"
              />
            </div>

            <div className="rounded-2xl border border-white/8 bg-panelAlt/75 px-4 py-4 text-sm text-white/55">
              Keys are scoped to the authenticated user. Create one key per workflow so usage and revocation stay easy to track.
            </div>

            <Button
              onClick={async () => {
                if (!name.trim()) return
                await createKey(name.trim())
                setName('')
              }}
              disabled={!name.trim() || creating}
            >
              {creating ? <Loader2 className="h-4 w-4 animate-spin" /> : <Plus className="h-4 w-4" />}
              Create API key
            </Button>

            {error ? (
              <div className="rounded-2xl border border-danger/20 bg-danger/10 px-4 py-4 text-sm text-danger">{error}</div>
            ) : null}

            {createdKey ? (
              <div className="rounded-2xl border border-success/20 bg-success/10 p-4">
                <div className="flex flex-wrap items-center justify-between gap-3">
                  <div>
                    <p className="text-sm font-medium text-success">New key created</p>
                    <p className="mt-1 text-sm text-white/60">Copy this secret now. The backend only returns the full token at creation time.</p>
                  </div>
                  <Button size="sm" variant="secondary" onClick={() => navigator.clipboard.writeText(createdKey.key)}>
                    <Copy className="h-4 w-4" />
                    Copy secret
                  </Button>
                </div>
                <pre className="mt-4 overflow-auto rounded-2xl border border-success/15 bg-background/80 px-4 py-4 font-mono text-sm text-white/85">
{createdKey.key}
                </pre>
              </div>
            ) : null}
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="border-b border-white/8">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Current inventory</p>
              <h2 className="mt-2 text-lg font-semibold text-white">Active keys</h2>
            </div>
          </CardHeader>
          <CardContent className="p-0">
            {loading ? (
              <div className="flex justify-center py-12">
                <Loader2 className="h-6 w-6 animate-spin text-white/45" />
              </div>
            ) : keys.length === 0 ? (
              <div className="px-6 py-14 text-center">
                <KeyRound className="mx-auto h-10 w-10 text-white/35" />
                <h3 className="mt-4 text-lg font-semibold text-white">No active keys</h3>
                <p className="mt-2 text-sm text-white/45">Create your first key to enable CI/CD scans and external integrations.</p>
              </div>
            ) : (
              <div className="divide-y divide-white/6">
                {keys.map((key) => (
                  <div key={key.id} className="flex flex-col gap-4 px-5 py-4 md:flex-row md:items-center md:justify-between">
                    <div className="min-w-0">
                      <div className="flex flex-wrap items-center gap-2">
                        <p className="text-sm font-medium text-white">{key.name}</p>
                        <span className="rounded-full border border-white/10 bg-white/[0.03] px-2 py-0.5 font-mono text-[11px] text-white/50">
                          {key.key}
                        </span>
                      </div>
                      <div className="mt-2 flex flex-wrap items-center gap-3 text-sm text-white/40">
                        <span>Created {formatDateTime(key.created_at)}</span>
                        <span>·</span>
                        <span>{key.last_used_at ? `Last used ${formatRelative(key.last_used_at)}` : 'Never used'}</span>
                      </div>
                    </div>
                    <Button
                      size="sm"
                      variant="ghost"
                      onClick={() => revokeKey(key.id)}
                      disabled={deletingId === key.id}
                    >
                      {deletingId === key.id ? <Loader2 className="h-4 w-4 animate-spin" /> : <Trash2 className="h-4 w-4" />}
                      Revoke
                    </Button>
                  </div>
                ))}
              </div>
            )}
          </CardContent>
        </Card>
      </div>

      <Card>
        <CardHeader className="border-b border-white/8">
          <button type="button" onClick={() => setShowQuickstart((value) => !value)} className="flex w-full items-center justify-between gap-4 text-left">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Developer quickstart</p>
              <h2 className="mt-2 text-lg font-semibold text-white">Example requests</h2>
            </div>
            <span className="inline-flex h-10 items-center gap-2 rounded-xl border border-white/10 px-4 text-sm text-white/65">
              {showQuickstart ? 'Hide' : 'Show'}
              {showQuickstart ? <ChevronUp className="h-4 w-4" /> : <ChevronDown className="h-4 w-4" />}
            </span>
          </button>
        </CardHeader>
        {showQuickstart ? (
          <CardContent className="grid gap-6 p-5 xl:grid-cols-2">
            <div className="space-y-4">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-2 text-sm text-white/55">
                  <Terminal className="h-4 w-4" />
                  Shell
                </div>
                <Button size="sm" variant="secondary" onClick={() => navigator.clipboard.writeText(curlSnippet)}>
                  <Copy className="h-4 w-4" />
                  Copy
                </Button>
              </div>
              <pre className="overflow-auto rounded-2xl border border-white/8 bg-background/80 px-4 py-4 font-mono text-xs leading-6 text-white/75">{curlSnippet}</pre>
            </div>

            <div className="space-y-4">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-2 text-sm text-white/55">
                  <Terminal className="h-4 w-4" />
                  JavaScript
                </div>
                <Button size="sm" variant="secondary" onClick={() => navigator.clipboard.writeText(nodeSnippet)}>
                  <Copy className="h-4 w-4" />
                  Copy
                </Button>
              </div>
              <pre className="overflow-auto rounded-2xl border border-white/8 bg-background/80 px-4 py-4 font-mono text-xs leading-6 text-white/75">{nodeSnippet}</pre>
            </div>
          </CardContent>
        ) : null}
      </Card>
    </div>
  )
}
