'use client';

import { useEffect, useState, type FormEvent } from 'react';
import { useRouter } from 'next/navigation';
import { useTranslations } from 'next-intl';
import { Eye, EyeOff, Lock, Mail, ShieldCheck } from 'lucide-react';
import { isSupabaseConfigured, supabase } from '@/lib/supabase';
import { Alert, Button, Field, Input } from '@/components/ui';
import { assetUrl } from '@/lib/paths';
import type { StaffProfile } from '@/lib/types';

export default function LoginPage() {
  const router = useRouter();
  const t = useTranslations('login');
  const tApp = useTranslations('app');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  useEffect(() => {
    const params = new URLSearchParams(window.location.search);
    if (params.get('error') === 'not_staff') setError(t('notStaff'));
  }, [t]);

  const onSubmit = async (event: FormEvent) => {
    event.preventDefault();
    setError('');
    if (!isSupabaseConfigured) {
      setError(t('missingConfig'));
      return;
    }
    setLoading(true);
    try {
      const { data, error: authError } = await supabase.auth.signInWithPassword({
        email: email.trim().toLowerCase(),
        password,
      });
      if (authError || !data.user) {
        setError(t('invalid'));
        return;
      }
      const { data: profileData, error: profileError } = await supabase
        .from('profiles')
        .select('*')
        .eq('id', data.user.id)
        .maybeSingle();
      const profile = profileData as StaffProfile | null;
      if (profileError || !profile || !profile.is_active || !['admin', 'office_staff'].includes(profile.role)) {
        await supabase.auth.signOut();
        setError(t('notStaff'));
        return;
      }
      router.replace('/dashboard/');
    } catch {
      setError(t('genericError'));
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="grid min-h-screen bg-white lg:grid-cols-[1.05fr_1fr]">
      {/* Brand panel */}
      <section className="relative hidden overflow-hidden navy-gradient px-10 py-10 text-white lg:flex lg:flex-col lg:justify-between xl:px-16">
        <div className="pointer-events-none absolute -right-32 -top-28 h-96 w-96 rounded-full bg-gold-400/15 blur-3xl" />
        <div className="pointer-events-none absolute -bottom-28 -left-24 h-96 w-96 rounded-full bg-emerald-500/15 blur-3xl" />
        <div className="pointer-events-none absolute right-10 top-1/2 h-64 w-64 rounded-full bg-red-600/10 blur-3xl" />
        <div className="absolute inset-y-0 right-0 w-1.5 brand-gradient" />

        <div className="relative">
          <div className="flex items-center gap-4">
            <div className="flex h-24 w-24 items-center justify-center rounded-3xl bg-white p-2.5 shadow-2xl shadow-black/30 ring-1 ring-white/50">
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img src={assetUrl('/efp-logo.png')} alt="Ethiopian Federal Police logo" className="h-full w-full object-contain" />
            </div>
            <div>
              <p className="text-xs font-semibold uppercase tracking-[0.22em] text-gold-300">{t('brandTag')}</p>
              <p className="mt-1 text-xl font-bold">{tApp('government')}</p>
              <div className="mt-2 h-1 w-24 rounded-full brand-gradient" />
            </div>
          </div>

          <div className="mt-16 max-w-xl">
            <h1 className="text-4xl font-extrabold leading-tight tracking-tight xl:text-5xl">
              {t('heroTitle')}
            </h1>
            <p className="mt-4 max-w-lg text-base leading-relaxed text-navy-100/85">{t('heroText')}</p>

            <ul className="mt-10 space-y-4">
              {[t('feature1'), t('feature2'), t('feature3')].map((feature) => (
                <li key={feature} className="flex items-center gap-3 text-sm font-medium text-navy-50">
                  <span className="flex h-7 w-7 items-center justify-center rounded-full bg-white/10 ring-1 ring-white/15">
                    <ShieldCheck className="h-4 w-4 text-gold-300" />
                  </span>
                  {feature}
                </li>
              ))}
            </ul>
          </div>
        </div>

        <div className="relative flex items-center justify-between gap-4 border-t border-white/10 pt-6 text-xs text-navy-100/65">
          <span>{t('footer')}</span>
          <span className="inline-flex items-center gap-2 font-medium text-gold-200/90">
            <span className="h-2 w-2 rounded-full bg-emerald-400" />
            <span className="h-2 w-2 rounded-full bg-gold-300" />
            <span className="h-2 w-2 rounded-full bg-red-500" />
            EFP
          </span>
        </div>
      </section>

      {/* Form panel */}
      <section className="flex flex-col justify-center px-5 py-10 sm:px-10 lg:px-12 xl:px-20">
        <div className="mx-auto w-full max-w-md">
          <div className="mb-8 flex items-center gap-3 lg:hidden">
            <div className="flex h-14 w-14 items-center justify-center rounded-2xl bg-white p-1.5 shadow-md ring-1 ring-slate-200">
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img src={assetUrl('/efp-logo.png')} alt="Ethiopian Federal Police logo" className="h-full w-full object-contain" />
            </div>
            <div>
              <p className="text-sm font-bold text-navy-950">{tApp('name')}</p>
              <div className="mt-1 h-1 w-16 rounded-full brand-gradient" />
            </div>
          </div>

          <div className="mb-2 text-xs font-semibold uppercase tracking-[0.18em] text-navy-600">{t('brandTag')}</div>
          <h2 className="text-3xl font-bold tracking-tight text-navy-950">{t('title')}</h2>
          <p className="mt-2 text-sm text-slate-500">{t('subtitle')}</p>

          {!isSupabaseConfigured ? (
            <Alert variant="warning" className="mt-6">
              <p className="font-semibold">{t('missingConfig')}</p>
              <p className="mt-1 text-xs leading-relaxed">{t('missingConfigHint')}</p>
            </Alert>
          ) : null}

          {error ? (
            <Alert variant="error" className="mt-6">
              {error}
            </Alert>
          ) : null}

          <form onSubmit={onSubmit} className="mt-7 space-y-5">
            <Field label={t('email')} htmlFor="email">
              <div className="relative">
                <Mail className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
                <Input
                  id="email"
                  type="email"
                  autoComplete="username"
                  required
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="office@efp.gov.et"
                  className="h-11 pl-10"
                />
              </div>
            </Field>

            <Field label={t('password')} htmlFor="password">
              <div className="relative">
                <Lock className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
                <Input
                  id="password"
                  type={showPassword ? 'text' : 'password'}
                  autoComplete="current-password"
                  required
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="••••••••"
                  className="h-11 pl-10 pr-11"
                />
                <button
                  type="button"
                  onClick={() => setShowPassword((value) => !value)}
                  className="absolute right-2 top-1/2 -translate-y-1/2 rounded-md p-1.5 text-slate-400 hover:bg-slate-100 hover:text-slate-600"
                  aria-label={showPassword ? 'Hide password' : 'Show password'}
                >
                  {showPassword ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
                </button>
              </div>
            </Field>

            <Button type="submit" disabled={loading || !isSupabaseConfigured} className="h-11 w-full text-sm font-semibold">
              {loading ? t('signingIn') : t('submit')}
            </Button>
          </form>

          <div className="mt-6 flex items-start gap-2 rounded-lg border border-slate-200 bg-slate-50 px-3.5 py-3 text-xs text-slate-500">
            <ShieldCheck className="mt-0.5 h-4 w-4 shrink-0 text-navy-600" />
            <span>{t('demoHint')}</span>
          </div>

          <div className="mt-8 flex items-center gap-3">
            <div className="h-1 flex-1 rounded-full brand-gradient opacity-80" />
            <span className="text-[11px] font-medium uppercase tracking-wider text-slate-400">ET · EFP</span>
          </div>
          <p className="mt-4 text-xs text-slate-400">{t('footer')}</p>
        </div>
      </section>
    </div>
  );
}
