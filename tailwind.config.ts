import type { Config } from 'tailwindcss'

const config: Config = {
  content: [
    './pages/**/*.{js,ts,jsx,tsx,mdx}',
    './components/**/*.{js,ts,jsx,tsx,mdx}',
    './app/**/*.{js,ts,jsx,tsx,mdx}',
  ],
  theme: {
    extend: {
      colors: {
        // Original color scheme
        'first': {
          DEFAULT: 'rgb(255, 206, 0)',
          'light': 'rgb(255, 222, 26)',
          'alt': 'rgb(255, 167, 0)',
          'dark': 'rgb(255, 141, 0)',
          'gray': 'hsl(60, 6%, 64%)',
        },
        'title': {
          DEFAULT: 'hsl(180, 4%, 98%)',
          'black': 'hsl(180, 4%, 12%)',
        },
        'text': {
          DEFAULT: 'hsl(180, 4%, 72%)',
          'light': 'hsl(180, 4%, 65%)',
        },
        'body': 'hsl(180, 12%, 8%)',
      },
      fontFamily: {
        'body': ['Red Hat Display', 'sans-serif'],
        'second': ['Kaushan Script', 'cursive'],
      },
      fontSize: {
        'biggest': '2rem',
        'bigger': '1.5rem',
        'big': '1.25rem',
        'h1': '1.5rem',
        'h2': '1.25rem',
        'h3': '1rem',
        'normal': '0.938rem',
        'small': '0.813rem',
        'smaller': '0.75rem',
      },
      spacing: {
        'header-height': '3.5rem',
      },
      zIndex: {
        'tooltip': '10',
        'fixed': '100',
      },
      screens: {
        'xs': '340px',
      },
    },
  },
  plugins: [],
  darkMode: 'class',
}
export default config
