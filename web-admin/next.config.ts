import type { NextConfig } from 'next';

// Static export is used so the admin can be hosted for free on Cloudflare Pages
// or GitHub Pages. All data access goes directly from the browser to Supabase
// (RLS protected) and Edge Functions.
// Set NEXT_PUBLIC_BASE_PATH (e.g. /Efp-traffic) when hosted under a sub-path.
const basePath = process.env.NEXT_PUBLIC_BASE_PATH || undefined;

const nextConfig: NextConfig = {
  output: 'export',
  trailingSlash: true,
  basePath,
  images: { unoptimized: true },
  outputFileTracingRoot: process.cwd(),
};

export default nextConfig;
