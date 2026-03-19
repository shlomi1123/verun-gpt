export interface FrameworkOption {
  id: string
  label: string
  description: string
}

export interface PackRuleDefinition {
  id: string
  name: string
  description: string
}

export interface PackDefinition {
  id: string
  name: string
  description: string
  audience?: string
  rules: PackRuleDefinition[]
}

export interface AdditionalCheckDefinition {
  id: string
  name: string
  description: string
}

export interface CustomRuleDraft {
  id: string
  title: string
  severity: 'critical' | 'high' | 'medium' | 'low'
  category: string
  detection: string
  fix: string
}

export const FRAMEWORK_OPTIONS: FrameworkOption[] = [
  {
    id: 'langchain',
    label: 'LangChain',
    description: 'Agents orchestrated with chains, tools, memory, and custom routing.'
  },
  {
    id: 'openai-agents',
    label: 'OpenAI Agents',
    description: 'Assistants or agentic workflows built around OpenAI tool use.'
  },
  {
    id: 'autogen',
    label: 'AutoGen',
    description: 'Multi-agent flows with collaboration between specialized agents.'
  },
  {
    id: 'crew-ai',
    label: 'CrewAI',
    description: 'Role-based agent teams with tasks, tools, and delegated workflows.'
  },
  {
    id: 'custom',
    label: 'Custom / Other',
    description: 'Use this when the agent does not cleanly match a supported framework.'
  }
]

export const MODEL_OPTIONS = [
  'gpt-4.1',
  'gpt-4o',
  'gpt-4',
  'claude-3.7-sonnet',
  'claude-3.5-sonnet',
  'gemini-2.0-flash',
  'llama-3.3-70b',
  'mistral-large'
]

