import { defineConfig } from 'astro/config';

// https://astro.build/config
export default defineConfig({
  site: 'https://boladaso.github.io',
  base: '/vinyuimusic',
  build: {
    assets: 'assets',
  },
});
