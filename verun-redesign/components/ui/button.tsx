import Link, { type LinkProps } from 'next/link'
import { forwardRef, type ButtonHTMLAttributes, type ReactNode } from 'react'

import { cn } from '@/lib/utils'

type ButtonVariant = 'primary' | 'secondary' | 'ghost' | 'danger'
type ButtonSize = 'sm' | 'md'

const variants: Record<ButtonVariant, string> = {
  primary: 'border border-white/10 bg-white text-black hover:bg-white/90',
  secondary: 'border border-white/10 bg-white/[0.05] text-white hover:bg-white/[0.08]',
  ghost: 'border border-white/10 bg-transparent text-white/70 hover:bg-white/[0.04] hover:text-white',
  danger: 'border border-danger/20 bg-danger/10 text-danger hover:bg-danger/15'
}

const sizes: Record<ButtonSize, string> = {
  sm: 'h-9 rounded-xl px-3.5 text-sm',
  md: 'h-10 rounded-xl px-4 text-sm'
}

export interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: ButtonVariant
  size?: ButtonSize
  children: ReactNode
}

export const Button = forwardRef<HTMLButtonElement, ButtonProps>(function Button(
  { className, variant = 'primary', size = 'md', type = 'button', children, ...props },
  ref
) {
  return (
    <button
      ref={ref}
      type={type}
      className={cn(
        'inline-flex items-center justify-center gap-2 font-medium transition disabled:cursor-not-allowed disabled:opacity-50',
        variants[variant],
        sizes[size],
        className
      )}
      {...props}
    >
      {children}
    </button>
  )
})

export function ButtonLink({
  href,
  children,
  className,
  variant = 'primary',
  size = 'md',
  ...props
}: LinkProps & {
  children: ReactNode
  className?: string
  variant?: ButtonVariant
  size?: ButtonSize
}) {
  return (
    <Link
      href={href}
      className={cn(
        'inline-flex items-center justify-center gap-2 font-medium transition',
        variants[variant],
        sizes[size],
        className
      )}
      {...props}
    >
      {children}
    </Link>
  )
}
