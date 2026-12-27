'use client';

import { useCallback, useEffect, useState, type FormEvent } from 'react';
import { useTranslations } from 'next-intl';
import { AlertTriangle, Copy, Eye, Filter, ReceiptText, RefreshCw, Search, XCircle } from 'lucide-react';
import { supabase } from '@/lib/supabase';
import { useStaff } from '@/components/AppShell';
import { useAppLocale } from '@/i18n/LocaleProvider';
import type { AnnexBAction, PenaltyRow } from '@/lib/types';
import { PENALTY_SELECT } from '@/lib/types';
import {
  copyToClipboard,
  errorKey,
  formatAmount,
  formatDate,
  formatDateTime,
  nameFor,
  statusBadgeClass,
  statusLabelKey,
} from '@/lib/utils';
import {
  Alert,
  Badge,
  Button,
  Card,
  EmptyState,
  Field,
  Input,
  Label,
  LoadingBlock,
  Modal,
  PageHeader,
  Pagination,
  Select,
  Spinner,
  Textarea,
  tdClass,
  thClass,
} from '@/components/ui';

const PAGE_SIZE = 15;

export default function PenaltiesPage() {
  const t = useTranslations('penalties');
  const tDash = useTranslations('dashboard');
  const tCommon = useTranslations('common');
  const tErrors = useTranslations('errors');
  const tCatalogue = useTranslations('catalogue');
  const profile = useStaff();
  const { locale } = useAppLocale();

  const [rows, setRows] = useState<PenaltyRow[]>([]);
  const [total, setTotal] = useState(0);
  const [page, setPage] = useState(1);
  const [search, setSearch] = useState('');
  const [status, setStatus] = useState('');
  const [from, setFrom] = useState('');
  const [to, setTo] = useState('');
  const [tick, setTick] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');
  const [selected, setSelected] = useState<PenaltyRow | null>(null);
  const [cancelReason, setCancelReason] = useState('');
  const [cancelling, setCancelling] = useState(false);
  const [cancelError, setCancelError] = useState('');
  const [copied, setCopied] = useState(false);

  // Debounced filters reset pagination.
  useEffect(() => {
    const handle = setTimeout(() => {
      setPage(1);
      setTick((value) => value + 1);
    }, 350);
    return () => clearTimeout(handle);
  }, [search, status, from, to]);

  const load = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      let query = supabase
        .from('penalties')
        .select(PENALTY_SELECT, { count: 'exact' })
        .order('created_at', { ascending: false })
        .range((page - 1) * PAGE_SIZE, page * PAGE_SIZE - 1);

      if (status) query = query.eq('status', status);
      if (from) query = query.gte('penalty_date', from);
      if (to) query = query.lte('penalty_date', to);

      const term = search.trim().replace(/[,()%*]/g, ' ').trim();
      if (term) {
        const { data: matches } = await supabase
          .from('drivers')
          .select('id')
          .or(`full_name.ilike.%${term}%,licence_number.ilike.%${term}%,phone.ilike.%${term}%`)
          .limit(200);
        const ids = (matches ?? []).map((item) => (item as { id: string }).id);
        const refPart = term.replace(/[^A-Za-z0-9-]/g, '');
        const parts: string[] = [];
        if (refPart) parts.push(`reference_number.ilike.%${refPart}%`);
        if (ids.length > 0) parts.push(`driver_id.in.(${ids.join(',')})`);
        if (parts.length === 0) {
          setRows([]);
          setTotal(0);
          setLoading(false);
          return;
        }
        query = query.or(parts.join(','));
      }

      const { data, error: queryError, count } = await query;
      if (queryError) throw queryError;
      setRows((data ?? []) as unknown as PenaltyRow[]);
      setTotal(count ?? 0);
    } catch (err) {
      setError(`${t('loadError')} ${tErrors(errorKey(err))}`);
      setRows([]);
      setTotal(0);
    } finally {
      setLoading(false);
    }
  }, [page, status, from, to, search, t, tErrors]);

  useEffect(() => {
    void load();
  }, [load, tick]);

  const resetFilters = () => {
    setSearch('');
    setStatus('');
    setFrom('');
    setTo('');
  };

  const openDetails = (row: PenaltyRow) => {
    setSelected(row);
    setCancelReason('');
    setCancelError('');
    setCopied(false);
  };

  const closeDetails = () => {
    if (cancelling) return;
    setSelected(null);
  };

  const onSearchSubmit = (event: FormEvent) => {
    event.preventDefault();
    setPage(1);
    setTick((value) => value + 1);
  };

  const onCopyReference = async (reference: string) => {
    const ok = await copyToClipboard(reference);
    if (ok) {
      setCopied(true);
      setTimeout(() => setCopied(false), 1800);
    }
  };

  const onCancelPenalty = async () => {
    if (!selected) return;
    if (cancelReason.trim().length < 3) {
      setCancelError(tErrors('REASON_REQUIRED'));
      return;
    }
    setCancelling(true);
    setCancelError('');
    const { error: rpcError } = await supabase.rpc('cancel_penalty', {
      p_penalty_id: selected.id,
      p_reason: cancelReason.trim(),
    });
    setCancelling(false);
    if (rpcError) {
      setCancelError(`${t('cancelFailed')} ${tErrors(errorKey(rpcError))}`);
      return;
    }
    setSelected(null);
    setNotice(t('cancelSuccess'));
    setTick((value) => value + 1);
  };

  const paymentLabel = (row: PenaltyRow) => {
    if (row.payment_method === 'CASH') return t('cashReceipt');
    if (row.payment_method === 'CHAPA') return t('onlinePayment');
    return t('notPaid');
  };

  const pageCount = Math.max(1, Math.ceil(total / PAGE_SIZE));

  return (
    <div>
      <PageHeader title={t('title')} subtitle={t('subtitle')} />

      {notice ? (
        <Alert variant="success" className="mb-5">
          <div className="flex items-center justify-between gap-3">
            <span>{notice}</span>
            <button type="button" onClick={() => setNotice('')} className="text-xs font-semibold underline">
              {tCommon('close')}
            </button>
          </div>
        </Alert>
      ) : null}

      <Card className="mb-5 p-4">
        <form onSubmit={onSearchSubmit} className="grid gap-3 md:grid-cols-2 xl:grid-cols-5">
          <Field label={tCommon('search')} className="xl:col-span-2">
            <div className="relative">
              <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
              <Input
                value={search}
                onChange={(event) => setSearch(event.target.value)}
                placeholder={t('searchPlaceholder')}
                className="pl-9"
              />
            </div>
          </Field>
          <Field label={tCommon('status')}>
            <Select value={status} onChange={(event) => setStatus(event.target.value)}>
              <option value="">{t('allStatuses')}</option>
              <option value="ISSUED">{tDash('statusIssued')}</option>
              <option value="PAID">{tDash('statusPaid')}</option>
              <option value="PAID_PHYSICAL">{tDash('statusPaidPhysical')}</option>
              <option value="CANCELLED">{tDash('statusCancelled')}</option>
            </Select>
          </Field>
          <Field label={t('fromDate')}>
            <Input type="date" value={from} onChange={(event) => setFrom(event.target.value)} />
          </Field>
          <Field label={t('toDate')}>
            <Input type="date" value={to} onChange={(event) => setTo(event.target.value)} />
          </Field>
        </form>
        <div className="mt-3 flex flex-wrap items-center justify-between gap-3">
          <p className="flex items-center gap-1.5 text-xs text-slate-500">
            <Filter className="h-3.5 w-3.5" />
            {t('resultsCount', { count: total })}
          </p>
          <div className="flex items-center gap-2">
            {search || status || from || to ? (
              <Button variant="ghost" size="sm" onClick={resetFilters}>
                {tCommon('reset')}
              </Button>
            ) : null}
            <Button variant="secondary" size="sm" onClick={() => { setPage(1); setTick((value) => value + 1); }} disabled={loading}>
              {loading ? <Spinner className="h-4 w-4" /> : <RefreshCw className="h-4 w-4" />}
              {tCommon('refresh')}
            </Button>
          </div>
        </div>
      </Card>

      {error ? <Alert variant="error" className="mb-5">{error}</Alert> : null}

      <Card className="overflow-hidden">
        {loading && rows.length === 0 ? (
          <LoadingBlock label={tCommon('loading')} />
        ) : rows.length === 0 ? (
          <EmptyState
            title={t('noResults')}
            action={
              <div className="flex h-11 w-11 items-center justify-center rounded-full bg-slate-100 text-slate-400">
                <ReceiptText className="h-5 w-5" />
              </div>
            }
          />
        ) : (
          <>
            <div className="overflow-x-auto">
              <table className="min-w-full divide-y divide-slate-200">
                <thead className="bg-slate-50">
                  <tr>
                    <th className={thClass}>{t('reference')}</th>
                    <th className={thClass}>{t('driver')}</th>
                    <th className={thClass}>{t('offence')}</th>
                    <th className={thClass}>{t('date')}</th>
                    <th className={`${thClass} text-right`}>{t('amount')}</th>
                    <th className={thClass}>{t('status')}</th>
                    <th className={`${thClass} text-right`}>{t('actions')}</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {rows.map((row) => (
                    <tr key={row.id} className="transition hover:bg-slate-50/80">
                      <td className={`${tdClass} font-mono text-xs font-semibold text-navy-900`}>{row.reference_number}</td>
                      <td className={tdClass}>
                        <p className="font-medium text-navy-950">{row.drivers?.full_name ?? '—'}</p>
                        <p className="text-xs text-slate-500">{row.drivers?.licence_number ?? ''}</p>
                      </td>
                      <td className={`${tdClass} max-w-[300px] whitespace-normal`}>
                        <p className="line-clamp-2 font-medium text-slate-700">
                          {nameFor(locale, row.penalty_offences?.name_en, row.penalty_offences?.name_am)}
                        </p>
                        <p className="text-xs text-slate-500">
                          {nameFor(locale, row.penalty_categories?.name_en, row.penalty_categories?.name_am)}
                          {row.annex_b_actions?.length ? (
                            <span className="ml-2 inline-flex items-center gap-1 text-rose-600">
                              <AlertTriangle className="h-3 w-3" /> Annex B
                            </span>
                          ) : null}
                        </p>
                      </td>
                      <td className={tdClass}>{formatDate(row.penalty_date)}</td>
                      <td className={`${tdClass} text-right font-semibold text-navy-950`}>{formatAmount(row.amount)}</td>
                      <td className={tdClass}>
                        <span className={`inline-flex rounded-full px-2.5 py-0.5 text-xs font-medium ring-1 ring-inset ${statusBadgeClass(row.status)}`}>
                          {tDash(statusLabelKey(row.status))}
                        </span>
                      </td>
                      <td className={`${tdClass} text-right`}>
                        <Button variant="secondary" size="sm" onClick={() => openDetails(row)}>
                          <Eye className="h-3.5 w-3.5" />
                          {t('view')}
                        </Button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            <Pagination page={page} pageCount={pageCount} onPageChange={setPage} />
          </>
        )}
      </Card>

      <Modal
        open={selected !== null}
        onClose={closeDetails}
        size="lg"
        title={
          selected ? (
            <span className="flex flex-wrap items-center gap-3">
              <span className="font-mono text-base text-navy-900">{selected.reference_number}</span>
              <Badge variant={selected.status === 'ISSUED' ? 'warning' : selected.status === 'CANCELLED' ? 'danger' : 'success'}>
                {tDash(statusLabelKey(selected.status))}
              </Badge>
            </span>
          ) : ''
        }
        footer={
          <Button variant="secondary" onClick={closeDetails} disabled={cancelling}>
            {tCommon('close')}
          </Button>
        }
      >
        {selected ? (
          <div className="space-y-6">
            <div className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-slate-200 bg-slate-50 px-4 py-3">
              <div>
                <p className="text-xs font-medium uppercase tracking-wide text-slate-500">{t('amount')}</p>
                <p className="mt-0.5 text-2xl font-bold text-navy-950">ETB {formatAmount(selected.amount)}</p>
              </div>
              <div className="flex items-center gap-2">
                <Button variant="secondary" size="sm" onClick={() => void onCopyReference(selected.reference_number)}>
                  <Copy className="h-3.5 w-3.5" />
                  {copied ? t('copied') : t('copyReference')}
                </Button>
              </div>
            </div>

            <div className="grid gap-x-6 gap-y-4 sm:grid-cols-2 lg:grid-cols-3">
              <Detail label={t('driver')} value={selected.drivers?.full_name ?? '—'} />
              <Detail label={t('licence')} value={selected.drivers?.licence_number ?? '—'} />
              <Detail label={t('phone')} value={selected.drivers?.phone ?? '—'} />
              <Detail label={t('vehicleType')} value={selected.drivers?.vehicle_type === 'other' ? t('otherVehicle') : t('privateVehicle')} />
              <Detail label={t('category')} value={nameFor(locale, selected.penalty_categories?.name_en, selected.penalty_categories?.name_am)} />
              <Detail label={t('date')} value={formatDate(selected.penalty_date)} />
              <Detail className="sm:col-span-2" label={t('offence')} value={nameFor(locale, selected.penalty_offences?.name_en, selected.penalty_offences?.name_am)} />
              <Detail label={t('paymentMethod')} value={paymentLabel(selected)} />
              <Detail label={t('paymentRef')} value={selected.payment_ref || '—'} />
              <Detail label={t('issuedBy')} value={selected.officer?.full_name ?? '—'} />
              <Detail label={t('createdAt')} value={formatDateTime(selected.created_at)} />
              {selected.notes ? <Detail className="sm:col-span-2 lg:col-span-3" label={t('notes')} value={selected.notes} /> : null}
              {selected.status === 'CANCELLED' ? (
                <>
                  <Detail label={t('cancellationReason')} value={selected.cancelled_reason || '—'} />
                  <Detail label={t('cancelledAt')} value={formatDateTime(selected.cancelled_at)} />
                </>
              ) : null}
            </div>

            <div>
              <h3 className="mb-2 text-sm font-semibold text-navy-950">{t('annexBActions')}</h3>
              {selected.annex_b_actions && selected.annex_b_actions.length > 0 ? (
                <div className="space-y-2">
                  {selected.annex_b_actions.map((action: AnnexBAction, index: number) => (
                    <div key={`${action.rule_id}-${index}`} className="flex items-start gap-3 rounded-xl border border-rose-200 bg-rose-50 px-4 py-3">
                      <AlertTriangle className="mt-0.5 h-4 w-4 shrink-0 text-rose-600" />
                      <div className="min-w-0">
                        <p className="text-sm font-medium text-rose-900">
                          {nameFor(locale, action.description_en, action.description_am)}
                        </p>
                        <p className="mt-0.5 text-xs text-rose-700/80">
                          {action.scope === 'grave' ? tCatalogue('scopeGrave') : tCatalogue('scopeAny')} · #{action.threshold}
                          {action.duration_months > 0 ? ` · ${action.duration_months} ${tCatalogue('months')}` : ''}
                        </p>
                      </div>
                    </div>
                  ))}
                </div>
              ) : (
                <p className="rounded-xl border border-dashed border-slate-200 px-4 py-3 text-sm text-slate-500">{t('noAnnexB')}</p>
              )}
            </div>

            {profile.role === 'admin' && selected.status === 'ISSUED' ? (
              <div className="rounded-xl border border-rose-200 bg-rose-50/50 p-4">
                <h3 className="flex items-center gap-2 text-sm font-semibold text-rose-900">
                  <XCircle className="h-4 w-4" />
                  {t('cancelPenalty')}
                </h3>
                <p className="mt-1 text-xs text-rose-800/80">{t('cancelHint')}</p>
                <div className="mt-3">
                  <Label htmlFor="cancel-reason">{t('cancelReason')}</Label>
                  <Textarea
                    id="cancel-reason"
                    value={cancelReason}
                    onChange={(event) => setCancelReason(event.target.value)}
                    placeholder={t('cancelReasonPlaceholder')}
                    disabled={cancelling}
                  />
                </div>
                {cancelError ? <p className="mt-2 text-xs font-medium text-rose-700">{cancelError}</p> : null}
                <div className="mt-3 flex justify-end">
                  <Button variant="danger" onClick={() => void onCancelPenalty()} disabled={cancelling}>
                    {cancelling ? <Spinner className="h-4 w-4" /> : <XCircle className="h-4 w-4" />}
                    {cancelling ? t('cancelling') : t('confirmCancel')}
                  </Button>
                </div>
              </div>
            ) : null}
          </div>
        ) : null}
      </Modal>
    </div>
  );
}

function Detail({ label, value, className = '' }: { label: string; value: string; className?: string }) {
  return (
    <div className={className}>
      <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-400">{label}</p>
      <p className="mt-1 break-words text-sm font-medium text-slate-800">{value}</p>
    </div>
  );
}
