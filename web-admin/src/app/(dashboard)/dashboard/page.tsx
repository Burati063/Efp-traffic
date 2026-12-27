'use client';

import { useCallback, useEffect, useState } from 'react';
import Link from 'next/link';
import { useTranslations } from 'next-intl';
import {
  AlertTriangle,
  ArrowUpRight,
  Banknote,
  CalendarClock,
  FileBarChart2,
  HandCoins,
  LibraryBig,
  ReceiptText,
  Scale,
  TrendingUp,
  Wallet,
} from 'lucide-react';
import { supabase } from '@/lib/supabase';
import { useAppLocale } from '@/i18n/LocaleProvider';
import type { DashboardStats, PenaltyStatus } from '@/lib/types';
import { errorKey, formatAmount, formatNumber, nameFor } from '@/lib/utils';
import { Alert, Button, Card, EmptyState, LoadingBlock, PageHeader, Spinner } from '@/components/ui';

const STATUS_COLORS: Record<PenaltyStatus, string> = {
  ISSUED: '#f59e0b',
  PAID: '#10b981',
  PAID_PHYSICAL: '#25529d',
  CANCELLED: '#f43f5e',
};

function MiniBars({
  data,
  valueKey,
  labelKey,
  gradient,
}: {
  data: Array<Record<string, unknown>>;
  valueKey: string;
  labelKey: string;
  gradient: string;
}) {
  const values = data.map((item) => Number(item[valueKey] ?? 0));
  const max = Math.max(1, ...values);
  return (
    <div className="flex h-44 items-end gap-1 sm:gap-1.5">
      {data.map((item, index) => {
        const value = values[index];
        const height = Math.max(2, Math.round((value / max) * 100));
        const showLabel = data.length <= 12 || index % 5 === 0 || index === data.length - 1;
        return (
          <div key={String(item[labelKey]) + index} className="group flex h-full min-w-0 flex-1 flex-col items-center justify-end gap-1.5">
            <div className="relative flex w-full flex-1 items-end justify-center">
              <div
                className={`w-full max-w-[26px] rounded-t-md transition-all duration-300 group-hover:opacity-80 ${gradient}`}
                style={{ height: `${height}%` }}
                title={`${item[labelKey]}: ${formatNumber(value)}`}
              />
            </div>
            <span className="h-3.5 w-full truncate text-center text-[9px] font-medium text-slate-400">
              {showLabel ? String(item[labelKey]) : ''}
            </span>
          </div>
        );
      })}
    </div>
  );
}

function StatCard({
  label,
  value,
  sub,
  icon,
  accent,
}: {
  label: string;
  value: string;
  sub?: string;
  icon: React.ReactNode;
  accent: string;
}) {
  return (
    <Card className="relative overflow-hidden p-5">
      <div className={`absolute inset-x-0 top-0 h-1 ${accent}`} />
      <div className="flex items-start justify-between gap-3">
        <div className="min-w-0">
          <p className="text-xs font-semibold uppercase tracking-wide text-slate-500">{label}</p>
          <p className="mt-2 truncate text-2xl font-bold tracking-tight text-navy-950">{value}</p>
          {sub ? <p className="mt-1 text-xs text-slate-500">{sub}</p> : null}
        </div>
        <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-navy-50 text-navy-700">{icon}</div>
      </div>
    </Card>
  );
}

