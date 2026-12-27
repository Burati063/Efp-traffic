'use client';

import { createContext, useContext, useEffect, useState, type ReactNode } from 'react';
import Link from 'next/link';
import { usePathname, useRouter } from 'next/navigation';
import { useTranslations } from 'next-intl';
import {
  FileBarChart2,
  HandCoins,
  LayoutDashboard,
  LibraryBig,
  LogOut,
  Menu,
  MessageSquareText,
  ReceiptText,
  ScrollText,
  ShieldCheck,
  UsersRound,
  Users,
  X,
  type LucideIcon,
} from 'lucide-react';
import { isSmsSimulation, isSupabaseConfigured, supabase } from '@/lib/supabase';
import { useAppLocale } from '@/i18n/LocaleProvider';
import { assetUrl, stripBasePath } from '@/lib/paths';
import type { StaffProfile } from '@/lib/types';
import { roleLabelKey } from '@/lib/utils';
import { Spinner } from '@/components/ui';

interface StaffContextValue {
  profile: StaffProfile | null;
}

const StaffContext = createContext<StaffContextValue>({ profile: null });

export function useStaff(): StaffProfile {
  const { profile } = useContext(StaffContext);
  if (!profile) throw new Error('useStaff must be used inside AppShell after auth');
  return profile;
}

interface NavItem {
  href: string;
  key: string;
  icon: LucideIcon;
  adminOnly?: boolean;
}

const NAV_ITEMS: NavItem[] = [
  { href: '/dashboard/', key: 'dashboard', icon: LayoutDashboard },
  { href: '/penalties/', key: 'penalties', icon: ReceiptText },
  { href: '/reconcile/', key: 'reconcile', icon: HandCoins },
  { href: '/catalogue/', key: 'catalogue', icon: LibraryBig },
  { href: '/drivers/', key: 'drivers', icon: Users },
  { href: '/reports/', key: 'reports', icon: FileBarChart2 },
  { href: '/users/', key: 'users', icon: UsersRound, adminOnly: true },
  { href: '/sms/', key: 'sms', icon: MessageSquareText },
  { href: '/audit/', key: 'audit', icon: ScrollText, adminOnly: true },
];

function Brand({ compact = false }: { compact?: boolean }) {
  const tApp = useTranslations('app');
  return (
    <div className="flex items-center gap-3">
      <div className="flex h-14 w-14 shrink-0 items-center justify-center rounded-2xl bg-white p-1.5 shadow-lg shadow-black/20 ring-1 ring-white/40">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img src={assetUrl('/efp-logo.png')} alt="Ethiopian Federal Police logo" className="h-full w-full object-contain" />
      </div>
      {!compact ? (
        <div className="min-w-0">
          <p className="truncate text-[15px] font-bold leading-tight text-white">{tApp('shortName')}</p>
          <p className="truncate text-[11px] font-medium uppercase tracking-wider text-gold-300">{tApp('tagline')}</p>
        </div>
      ) : null}
    </div>
  );
}

function SidebarContent({ profile, onNavigate }: { profile: StaffProfile; onNavigate?: () => void }) {
  const t = useTranslations('nav');
  const tApp = useTranslations('app');
  const pathname = stripBasePath(usePathname() ?? '/');
  const items = NAV_ITEMS.filter((item) => !item.adminOnly || profile.role === 'admin');

  return (
    <div className="flex h-full flex-col">
      <div className="h-1.5 w-full brand-gradient" />
      <div className="px-5 pb-5 pt-6">
        <Brand />
        <div className="mt-5 rounded-xl border border-white/10 bg-white/5 px-3.5 py-2.5">
          <p className="text-[10px] font-semibold uppercase tracking-[0.18em] text-gold-300/90">{tApp('government')}</p>
          <p className="mt-0.5 text-xs text-navy-100/80">{t('subtitle')}</p>
        </div>
      </div>

      <nav className="flex-1 space-y-1 overflow-y-auto px-3 pb-4">
        {items.map((item) => {
          const active = pathname === item.href || pathname === item.href.replace(/\/$/, '');
          const Icon = item.icon;
          return (
            <Link
              key={item.href}
              href={item.href}
              onClick={onNavigate}
              className={`group relative flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium transition ${
                active
                  ? 'bg-white/10 text-white shadow-sm ring-1 ring-white/10'
                  : 'text-navy-100/75 hover:bg-white/5 hover:text-white'
              }`}
            >
              {active ? <span className="absolute inset-y-2 left-0 w-1 rounded-r-full brand-gradient" /> : null}
              <Icon className={`h-[18px] w-[18px] shrink-0 ${active ? 'text-gold-300' : 'text-navy-200/70 group-hover:text-gold-200'}`} />
              <span className="truncate">{t(item.key)}</span>
            </Link>
          );
        })}
      </nav>

      <div className="px-4 pb-5">
        <div className="glass-card rounded-xl p-3.5">
          <div className="flex items-center gap-2 text-xs font-semibold text-white">
            <ShieldCheck className="h-4 w-4 text-gold-300" />
            {tApp('shortName')}
          </div>
          <p className="mt-1 text-[11px] leading-relaxed text-navy-100/70">{tApp('tagline')}</p>
          <div className="mt-3 h-1 w-full rounded-full brand-gradient opacity-90" />
        </div>
      </div>
    </div>
  );
}

