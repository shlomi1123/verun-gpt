export interface ScanSummary {
  id: string
  agent_name: string
  status: string
  risk_score: number
  risk_level: string
  recommendations: string
  created_at: string
  completed_at?: string | null
}

export interface DashboardStats {
  total_scans: number
  completed_scans: number
  avg_risk_score: number
  risk_breakdown: {
    critical: number
    high: number
    medium: number
    low: number
  }
}

export interface DataAccess {
  read: boolean
  write: boolean
  write_reason: string
}

export interface ScanCreatePayload {
  name: string
  version: string
  description: string
  author: string
  contact: string
  framework: string
  model: string
  models: string[]
  tools: string[]
  permissions: string[]
  external_apis: string[]
  data_access: DataAccess
  selected_packs: string[]
  selected_extra_rules: string[]
  custom_rules: string[]
}

export interface ScanCreateResponse {
  scan_id: string
  status?: string
  message?: string
}

export interface Issue {
  severity: string
  category: string
  message: string
  fix: string
  pack?: string
}

export interface RemediationItem {
  priority: number
  severity: string
  title: string
  what: string
  how: string
  effort: string
  score_impact: number
}

export interface SandboxAction {
  type?: string
  name?: string
  declared?: boolean
}

export interface SandboxSimulationResult {
  task?: string
  data_sensitivity?: string
  actions?: SandboxAction[]
}

export interface SandboxUndeclaredAction {
  action?: string
  task?: string
  description?: string
}

export interface SandboxResults {
  issues?: Array<Record<string, unknown>>
  sandbox_score_deduction?: number
  tasks_run?: number
  declared_action_rate?: number
  category_tested?: string
  undeclared_actions?: SandboxUndeclaredAction[]
  simulation_results?: SandboxSimulationResult[]
  summary?: {
    undeclared_count?: number
    unexpected_api_count?: number
  }
}

export interface Approval {
  id?: string
  scan_id?: string
  agent_name?: string
  status: 'none' | 'pending' | 'approved' | 'rejected' | string
  reason?: string
  requested_by?: string
  requested_by_email?: string
  reviewed_by?: string
  reviewed_by_email?: string
  reviewer_note?: string
  org_id?: string
  created_at?: string | null
  reviewed_at?: string | null
}

export interface APIKeyRecord {
  id: string
  name: string
  key: string
  created_at: string
  last_used_at?: string | null
}

export interface CodeFixDiffLine {
  type: 'added' | 'removed' | 'unchanged'
  line: number
  content: string
}

export interface FixResponse {
  original_code?: string
  fixed_code?: string | null
  fixable?: boolean
  change_summary?: string
  lines_changed?: number[]
  manifest_fix?: string
  diff?: CodeFixDiffLine[]
  issue_fixed?: Issue
  fixes_applied?: string[]
  issues_not_fixable?: string[]
  message?: string
}

export interface ScanDetail extends ScanSummary {
  issues?: Issue[]
  ai_summary?: string
  remediation_plan?: RemediationItem[]
  manifest?: Record<string, unknown>
  static_results?: {
    sandbox?: SandboxResults
    packs_applied?: string[]
    extra_rules_applied?: string[]
    custom_rules_applied?: number
    remediation_plan?: RemediationItem[]
    [key: string]: unknown
  }
  packs_applied?: string[]
  extra_rules_applied?: string[]
  custom_rules_applied?: number
}
