import { defineConfig } from 'astro/config';

const base = process.env.BASE_PATH ?? '/LaVieQuiBouscule2027-28/';
const site = process.env.SITE_URL ?? 'https://lud972vic.github.io';

export default defineConfig({
  site,
  base,
  output: 'static',
  trailingSlash: 'ignore',
});