function LanguageSwitcher() {
  const { locale, setLocale } = useAppLocale();
  return (
    <div className="flex items-center rounded-lg border border-slate-200 bg-slate-50 p-0.5 text-xs font-semibold" role="group" aria-label="Language">
      <button
        type="button"
        onClick={() => setLocale('en')}
        className={`rounded-md px-2.5 py-1.5 transition ${locale === 'en' ? 'bg-navy-900 text-white shadow-sm' : 'text-slate-500 hover:text-navy-900'}`}
      >
        EN
      </button>
      <button
        type="button"
        onClick={() => setLocale('am')}
        className={`rounded-md px-2.5 py-1.5 transition ${locale === 'am' ? 'bg-navy-900 text-white shadow-sm' : 'text-slate-500 hover:text-navy-900'}`}
      >
        አማ
      </button>
    </div>
  );
}

export function AppShell({ children }: { children: ReactNode }) {
  const router = useRouter();
  const tCommon = useTranslations('common');
  const tSms = useTranslations('sms');
  const tUsers = useTranslations('users');
  const [profile, setProfile] = useState<StaffProfile | null>(null);
  const [checking, setChecking] = useState(true);
  const [mobileOpen, setMobileOpen] = useState(false);

  useEffect(() => {
    let active = true;
    const check = async () => {
      if (!isSupabaseConfigured) {
        if (active) {
          setChecking(false);
          router.replace('/login/');
        }
        return;
      }
      const { data: sessionData } = await supabase.auth.getSession();
      const session = sessionData.session;
      if (!session) {
        if (active) {
          setChecking(false);
          router.replace('/login/');
        }
        return;
      }
      const { data, error } = await supabase
        .from('profiles')
        .select('*')
        .eq('id', session.user.id)
        .maybeSingle();
      const staff = data as StaffProfile | null;
      if (error || !staff || !staff.is_active || !['admin', 'office_staff'].includes(staff.role)) {
        await supabase.auth.signOut();
        if (active) {
          setChecking(false);
          router.replace('/login/?error=not_staff');
        }
        return;
      }
      if (active) {
        setProfile(staff);
        setChecking(false);
      }
    };
    void check();
    const { data: listener } = supabase.auth.onAuthStateChange((event) => {
      if (event === 'SIGNED_OUT') router.replace('/login/');
    });
    return () => {
      active = false;
      listener.subscription.unsubscribe();
    };
  }, [router]);

  const signOut = async () => {
    await supabase.auth.signOut();
    router.replace('/login/');
  };

  if (checking || !profile) {
    return (
      <div className="flex min-h-screen flex-col items-center justify-center gap-5 navy-gradient text-white">
        <div className="flex h-20 w-20 items-center justify-center rounded-2xl bg-white p-2 shadow-xl">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src={assetUrl('/efp-logo.png')} alt="Ethiopian Federal Police" className="h-full w-full object-contain" />
        </div>
        <Spinner className="h-6 w-6 text-gold-300" />
        <p className="text-sm text-navy-100/80">{tCommon('loading')}</p>
      </div>
    );
  }

  const initials = profile.full_name
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((part) => part[0]?.toUpperCase() ?? '')
    .join('');
  const roleKey = roleLabelKey(profile.role).split('.')[1];

  return (
    <StaffContext.Provider value={{ profile }}>
      <div className="min-h-screen bg-slate-50">
        <aside className="no-print fixed inset-y-0 left-0 z-40 hidden w-72 navy-gradient lg:block">
          <SidebarContent profile={profile} />
        </aside>

        {mobileOpen ? (
          <div className="no-print fixed inset-0 z-50 lg:hidden">
            <div className="absolute inset-0 bg-navy-950/60 backdrop-blur-sm" onClick={() => setMobileOpen(false)} aria-hidden="true" />
            <aside className="absolute inset-y-0 left-0 w-72 max-w-[85vw] navy-gradient shadow-2xl">
              <button
                type="button"
                onClick={() => setMobileOpen(false)}
                className="absolute right-3 top-5 z-10 rounded-lg p-2 text-white/70 hover:bg-white/10 hover:text-white"
                aria-label={tCommon('close')}
              >
                <X className="h-5 w-5" />
              </button>
              <SidebarContent profile={profile} onNavigate={() => setMobileOpen(false)} />
            </aside>
          </div>
        ) : null}

        <div className="lg:pl-72">
          <header className="no-print sticky top-0 z-30 flex h-16 items-center justify-between gap-3 border-b border-slate-200 bg-white/90 px-4 backdrop-blur sm:px-6 lg:px-8">
            <div className="flex min-w-0 items-center gap-3">
              <button
                type="button"
                onClick={() => setMobileOpen(true)}
                className="rounded-lg p-2 text-slate-600 hover:bg-slate-100 lg:hidden"
                aria-label={tCommon('menu')}
              >
                <Menu className="h-5 w-5" />
              </button>
              <div className="flex items-center gap-2 lg:hidden">
                <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-white p-1 ring-1 ring-slate-200">
                  {/* eslint-disable-next-line @next/next/no-img-element */}
                  <img src={assetUrl('/efp-logo.png')} alt="EFP" className="h-full w-full object-contain" />
                </div>
                <span className="truncate text-sm font-bold text-navy-950">EFP Traffic</span>
              </div>
              <div className="hidden min-w-0 items-center gap-2 text-sm text-slate-500 lg:flex">
                <span className="font-medium text-navy-900">EFP Traffic</span>
                <span className="text-slate-300">/</span>
                <span className="truncate">Traffic Penalty Management</span>
              </div>
            </div>

            <div className="flex items-center gap-2 sm:gap-3">
              {isSmsSimulation ? (
                <div className="hidden items-center gap-2 rounded-full border border-amber-200 bg-amber-50 px-3 py-1.5 text-xs font-medium text-amber-800 md:flex">
                  <span className="relative flex h-2 w-2">
                    <span className="absolute inline-flex h-full w-full animate-ping rounded-full bg-amber-500 opacity-60" />
                    <span className="relative inline-flex h-2 w-2 rounded-full bg-amber-500" />
                  </span>
                  {tSms('modeSimulation')}
                </div>
              ) : null}

              <LanguageSwitcher />

              <div className="mx-1 hidden h-8 w-px bg-slate-200 sm:block" />

              <div className="hidden items-center gap-2.5 sm:flex">
                <div className="flex h-9 w-9 items-center justify-center rounded-full bg-navy-900 text-xs font-bold text-white ring-2 ring-gold-300/70">
                  {initials || 'EF'}
                </div>
                <div className="hidden min-w-0 leading-tight xl:block">
                  <p className="max-w-[160px] truncate text-sm font-semibold text-navy-950">{profile.full_name}</p>
                  <p className="text-[11px] font-medium text-slate-500">{tUsers(roleKey)}</p>
                </div>
              </div>

              <button
                type="button"
                onClick={signOut}
                title={tCommon('logout')}
                aria-label={tCommon('logout')}
                className="flex h-9 items-center gap-2 rounded-lg border border-slate-200 px-2.5 text-sm font-medium text-slate-600 transition hover:border-rose-200 hover:bg-rose-50 hover:text-rose-700"
              >
                <LogOut className="h-4 w-4" />
                <span className="hidden xl:inline">{tCommon('logout')}</span>
              </button>
            </div>
          </header>

          <main className="px-4 py-6 sm:px-6 lg:px-8">
            <div className="mx-auto max-w-7xl">{children}</div>
          </main>
        </div>
      </div>
    </StaffContext.Provider>
  );
}
