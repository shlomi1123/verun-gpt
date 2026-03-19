# Batch 1 Audit

## What is wrong today

### 1. Structure
- multiple files are clearly misplaced
- root layout logic was previously found inside `middleware.ts`
- dashboard UI existed in a type declaration file
- report UI existed where package metadata should be
- the frontend export was not a trustworthy repo snapshot

### 2. UI consistency
- dark styling direction exists, but pages behave like separate mini-products
- spacing, cards, status treatments, and typography are inconsistent
- some screens rely on inline styles while others use utility classes

### 3. UX
- dashboard was functionally useful, but visually closer to an early admin panel
- information hierarchy was not clean enough for a premium developer tool
- shell, navigation, and page surfaces were not unified

### 4. Maintainability
- shell, fetch logic, row actions, visual presentation, and page state were mixed inside large page files
- shared primitives were limited
- route structure was not set up for growth

### 5. Component reuse
- repeated patterns existed across pages instead of reusable shell and UI primitives
- cards, badges, status logic, and tables were not standardized enough

### 6. State / data flow
- the dashboard carried too much responsibility in a single page component
- org/user scoping logic needed to be centralized in one place

## What Batch 1 solves
- introduces a clean App Router structure
- creates a protected shared app shell
- centralizes dashboard fetching in a hook
- standardizes cards, buttons, status badges, and score display
- creates route scaffolding for the next batches
