'use client';

import { createContext, useCallback, useContext, useEffect, useMemo, useState, type ReactNode } from 'react';
import { NextIntlClientProvider } from 'next-intl';
import en from '../../messages/en.json';
import am from '../../messages/am.json';

export type AppLocale = 'en' | 'am';

interface LocaleContextValue {
  locale: AppLocale;
  setLocale: (locale: AppLocale) => void;
}

const LocaleContext = createContext<LocaleContextValue>({ locale: 'en', setLocale: () => undefined });

export function useAppLocale(): LocaleContextValue {
  return useContext(LocaleContext);
}

const MESSAGES = { en, am } as const;
const COOKIE_NAME = 'efp_locale';

export function LocaleProvider({ children }: { children: ReactNode }) {
  // Always start with English so server prerender and first client render match.
  const [locale, setLocaleState] = useState<AppLocale>('en');

  useEffect(() => {
    const match = document.cookie.match(new RegExp(`(?:^|; )${COOKIE_NAME}=([^;]+)`));
    const saved = match?.[1];
    if (saved === 'am' || saved === 'en') {
      setLocaleState(saved);
      document.documentElement.lang = saved;
    }
  }, []);

  const setLocale = useCallback((next: AppLocale) => {
    setLocaleState(next);
    document.cookie = `${COOKIE_NAME}=${next}; path=/; max-age=31536000; samesite=lax`;
    document.documentElement.lang = next;
  }, []);

  const value = useMemo(() => ({ locale, setLocale }), [locale, setLocale]);

  return (
    <LocaleContext.Provider value={value}>
      <NextIntlClientProvider locale={locale} messages={MESSAGES[locale]} timeZone="Africa/Addis_Ababa">
        {children}
      </NextIntlClientProvider>
    </LocaleContext.Provider>
  );
}
