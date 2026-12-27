import type { Config } from 'tailwindcss';

const config: Config = {
  content: ['./src/**/*.{ts,tsx}'],
  theme: {
    extend: {
      colors: {
        navy: {
          50: '#eef4fb',
          100: '#d9e6f6',
          200: '#b9d0ee',
          300: '#8bb0e2',
          400: '#5589d2',
          500: '#3369bb',
          600: '#25529d',
          700: '#1f427f',
          800: '#1b3869',
          900: '#12284c',
          950: '#0b1a33',
        },
        gold: {
          50: '#fffbeb',
          100: '#fef3c7',
          200: '#fde68a',
          300: '#fcd34d',
          400: '#fbbf24',
          500: '#f59e0b',
          600: '#d97706',
          700: '#b45309',
        },
      },
      boxShadow: {
        card: '0 1px 2px rgba(15, 23, 42, 0.06), 0 8px 24px -12px rgba(15, 23, 42, 0.12)',
      },
      fontFamily: {
        sans: [
          'Inter',
          'Noto Sans Ethiopic',
          'Nyala',
          'Segoe UI',
          'system-ui',
          'sans-serif',
        ],
      },
    },
  },
  plugins: [],
};

export default config;
