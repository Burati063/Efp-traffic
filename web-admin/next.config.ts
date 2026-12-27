import type { NextConfig } from 'next';

// Static export is used so the admin can be hosted for free on Cloudflare Pages.
// All data access goes directly from the browser to Supabase (RLS protected)
// and Edge Functions.
const nextConfig: NextConfig = {
  output: 'export',
  trailingSlash: true,
  images: { unoptimized: true },
  outputFileTracingRoot: process.cwd(),
};

export default nextConfig;
