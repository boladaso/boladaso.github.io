import { defineConfig } from 'astro/config';
import tailwindcss from '@tailwindcss/vite';

// https://astro.build/config
export default defineConfig({
  site: 'https://boladaso.github.io',
  base: '/vinyui-site',
  vite: {
    plugins: [tailwindcss()],
  },
});
