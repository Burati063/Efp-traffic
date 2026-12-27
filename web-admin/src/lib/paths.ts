// Optional sub-path hosting support (for example GitHub Pages project sites).
// Set NEXT_PUBLIC_BASE_PATH at build time, e.g. /Efp-traffic, or leave empty
// when the site is served from the domain root (Cloudflare Pages).
export const BASE_PATH = (process.env.NEXT_PUBLIC_BASE_PATH ?? '').replace(/\/$/, '');

export function assetUrl(path: string): string {
  return `${BASE_PATH}${path.startsWith('/') ? path : `/${path}`}`;
}

export function stripBasePath(pathname: string): string {
  if (BASE_PATH && pathname.startsWith(BASE_PATH)) {
    return pathname.slice(BASE_PATH.length) || '/';
  }
  return pathname;
}
