import type { Config } from 'tailwindcss'

export default {
  content: [
    './app/**/*.{js,ts,jsx,tsx,mdx}',
    './components/**/*.{js,ts,jsx,tsx,mdx}',
    './hooks/**/*.{js,ts,jsx,tsx,mdx}',
    './lib/**/*.{js,ts,jsx,tsx,mdx}'
  ],
  theme: {
    extend: {
      colors: {
        background: '#07090d',
        panel: 'rgba(13, 17, 24, 0.88)',
        panelAlt: '#111723',
        success: '#44d19e',
        warning: '#f5a524',
        danger: '#ff6b81',
        info: '#6ea8ff'
      },
      fontFamily: {
        sans: ['var(--font-sans)'],
        mono: ['var(--font-mono)']
      },
      boxShadow: {
        panel: '0 20px 70px rgba(0, 0, 0, 0.35)',
        'panel-sm': '0 12px 32px rgba(0, 0, 0, 0.28)'
      },
      backdropBlur: {
        xs: '2px'
      }
    }
  },
  plugins: []
} satisfies Config