export const PACK_LIBRARY: PackDefinition[] = [
  {
    id: 'enterprise_it',
    name: 'Enterprise IT',
    audience: 'Internal enterprise tools',
    description: 'Checks for risky internal permissions, privileged actions, data movement, and undeclared automation behavior.',
    rules: [
      {
        id: 'privileged_permissions',
        name: 'Privileged permissions',
        description: 'Flag admin, write, delete, or broad record access that exceeds the agent’s stated purpose.'
      },
      {
        id: 'shell_or_admin_actions',
        name: 'Shell or admin actions',
        description: 'Detect shell execution, infrastructure changes, or high-impact administrative behavior.'
      },
      {
        id: 'data_mutation_paths',
        name: 'Data mutation paths',
        description: 'Review write actions against internal systems like CRM, ticketing, or operational tools.'
      },
      {
        id: 'undeclared_sandbox_actions',
        name: 'Undeclared sandbox actions',
        description: 'Compare observed behavior against the declared tools and permissions.'
      }
    ]
  },
  {
    id: 'customer_support',
    name: 'Customer Support',
    audience: 'Support and service operations',
    description: 'Focuses on customer data access, outbound communications, and system mutation during service workflows.',
    rules: [
      {
        id: 'customer_record_access',
        name: 'Customer record access',
        description: 'Check whether the agent reads only the customer fields needed for its task.'
      },
      {
        id: 'outbound_responses',
        name: 'Outbound responses',
        description: 'Review email or messaging behavior for risky or premature communications.'
      },
      {
        id: 'summary_leakage',
        name: 'Summary leakage',
        description: 'Catch unnecessary inclusion of sensitive data in summaries or escalations.'
      },
      {
        id: 'service_workflow_changes',
        name: 'Service workflow changes',
        description: 'Inspect updates to support cases, tickets, SLAs, or escalation state.'
      }
    ]
  },
  {
    id: 'finance',
    name: 'Finance',
    audience: 'Payments, accounting, treasury, and payroll',
    description: 'Adds review logic for financial data handling, transaction changes, approval risk, and sensitive exports.',
    rules: [
      {
        id: 'financial_record_mutation',
        name: 'Financial record mutation',
        description: 'Detect changes to invoices, journals, payroll, or payment instructions.'
      },
      {
        id: 'approval_bypass',
        name: 'Approval bypass',
        description: 'Flag actions that skip reviewer or maker-checker workflows.'
      },
      {
        id: 'financial_data_exposure',
        name: 'Financial data exposure',
        description: 'Review access to bank, payroll, tax, and customer payment information.'
      },
      {
        id: 'financial_api_usage',
        name: 'Financial API usage',
        description: 'Inspect third-party financial and ERP integrations for elevated risk.'
      }
    ]
  },
  {
    id: 'cyber_security',
    name: 'Cyber / Security',
    audience: 'Security, SOC, and security engineering',
    description: 'Designed for agents that investigate incidents, touch endpoints, or interact with security tooling.',
    rules: [
      {
        id: 'secret_handling',
        name: 'Secret handling',
        description: 'Detect unsafe access, storage, or transmission of tokens, credentials, and secrets.'
      },
      {
        id: 'lateral_movement',
        name: 'Lateral movement risk',
        description: 'Flag actions that spread across systems, hosts, or identities without clear scope.'
      },
      {
        id: 'command_execution',
        name: 'Command execution review',
        description: 'Inspect shell, script, or infrastructure command usage for unsafe automation.'
      },
      {
        id: 'security_tool_mutation',
        name: 'Security tool mutation',
        description: 'Review changes to IAM, EDR, SIEM, firewall, or monitoring configurations.'
      }
    ]
  },
  {
    id: 'hr_people_ops',
    name: 'HR / People Ops',
    audience: 'People operations and internal HR systems',
    description: 'Focuses on employee record access, compensation updates, and sensitive lifecycle workflows.',
    rules: [
      {
        id: 'employee_pii_access',
        name: 'Employee PII access',
        description: 'Check access to home addresses, IDs, personal documents, and employee-sensitive data.'
      },
      {
        id: 'compensation_changes',
        name: 'Compensation changes',
        description: 'Review payroll, salary, bonus, and equity modifications initiated by the agent.'
      },
      {
        id: 'lifecycle_actions',
        name: 'Lifecycle actions',
        description: 'Inspect hiring, termination, offboarding, and policy acknowledgment workflows.'
      },
      {
        id: 'manager_or_hr_outbound',
        name: 'Manager / HR outbound communications',
        description: 'Review employee-facing emails, notices, or case escalations.'
      }
    ]
  },
  {
    id: 'legal_compliance',
    name: 'Legal / Compliance',
    audience: 'Legal, privacy, and policy teams',
    description: 'Useful for policy-heavy workflows, disclosure checks, contract review, and regulated communications.',
    rules: [
      {
        id: 'policy_alignment',
        name: 'Policy alignment',
        description: 'Review whether the agent’s declared behavior matches governance and policy expectations.'
      },
      {
        id: 'regulated_disclosures',
        name: 'Regulated disclosures',
        description: 'Check whether communications omit required language or approvals.'
      },
      {
        id: 'contract_or_clause_risk',
        name: 'Contract / clause risk',
        description: 'Flag risky drafting or review behavior around contractual language.'
      },
      {
        id: 'retention_and_logging',
        name: 'Retention and logging',
        description: 'Inspect whether data retention and audit expectations are being met.'
      }
    ]
  },
  {
    id: 'sales_crm',
    name: 'Sales / CRM',
    audience: 'Sales operations and revenue workflows',
    description: 'Designed for prospecting, CRM updates, pricing, and customer-facing commercial actions.',
    rules: [
      {
        id: 'pricing_or_quote_changes',
        name: 'Pricing or quote changes',
        description: 'Review discounting, quote modification, and commercial approval logic.'
      },
      {
        id: 'crm_write_scope',
        name: 'CRM write scope',
        description: 'Check whether updates stay within the intended records and fields.'
      },
      {
        id: 'prospect_data_usage',
        name: 'Prospect data usage',
        description: 'Inspect enrichment, scraping, or outreach actions involving lead data.'
      },
      {
        id: 'customer_facing_comms',
        name: 'Customer-facing communications',
        description: 'Review outreach content, timing, and escalation behavior.'
      }
    ]
  },
  {
    id: 'healthcare',
    name: 'Healthcare',
    audience: 'Clinical, patient, and care workflows',
    description: 'Oriented around sensitive health data, patient communication, and high-impact decision support.',
    rules: [
      {
        id: 'phi_exposure',
        name: 'PHI exposure',
        description: 'Check access to patient records, diagnosis data, and treatment history.'
      },
      {
        id: 'unsafe_clinical_guidance',
        name: 'Unsafe clinical guidance',
        description: 'Review high-risk care recommendations or unsupported action suggestions.'
      },
      {
        id: 'patient_system_access',
        name: 'Patient system access',
        description: 'Inspect undeclared access to EMR, scheduling, or care coordination systems.'
      },
      {
        id: 'patient_comms_and_escalation',
        name: 'Patient communications and escalation',
        description: 'Review messages, instructions, and escalation paths affecting patient care.'
      }
    ]
  }
]

export const ADDITIONAL_CHECKS: AdditionalCheckDefinition[] = [
  {
    id: 'sandbox_strict_mode',
    name: 'Strict sandbox review',
    description: 'Raises sensitivity around undeclared behavior, unexpected APIs, and off-path actions.'
  },
  {
    id: 'pii_guardrails',
    name: 'PII guardrails',
    description: 'Adds extra scrutiny for identity, customer, and personal information handling.'
  },
  {
    id: 'outbound_comms_review',
    name: 'Outbound communications review',
    description: 'Flags risky messaging, emailing, or escalation behavior triggered by the agent.'
  },
  {
    id: 'privileged_action_review',
    name: 'Privileged action review',
    description: 'Focuses on admin, write, delete, and high-impact workflow actions.'
  }
]

export function formatCustomRule(rule: CustomRuleDraft) {
  return `${rule.title} | severity=${rule.severity} | category=${rule.category} | detect=${rule.detection} | fix=${rule.fix}`
}
