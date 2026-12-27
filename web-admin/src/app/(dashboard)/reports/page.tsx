'use client';

import { useCallback, useEffect, useMemo, useState } from 'react';
import { useTranslations } from 'next-intl';
import { Download, FileBarChart2, Printer, RefreshCw } from 'lucide-react';
import { supabase } from '@/lib/supabase';
import { useAppLocale } from '@/i18n/LocaleProvider';
import { assetUrl } from '@/lib/paths';
import type { PenaltyCategory, PenaltyRow, PenaltyStatus, StaffProfile } from '@/lib/types';
import { PENALTY_SELECT } from '@/lib/types';
import { daysAgoIso, errorKey, formatAmount, formatDate, nameFor, todayIso } from '@/lib/utils';
import {
  buildReportCsv,
  reportFilename,
  reportStatusLabel,
  summarizeReport,
  type ReportRow,
} from '@/lib/reports';
import {
  Alert,
  Button,
  Card,
  EmptyState,
  Field,
  Input,
  LoadingBlock,
  PageHeader,
  Select,
  Spinner,
  tdClass,
  thClass,
} from '@/components/ui';

interface Filters {
  from: string;
  to: string;
  status: string;
  officer: string;
  category: string;
}

const PAGE_SIZE = 1000;
const MAX_ROWS = 10000;

