import { defineConfig, passthroughImageService } from 'astro/config';

const rawBase = process.env.ASTRO_BASE || '/';

export default defineConfig({
  site: process.env.ASTRO_SITE || undefined,
  base: rawBase,
  output: 'static',
  image: {
    service: passthroughImageService(),
  },
  build: {
    assets: '_astro',
  },
  vite: {
    server: {
      fs: {
        allow: ['..'],
      },
    },
  },
});
