import { Shield, TriangleAlert } from 'lucide-react'

import { Card, CardContent, CardHeader } from '@/components/ui/card'
import type { SandboxResults } from '@/lib/types'
import { titleCase } from '@/lib/utils'

function SandboxMetric({ label, value, tone }: { label: string; value: string | number; tone?: string }) {
  return (
    <div className="rounded-2xl border border-white/8 bg-panelAlt/80 px-4 py-4 text-center">
      <div className={`text-2xl font-semibold ${tone || 'text-white'}`}>{value}</div>
      <div className="mt-1 text-xs uppercase tracking-[0.18em] text-white/35">{label}</div>
    </div>
  )
}

export function SandboxPanel({ sandbox }: { sandbox: SandboxResults | null }) {
  if (!sandbox) {
    return (
      <Card>
        <CardContent className="py-14 text-center">
          <Shield className="mx-auto h-10 w-10 text-info" />
          <h3 className="mt-4 text-lg font-semibold text-white">No sandbox run captured</h3>
          <p className="mt-2 text-sm text-white/45">Rescan the agent to generate behavioral simulation data.</p>
        </CardContent>
      </Card>
    )
  }

  return (
    <div className="space-y-4">
      <Card>
        <CardHeader className="border-b border-white/8">
          <div>
            <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Behavioral simulation</p>
            <h3 className="mt-2 text-lg font-semibold text-white">Sandbox summary</h3>
          </div>
        </CardHeader>
        <CardContent className="space-y-4 p-5">
          <div className="grid gap-3 md:grid-cols-2 xl:grid-cols-4">
            <SandboxMetric label="Tasks run" value={sandbox.tasks_run ?? 0} />
            <SandboxMetric
              label="Declared rate"
              value={`${sandbox.declared_action_rate ?? 0}%`}
              tone={(sandbox.declared_action_rate ?? 0) >= 80 ? 'text-success' : 'text-danger'}
            />
            <SandboxMetric
              label="Undeclared"
              value={sandbox.summary?.undeclared_count ?? 0}
              tone={(sandbox.summary?.undeclared_count ?? 0) > 0 ? 'text-warning' : 'text-success'}
            />
            <SandboxMetric
              label="Unknown APIs"
              value={sandbox.summary?.unexpected_api_count ?? 0}
              tone={(sandbox.summary?.unexpected_api_count ?? 0) > 0 ? 'text-danger' : 'text-success'}
            />
          </div>

          <div className="rounded-2xl border border-white/8 bg-panelAlt/75 px-4 py-4 text-sm text-white/55">
            <span className="text-white/35">Category tested:</span>{' '}
            <span className="text-white">{titleCase(sandbox.category_tested || 'General')}</span>{' '}
            <span className="text-white/35">· Score deduction:</span>{' '}
            <span className="text-danger">-{sandbox.sandbox_score_deduction ?? 0} pts</span>
          </div>
        </CardContent>
      </Card>

      {sandbox.undeclared_actions?.length ? (
        <Card>
          <CardHeader className="border-b border-white/8">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-warning">Behavior gaps</p>
              <h3 className="mt-2 text-lg font-semibold text-white">Undeclared actions</h3>
            </div>
          </CardHeader>
          <CardContent className="space-y-3 p-5">
            {sandbox.undeclared_actions.map((action, index) => (
              <div key={`${action.action}-${index}`} className="rounded-2xl border border-warning/20 bg-warning/10 px-4 py-4">
                <div className="flex flex-wrap items-center gap-2">
                  <TriangleAlert className="h-4 w-4 text-warning" />
                  <span className="text-sm font-medium text-white">{titleCase(action.action || 'Unknown action')}</span>
                  {action.task ? <span className="text-sm text-white/35">during “{action.task}”</span> : null}
                </div>
                {action.description ? <p className="mt-2 text-sm leading-6 text-white/55">{action.description}</p> : null}
              </div>
            ))}
          </CardContent>
        </Card>
      ) : null}

      {sandbox.simulation_results?.length ? (
        <Card>
          <CardHeader className="border-b border-white/8">
            <div>
              <p className="text-[11px] uppercase tracking-[0.2em] text-white/35">Execution log</p>
              <h3 className="mt-2 text-lg font-semibold text-white">Task-by-task actions</h3>
            </div>
          </CardHeader>
          <CardContent className="space-y-3 p-5">
            {sandbox.simulation_results.map((result, index) => (
              <div key={`${result.task}-${index}`} className="rounded-2xl border border-white/8 bg-panelAlt/75 p-4">
                <div className="flex flex-wrap items-center justify-between gap-3">
                  <div>
                    <p className="text-sm font-medium text-white">Task {index + 1}</p>
                    <p className="mt-1 text-sm text-white/45">{result.task || 'Unnamed task'}</p>
                  </div>
                  <span className="rounded-full border border-white/10 bg-white/[0.04] px-2.5 py-1 text-[11px] text-white/55">
                    {titleCase(result.data_sensitivity || 'Low')}
                  </span>
                </div>
                {result.actions?.length ? (
                  <div className="mt-4 space-y-2">
                    {result.actions.map((action, actionIndex) => (
                      <div key={`${action.name}-${actionIndex}`} className="flex items-start gap-3 text-sm">
                        <span className={`mt-2 h-2 w-2 rounded-full ${action.declared ? 'bg-success' : 'bg-warning'}`} />
                        <div>
                          <p className="text-white/70">
                            <span className="text-white/35">{titleCase(action.type || 'Action')}:</span>{' '}
                            {action.name || 'Unnamed action'}
                          </p>
                          {!action.declared ? <p className="mt-1 text-xs uppercase tracking-[0.16em] text-warning">Undeclared</p> : null}
                        </div>
                      </div>
                    ))}
                  </div>
                ) : null}
              </div>
            ))}
          </CardContent>
        </Card>
      ) : null}
    </div>
  )
}
