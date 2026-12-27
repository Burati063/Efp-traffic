import type { Metadata, Viewport } from 'next';
import type { ReactNode } from 'react';
import './globals.css';
import { LocaleProvider } from '@/i18n/LocaleProvider';
import { assetUrl } from '@/lib/paths';

export const metadata: Metadata = {
  title: 'EFP Traffic Penalty System',
  description: 'Ethiopian Federal Police — Traffic Penalty Management (bilingual admin)',
  icons: { icon: assetUrl('/efp-logo.png') },
};

export const viewport: Viewport = {
  themeColor: '#12284c',
  width: 'device-width',
  initialScale: 1,
};

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="en" suppressHydrationWarning>
      <head>
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link rel="preconnect" href="https://fonts.gstatic.com" crossOrigin="anonymous" />
        <link
          href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=Noto+Sans+Ethiopic:wght@400;500;600;700&display=swap"
          rel="stylesheet"
        />
      </head>
      <body className="min-h-screen bg-slate-50 text-slate-900 antialiased">
        <LocaleProvider>{children}</LocaleProvider>
      </body>
    </html>
  );
}