export default function ReportsPage() {
  const t = useTranslations('reports');
  const tCommon = useTranslations('common');
  const tErrors = useTranslations('errors');
  const tReconcile = useTranslations('reconcile');
  const { locale } = useAppLocale();

  const defaults = useMemo<Filters>(
    () => ({ from: daysAgoIso(30), to: todayIso(), status: '', officer: 'all', category: 'all' }),
    [],
  );
  const [filters, setFilters] = useState<Filters>(defaults);
  const [query, setQuery] = useState<Filters>(defaults);
  const [rows, setRows] = useState<PenaltyRow[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [officers, setOfficers] = useState<Pick<StaffProfile, 'id' | 'full_name'>[]>([]);
  const [categories, setCategories] = useState<PenaltyCategory[]>([]);

  useEffect(() => {
    const loadLookups = async () => {
      const [officerRes, categoryRes] = await Promise.all([
        supabase.from('profiles').select('id, full_name').in('role', ['officer', 'admin']).order('full_name'),
        supabase.from('penalty_categories').select('*').order('category_number'),
      ]);
      if (!officerRes.error) setOfficers((officerRes.data ?? []) as Pick<StaffProfile, 'id' | 'full_name'>[]);
      if (!categoryRes.error) setCategories((categoryRes.data ?? []) as PenaltyCategory[]);
    };
    void loadLookups();
  }, []);

  const load = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const collected: PenaltyRow[] = [];
      for (let offset = 0; offset < MAX_ROWS; offset += PAGE_SIZE) {
        let q = supabase
          .from('penalties')
          .select(PENALTY_SELECT)
          .order('penalty_date', { ascending: false })
          .order('created_at', { ascending: false })
          .range(offset, offset + PAGE_SIZE - 1);
        if (query.from) q = q.gte('penalty_date', query.from);
        if (query.to) q = q.lte('penalty_date', query.to);
        if (query.status) q = q.eq('status', query.status);
        if (query.officer !== 'all') q = q.eq('officer_id', query.officer);
        if (query.category !== 'all') q = q.eq('category_id', query.category);
        const { data, error: queryError } = await q;
        if (queryError) throw queryError;
        const batch = (data ?? []) as unknown as PenaltyRow[];
        collected.push(...batch);
        if (batch.length < PAGE_SIZE) break;
      }
      setRows(collected);
    } catch (err) {
      setError(`${t('loadError')} ${tErrors(errorKey(err))}`);
      setRows([]);
    } finally {
      setLoading(false);
    }
  }, [query, t, tErrors]);

  useEffect(() => {
    void load();
  }, [load]);

  const paymentLabel = (method: string | null) => {
    if (method === 'CASH') return tReconcile('cashBadge');
    if (method === 'CHAPA') return 'Chapa';
    return '—';
  };

  const reportRows = useMemo<ReportRow[]>(
    () =>
      rows.map((row) => ({
        reference_number: row.reference_number,
        penalty_date: row.penalty_date,
        driver_name: row.drivers?.full_name ?? '',
        licence_number: row.drivers?.licence_number ?? '',
        officer_name: row.officer?.full_name ?? '',
        category: nameFor(locale, row.penalty_categories?.name_en, row.penalty_categories?.name_am),
        offence: nameFor(locale, row.penalty_offences?.name_en, row.penalty_offences?.name_am),
        amount: Number(row.amount),
        status: row.status,
        payment_method: row.payment_method ?? '',
        payment_ref: row.payment_ref ?? '',
      })),
    [rows, locale],
  );

  const summary = useMemo(() => summarizeReport(reportRows), [reportRows]);

  const filterSummary = useMemo(() => {
    const parts: string[] = [];
    parts.push(query.from ? t('rangeFrom', { date: formatDate(query.from) }) : t('rangeAll'));
    if (query.to) parts.push(t('rangeTo', { date: formatDate(query.to) }));
    parts.push(`${t('status')}: ${query.status ? reportStatusLabel(query.status as PenaltyStatus, tCommon) : t('all')}`);
    const officer = officers.find((item) => item.id === query.officer);
    parts.push(`${t('officer')}: ${query.officer === 'all' ? t('all') : officer?.full_name ?? '—'}`);
    const category = categories.find((item) => item.id === query.category);
    parts.push(`${t('category')}: ${query.category === 'all' ? t('all') : category ? nameFor(locale, category.name_en, category.name_am) : '—'}`);
    return parts.join(' · ');
  }, [query, officers, categories, locale, t, tCommon]);

  const applyFilters = () => {
    setQuery({ ...filters });
  };

  const resetFilters = () => {
    setFilters({ ...defaults });
    setQuery({ ...defaults });
  };

  const exportCsv = () => {
    const headers = [
      t('date'),
      t('reference'),
      t('driver'),
      t('licenceCol'),
      t('officerCol'),
      t('category'),
      t('offence'),
      t('amount'),
      t('statusCol'),
      t('paymentCol'),
      t('paymentRefCol'),
    ];
    const csvRows = reportRows.map((row) => [
      row.penalty_date,
      row.reference_number,
      row.driver_name,
      row.licence_number,
      row.officer_name,
      row.category,
      row.offence,
      row.amount.toFixed(2),
      reportStatusLabel(row.status, tCommon),
      paymentLabel(row.payment_method),
      row.payment_ref,
    ]);
    const csv = buildReportCsv(headers, csvRows);
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url;
    link.download = reportFilename(query.from, query.to, locale);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
    URL.revokeObjectURL(url);
  };

  return (
    <div>
      <div className="no-print">
        <PageHeader title={t('title')} subtitle={t('subtitle')} />
      </div>

      <Card className="no-print mb-5 p-5">
        <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-5">
          <Field label={t('fromDate')}>
            <Input type="date" value={filters.from} onChange={(event) => setFilters({ ...filters, from: event.target.value })} />
          </Field>
          <Field label={t('toDate')}>
            <Input type="date" value={filters.to} onChange={(event) => setFilters({ ...filters, to: event.target.value })} />
          </Field>
          <Field label={t('status')}>
            <Select value={filters.status} onChange={(event) => setFilters({ ...filters, status: event.target.value })}>
              <option value="">{t('all')}</option>
              <option value="ISSUED">{reportStatusLabel('ISSUED', tCommon)}</option>
              <option value="PAID">{reportStatusLabel('PAID', tCommon)}</option>
              <option value="PAID_PHYSICAL">{reportStatusLabel('PAID_PHYSICAL', tCommon)}</option>
              <option value="CANCELLED">{reportStatusLabel('CANCELLED', tCommon)}</option>
            </Select>
          </Field>
          <Field label={t('officer')}>
            <Select value={filters.officer} onChange={(event) => setFilters({ ...filters, officer: event.target.value })}>
              <option value="all">{t('all')}</option>
              {officers.map((officer) => (
                <option key={officer.id} value={officer.id}>{officer.full_name}</option>
              ))}
            </Select>
          </Field>
          <Field label={t('category')}>
            <Select value={filters.category} onChange={(event) => setFilters({ ...filters, category: event.target.value })}>
              <option value="all">{t('all')}</option>
              {categories.map((category) => (
                <option key={category.id} value={category.id}>{nameFor(locale, category.name_en, category.name_am)}</option>
              ))}
            </Select>
          </Field>
        </div>
        <div className="mt-4 flex flex-wrap items-center justify-between gap-3">
          <p className="text-xs text-slate-500">{filterSummary}</p>
          <div className="flex flex-wrap items-center gap-2">
            <Button variant="ghost" size="sm" onClick={resetFilters}>{t('reset')}</Button>
            <Button size="sm" onClick={applyFilters} disabled={loading}>
              {loading ? <Spinner className="h-4 w-4" /> : <RefreshCw className="h-4 w-4" />}
              {t('apply')}
            </Button>
          </div>
        </div>
      </Card>

      {error ? <Alert variant="error" className="no-print mb-5">{error}</Alert> : null}

      {/* Print-only report header */}
      <div className="print-only mb-4">
        <div className="flex items-start justify-between gap-4 border-b-2 border-slate-800 pb-3">
          <div className="flex items-center gap-3">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img src={assetUrl('/efp-logo.png')} alt="EFP" className="h-16 w-16 object-contain" />
            <div>
              <p className="text-[10px] font-semibold uppercase tracking-[0.18em] text-slate-500">Ethiopian Federal Police · Traffic Police</p>
              <h1 className="text-xl font-bold text-navy-950">{t('reportTitle')}</h1>
              <p className="mt-0.5 text-[10px] text-slate-500">{filterSummary}</p>
            </div>
          </div>
          <div className="text-right text-[10px] text-slate-500">
            <p>{t('generatedOn', { date: formatDate(todayIso()) })}</p>
            <div className="mt-2 flex justify-end gap-1">
              <span className="h-1.5 w-8 bg-emerald-500" />
              <span className="h-1.5 w-8 bg-gold-400" />
              <span className="h-1.5 w-8 bg-red-500" />
            </div>
          </div>
        </div>
        <div className="mt-3 flex flex-wrap gap-6 text-[11px]">
          <span><strong>{t('summaryCount')}:</strong> {summary.count}</span>
          <span><strong>{t('summaryTotal')}:</strong> ETB {formatAmount(summary.total)}</span>
          <span><strong>{t('summaryCollected')}:</strong> ETB {formatAmount(summary.collected)}</span>
          <span><strong>{t('summaryOutstanding')}:</strong> ETB {formatAmount(summary.outstanding)}</span>
        </div>
      </div>

      <div className="no-print mb-5 grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <Card className="p-4">
          <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-500">{t('summaryCount')}</p>
          <p className="mt-2 text-2xl font-bold text-navy-950">{summary.count.toLocaleString('en-US')}</p>
        </Card>
        <Card className="p-4">
          <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-500">{t('summaryTotal')}</p>
          <p className="mt-2 text-2xl font-bold text-navy-950">ETB {formatAmount(summary.total)}</p>
        </Card>
        <Card className="relative overflow-hidden p-4">
          <div className="absolute inset-x-0 top-0 h-1 bg-emerald-500" />
          <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-500">{t('summaryCollected')}</p>
          <p className="mt-2 text-2xl font-bold text-emerald-700">ETB {formatAmount(summary.collected)}</p>
        </Card>
        <Card className="p-4">
          <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-500">{t('summaryOutstanding')}</p>
          <p className="mt-2 text-2xl font-bold text-amber-700">ETB {formatAmount(summary.outstanding)}</p>
        </Card>
      </div>

      <Card className="no-print mb-5 flex flex-col gap-3 p-4 sm:flex-row sm:items-center sm:justify-between">
        <p className="text-xs leading-relaxed text-slate-500">{t('printHint')}</p>
        <div className="flex flex-wrap items-center gap-2">
          <Button variant="secondary" onClick={exportCsv} disabled={loading || reportRows.length === 0}>
            <Download className="h-4 w-4" /> {t('exportCsv')}
          </Button>
          <Button onClick={() => window.print()} disabled={loading || reportRows.length === 0}>
            <Printer className="h-4 w-4" /> {t('exportPdf')}
          </Button>
        </div>
      </Card>

      <Card className="print-area overflow-hidden print:border-0 print:shadow-none">
        {loading ? (
          <LoadingBlock label={tCommon('loading')} />
        ) : reportRows.length === 0 ? (
          <EmptyState
            title={t('noResults')}
            action={<div className="flex h-11 w-11 items-center justify-center rounded-full bg-slate-100 text-slate-400"><FileBarChart2 className="h-5 w-5" /></div>}
          />
        ) : (
          <div className="overflow-x-auto">
            <table className="min-w-full divide-y divide-slate-200">
              <thead className="bg-slate-50">
                <tr>
                  <th className={thClass}>{t('date')}</th>
                  <th className={thClass}>{t('reference')}</th>
                  <th className={thClass}>{t('driver')}</th>
                  <th className={thClass}>{t('officerCol')}</th>
                  <th className={thClass}>{t('category')}</th>
                  <th className={thClass}>{t('offence')}</th>
                  <th className={`${thClass} text-right`}>{t('amount')}</th>
                  <th className={thClass}>{t('statusCol')}</th>
                  <th className={thClass}>{t('paymentCol')}</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {reportRows.map((row) => (
                  <tr key={row.reference_number} className="align-top hover:bg-slate-50/70">
                    <td className={tdClass}>{formatDate(row.penalty_date)}</td>
                    <td className={`${tdClass} font-mono text-xs font-semibold text-navy-900`}>{row.reference_number}</td>
                    <td className={tdClass}>
                      <p className="font-medium text-navy-950">{row.driver_name}</p>
                      <p className="text-xs text-slate-500">{row.licence_number}</p>
                    </td>
                    <td className={tdClass}>{row.officer_name}</td>
                    <td className={tdClass}>{row.category}</td>
                    <td className={`${tdClass} max-w-[300px] whitespace-normal`}>{row.offence}</td>
                    <td className={`${tdClass} text-right font-semibold text-navy-950`}>{formatAmount(row.amount)}</td>
                    <td className={tdClass}>{reportStatusLabel(row.status, tCommon)}</td>
                    <td className={tdClass}>
                      <p>{paymentLabel(row.payment_method)}</p>
                      {row.payment_ref ? <p className="text-xs text-slate-400">{row.payment_ref}</p> : null}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </Card>
    </div>
  );
}