export default function DashboardPage() {
  const t = useTranslations('dashboard');
  const tErrors = useTranslations('errors');
  const tCommon = useTranslations('common');
  const { locale } = useAppLocale();
  const [stats, setStats] = useState<DashboardStats | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const load = useCallback(async () => {
    setLoading(true);
    setError('');
    const { data, error: rpcError } = await supabase.rpc('admin_dashboard_stats');
    if (rpcError) {
      setError(`${t('loadError')} ${tErrors(errorKey(rpcError))}`);
      setStats(null);
    } else {
      setStats(data as DashboardStats);
    }
    setLoading(false);
  }, [t, tErrors]);

  useEffect(() => {
    void load();
  }, [load]);

  if (loading && !stats) {
    return (
      <>
        <PageHeader title={t('title')} subtitle={t('subtitle')} />
        <LoadingBlock label={tCommon('loading')} />
      </>
    );
  }

  if (!stats) {
    return (
      <>
        <PageHeader title={t('title')} subtitle={t('subtitle')} />
        <Alert variant="error">{error || t('loadError')}</Alert>
        <Button className="mt-4" onClick={() => void load()}>
          {tCommon('refresh')}
        </Button>
      </>
    );
  }

  const statusTotal = stats.by_status.reduce((sum, item) => sum + item.count, 0) || 1;
  let cumulative = 0;
  const conicStops = stats.by_status
    .map((item) => {
      const start = (cumulative / statusTotal) * 360;
      cumulative += item.count;
      const end = (cumulative / statusTotal) * 360;
      return `${STATUS_COLORS[item.status]} ${start}deg ${end}deg`;
    })
    .join(', ');
  const statusLabel: Record<PenaltyStatus, string> = {
    ISSUED: t('statusIssued'),
    PAID: t('statusPaid'),
    PAID_PHYSICAL: t('statusPaidPhysical'),
    CANCELLED: t('statusCancelled'),
  };
  const hasAny = stats.total_penalties > 0;

  return (
    <div>
      <PageHeader
        title={t('title')}
        subtitle={t('subtitle')}
        actions={
          <Button variant="secondary" size="sm" onClick={() => void load()} disabled={loading}>
            {loading ? <Spinner className="h-4 w-4" /> : null}
            {tCommon('refresh')}
          </Button>
        }
      />

      {error ? <Alert variant="error" className="mb-5">{error}</Alert> : null}

      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard label={t('totalPenalties')} value={formatNumber(stats.total_penalties)} sub={`${t('todayIssued')}: ${formatNumber(stats.today_count)}`} icon={<ReceiptText className="h-5 w-5" />} accent="bg-navy-700" />
        <StatCard label={t('collected')} value={`ETB ${formatAmount(stats.collected)}`} sub={`${t('paidCount')}: ${formatNumber(stats.paid_count + stats.paid_physical_count)}`} icon={<Wallet className="h-5 w-5" />} accent="bg-emerald-500" />
        <StatCard label={t('outstanding')} value={`ETB ${formatAmount(stats.outstanding)}`} sub={`${t('issuedCount')}: ${formatNumber(stats.issued_count)}`} icon={<Scale className="h-5 w-5" />} accent="bg-amber-500" />
        <StatCard label={t('annexBTriggered')} value={formatNumber(stats.annex_b_triggered)} sub={`${t('cancelledCount')}: ${formatNumber(stats.cancelled_count)}`} icon={<AlertTriangle className="h-5 w-5" />} accent="bg-rose-500" />
      </div>

      {!hasAny ? (
        <Card className="mt-5">
          <EmptyState
            title={t('noData')}
            action={
              <Link href="/penalties/" className="text-sm font-medium text-navy-700 hover:underline">
                {t('quickActions')} →
              </Link>
            }
          />
        </Card>
      ) : (
        <>
          <div className="mt-5 grid gap-5 xl:grid-cols-3">
            <Card className="p-5 xl:col-span-2">
              <div className="mb-4 flex items-center justify-between gap-3">
                <div>
                  <h2 className="text-sm font-semibold text-navy-950">{t('last30Days')}</h2>
                  <p className="text-xs text-slate-500">{t('chartCount')}</p>
                </div>
                <div className="flex h-9 w-9 items-center justify-center rounded-lg bg-navy-50 text-navy-700">
                  <TrendingUp className="h-4 w-4" />
                </div>
              </div>
              <MiniBars data={stats.daily as unknown as Array<Record<string, unknown>>} valueKey="count" labelKey="label" gradient="bg-gradient-to-t from-navy-800 to-navy-500" />
            </Card>

            <Card className="p-5">
              <h2 className="text-sm font-semibold text-navy-950">{t('byStatus')}</h2>
              <div className="mt-5 flex flex-col items-center gap-5 sm:flex-row xl:flex-col">
                <div
                  className="relative h-36 w-36 shrink-0 rounded-full"
                  style={{ background: hasAny ? `conic-gradient(${conicStops})` : '#e2e8f0' }}
                >
                  <div className="absolute inset-4 flex flex-col items-center justify-center rounded-full bg-white text-center">
                    <span className="text-xl font-bold text-navy-950">{formatNumber(stats.total_penalties)}</span>
                    <span className="text-[10px] font-medium uppercase tracking-wide text-slate-400">{t('penalties')}</span>
                  </div>
                </div>
                <ul className="w-full space-y-2.5">
                  {stats.by_status.map((item) => (
                    <li key={item.status} className="flex items-center justify-between gap-3 text-sm">
                      <span className="flex items-center gap-2 text-slate-600">
                        <span className="h-2.5 w-2.5 rounded-full" style={{ backgroundColor: STATUS_COLORS[item.status] }} />
                        {statusLabel[item.status]}
                      </span>
                      <span className="font-semibold text-navy-950">{formatNumber(item.count)}</span>
                    </li>
                  ))}
                </ul>
              </div>
            </Card>
          </div>

          <div className="mt-5 grid gap-5 xl:grid-cols-3">
            <Card className="p-5 xl:col-span-2">
              <div className="mb-4 flex items-center justify-between gap-3">
                <div>
                  <h2 className="text-sm font-semibold text-navy-950">{t('monthlyTrend')}</h2>
                  <p className="text-xs text-slate-500">{t('chartCollected')}</p>
                </div>
                <div className="flex h-9 w-9 items-center justify-center rounded-lg bg-emerald-50 text-emerald-700">
                  <Banknote className="h-4 w-4" />
                </div>
              </div>
              <MiniBars data={stats.monthly as unknown as Array<Record<string, unknown>>} valueKey="collected" labelKey="label" gradient="bg-gradient-to-t from-emerald-700 to-gold-400" />
            </Card>

            <Card className="p-5">
              <h2 className="text-sm font-semibold text-navy-950">{t('byOfficer')}</h2>
              {stats.by_officer.length === 0 ? (
                <p className="mt-4 text-sm text-slate-500">{t('noData')}</p>
              ) : (
                <ul className="mt-4 space-y-3">
                  {stats.by_officer.map((officer, index) => (
                    <li key={officer.officer_id} className="flex items-center gap-3">
                      <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-navy-900 text-xs font-bold text-white">
                        {index + 1}
                      </span>
                      <div className="min-w-0 flex-1">
                        <p className="truncate text-sm font-medium text-navy-950">{officer.full_name}</p>
                        <p className="text-xs text-slate-500">
                          {t('penalties')}: {formatNumber(officer.total)} · ETB {formatAmount(officer.collected)}
                        </p>
                      </div>
                    </li>
                  ))}
                </ul>
              )}
            </Card>
          </div>

          <Card className="mt-5 overflow-hidden">
            <div className="border-b border-slate-200 px-5 py-4">
              <h2 className="text-sm font-semibold text-navy-950">{t('byCategory')}</h2>
            </div>
            <div className="overflow-x-auto">
              <table className="min-w-full divide-y divide-slate-200">
                <thead className="bg-slate-50">
                  <tr>
                    <th className="px-5 py-3 text-left text-[11px] font-semibold uppercase tracking-wide text-slate-500">{t('byCategory')}</th>
                    <th className="px-5 py-3 text-right text-[11px] font-semibold uppercase tracking-wide text-slate-500">{t('penalties')}</th>
                    <th className="px-5 py-3 text-right text-[11px] font-semibold uppercase tracking-wide text-slate-500">{t('categoryCollected')}</th>
                    <th className="px-5 py-3 text-right text-[11px] font-semibold uppercase tracking-wide text-slate-500">{t('categoryOutstanding')}</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {stats.by_category.map((category) => (
                    <tr key={category.category_number} className="hover:bg-slate-50/70">
                      <td className="px-5 py-3 text-sm font-medium text-navy-950">{nameFor(locale, category.name_en, category.name_am)}</td>
                      <td className="px-5 py-3 text-right text-sm text-slate-700">{formatNumber(category.count)}</td>
                      <td className="px-5 py-3 text-right text-sm font-medium text-emerald-700">ETB {formatAmount(category.collected)}</td>
                      <td className="px-5 py-3 text-right text-sm font-medium text-amber-700">ETB {formatAmount(category.outstanding)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </Card>
        </>
      )}

      <div className="mt-6">
        <h2 className="mb-3 text-sm font-semibold text-navy-950">{t('quickActions')}</h2>
        <div className="grid gap-4 md:grid-cols-3">
          <Link href="/reconcile/" className="group rounded-xl border border-slate-200 bg-white p-4 shadow-card transition hover:-translate-y-0.5 hover:border-navy-300 hover:shadow-lg">
            <div className="flex items-start gap-3">
              <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-emerald-50 text-emerald-700"><HandCoins className="h-5 w-5" /></div>
              <div className="min-w-0 flex-1">
                <p className="text-sm font-semibold text-navy-950 group-hover:text-navy-700">{t('quickReconcile')}</p>
                <p className="mt-1 text-xs text-slate-500">{t('quickReconcileHint')}</p>
              </div>
              <ArrowUpRight className="h-4 w-4 shrink-0 text-slate-300 group-hover:text-navy-600" />
            </div>
          </Link>
          <Link href="/catalogue/" className="group rounded-xl border border-slate-200 bg-white p-4 shadow-card transition hover:-translate-y-0.5 hover:border-navy-300 hover:shadow-lg">
            <div className="flex items-start gap-3">
              <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-navy-50 text-navy-700"><LibraryBig className="h-5 w-5" /></div>
              <div className="min-w-0 flex-1">
                <p className="text-sm font-semibold text-navy-950 group-hover:text-navy-700">{t('quickCatalogue')}</p>
                <p className="mt-1 text-xs text-slate-500">{t('quickCatalogueHint')}</p>
              </div>
              <ArrowUpRight className="h-4 w-4 shrink-0 text-slate-300 group-hover:text-navy-600" />
            </div>
          </Link>
          <Link href="/reports/" className="group rounded-xl border border-slate-200 bg-white p-4 shadow-card transition hover:-translate-y-0.5 hover:border-navy-300 hover:shadow-lg">
            <div className="flex items-start gap-3">
              <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-gold-50 text-gold-700"><FileBarChart2 className="h-5 w-5" /></div>
              <div className="min-w-0 flex-1">
                <p className="text-sm font-semibold text-navy-950 group-hover:text-navy-700">{t('quickReports')}</p>
                <p className="mt-1 text-xs text-slate-500">{t('quickReportsHint')}</p>
              </div>
              <ArrowUpRight className="h-4 w-4 shrink-0 text-slate-300 group-hover:text-navy-600" />
            </div>
          </Link>
        </div>
      </div>

      <div className="mt-6 flex items-center gap-2 text-xs text-slate-400">
        <CalendarClock className="h-3.5 w-3.5" />
        <span>{t('todayIssued')}: {formatNumber(stats.today_count)}</span>
      </div>
    </div>
  );
}
