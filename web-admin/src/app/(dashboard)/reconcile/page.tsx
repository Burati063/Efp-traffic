'use client';

import { useState, type FormEvent } from 'react';
import { useTranslations } from 'next-intl';
import { Banknote, CheckCircle2, CircleDollarSign, HandCoins, ReceiptText, Search, ShieldCheck } from 'lucide-react';
import { supabase } from '@/lib/supabase';
import { useAppLocale } from '@/i18n/LocaleProvider';
import type { LookupPenalty, PenaltyStatus } from '@/lib/types';
import { normalizeReference, errorKey, formatAmount, formatDate } from '@/lib/utils';
import { Alert, Badge, Button, Card, Field, Input, Label, PageHeader, Spinner } from '@/components/ui';
import { statusBadgeClass, statusLabelKey } from '@/lib/utils';

export default function ReconcilePage() {
  const t = useTranslations('reconcile');
  const tDash = useTranslations('dashboard');
  const tCommon = useTranslations('common');
  const tErrors = useTranslations('errors');
  const { locale } = useAppLocale();

  const [reference, setReference] = useState('');
  const [lookup, setLookup] = useState<LookupPenalty | null>(null);
  const [searching, setSearching] = useState(false);
  const [notFound, setNotFound] = useState(false);
  const [loadError, setLoadError] = useState('');
  const [receipt, setReceipt] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState('');
  const [success, setSuccess] = useState(false);
  const [successInfo, setSuccessInfo] = useState<{ reference: string; receipt: string; amount: number; driver: string } | null>(null);

  const onSearch = async (event: FormEvent) => {
    event.preventDefault();
    const ref = normalizeReference(reference);
    if (!ref) {
      setLoadError(t('errorRequired'));
      return;
    }
    setSearching(true);
    setLoadError('');
    setNotFound(false);
    setLookup(null);
    setReceipt('');
    setFormError('');
    setSuccess(false);
    const { data, error } = await supabase.rpc('lookup_penalty', { p_reference: ref });
    setSearching(false);
    if (error) {
      setLoadError(`${t('loadError')} ${tErrors(errorKey(error))}`);
      return;
    }
    const row = Array.isArray(data) ? (data[0] as LookupPenalty | undefined) : undefined;
    if (!row) {
      setNotFound(true);
      return;
    }
    setLookup(row);
  };

  const onConfirm = async () => {
    if (!lookup) return;
    const receiptNumber = receipt.trim();
    if (!receiptNumber) {
      setFormError(tErrors('RECEIPT_REQUIRED'));
      return;
    }
    setSubmitting(true);
    setFormError('');
    const { data, error } = await supabase.rpc('record_cash_payment', {
      p_reference: lookup.reference_number,
      p_receipt: receiptNumber,
    });
    setSubmitting(false);
    if (error) {
      setFormError(`${t('recordFailed')} ${tErrors(errorKey(error))}`);
      return;
    }
    const updated = (Array.isArray(data) ? data[0] : data) as { status?: PenaltyStatus; payment_ref?: string } | null;
    setSuccessInfo({
      reference: lookup.reference_number,
      receipt: updated?.payment_ref ?? receiptNumber,
      amount: lookup.amount,
      driver: lookup.full_name,
    });
    setLookup({ ...lookup, status: updated?.status ?? 'PAID_PHYSICAL', payment_method: 'CASH', payment_ref: updated?.payment_ref ?? receiptNumber });
    setSuccess(true);
  };

  const resetAll = () => {
    setReference('');
    setLookup(null);
    setNotFound(false);
    setLoadError('');
    setReceipt('');
    setFormError('');
    setSuccess(false);
    setSuccessInfo(null);
  };

  const notPayable = lookup && lookup.status !== 'ISSUED';

  return (
    <div>
      <PageHeader title={t('title')} subtitle={t('subtitle')} />

      <div className="grid gap-5 lg:grid-cols-[1.45fr_1fr]">
        <div className="space-y-5">
          <Card className="p-5">
            <form onSubmit={onSearch} className="flex flex-col gap-3 sm:flex-row sm:items-end">
              <Field label={t('referenceLabel')} htmlFor="reference" className="flex-1">
                <div className="relative">
                  <ReceiptText className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
                  <Input
                    id="reference"
                    value={reference}
                    onChange={(event) => setReference(event.target.value.toUpperCase())}
                    placeholder={t('referencePlaceholder')}
                    className="pl-9 font-mono uppercase tracking-wide"
                    autoComplete="off"
                    required
                  />
                </div>
              </Field>
              <Button type="submit" disabled={searching} className="h-10 sm:w-40">
                {searching ? <Spinner className="h-4 w-4" /> : <Search className="h-4 w-4" />}
                {searching ? t('searching') : t('search')}
              </Button>
            </form>
            <p className="mt-3 flex items-start gap-2 text-xs leading-relaxed text-slate-500">
              <ShieldCheck className="mt-0.5 h-4 w-4 shrink-0 text-navy-500" />
              {t('instructions')}
            </p>
            {loadError ? <Alert variant="error" className="mt-4">{loadError}</Alert> : null}
            {notFound ? <Alert variant="warning" className="mt-4">{t('notFound')}</Alert> : null}
          </Card>

          {lookup ? (
            <Card className="overflow-hidden">
              <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-200 bg-slate-50/70 px-5 py-4">
                <div>
                  <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-400">{t('reference')}</p>
                  <p className="mt-0.5 font-mono text-base font-semibold text-navy-950">{lookup.reference_number}</p>
                </div>
                <span className={`inline-flex rounded-full px-3 py-1 text-xs font-semibold ring-1 ring-inset ${statusBadgeClass(lookup.status)}`}>
                  {tDash(statusLabelKey(lookup.status))}
                </span>
              </div>

              <div className="grid gap-5 px-5 py-5 sm:grid-cols-3">
                <div className="sm:col-span-3">
                  <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-400">{t('amountDue')}</p>
                  <p className="mt-1 text-3xl font-bold tracking-tight text-navy-950">ETB {formatAmount(lookup.amount)}</p>
                </div>
                <div>
                  <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-400">{t('driver')}</p>
                  <p className="mt-1 text-sm font-medium text-slate-800">{lookup.full_name}</p>
                  <p className="text-xs text-slate-500">{lookup.licence_number}</p>
                </div>
                <div className="sm:col-span-2">
                  <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-400">{t('offence')}</p>
                  <p className="mt-1 text-sm font-medium text-slate-800">
                    {locale === 'am' ? lookup.offence_name_am || lookup.offence_name_en : lookup.offence_name_en || lookup.offence_name_am}
                  </p>
                  <p className="text-xs text-slate-500">
                    {locale === 'am' ? lookup.category_name_am || lookup.category_name_en : lookup.category_name_en || lookup.category_name_am}
                  </p>
                </div>
                <div>
                  <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-400">{t('penaltyDate')}</p>
                  <p className="mt-1 text-sm font-medium text-slate-800">{formatDate(lookup.penalty_date)}</p>
                </div>
                <div>
                  <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-400">{t('paymentStatus')}</p>
                  <div className="mt-1">
                    <Badge variant="gold">{t('cashBadge')}</Badge>
                  </div>
                </div>
              </div>

              {success && successInfo ? (
                <div className="border-t border-emerald-200 bg-emerald-50 px-5 py-6">
                  <div className="flex items-start gap-3">
                    <CheckCircle2 className="mt-0.5 h-6 w-6 shrink-0 text-emerald-600" />
                    <div className="min-w-0 flex-1">
                      <h3 className="text-base font-semibold text-emerald-950">{t('successTitle')}</h3>
                      <p className="mt-1 text-sm text-emerald-800">{t('successText')}</p>
                      <dl className="mt-4 grid gap-3 text-sm sm:grid-cols-3">
                        <div>
                          <dt className="text-[11px] font-semibold uppercase tracking-wide text-emerald-700/70">{t('reference')}</dt>
                          <dd className="mt-0.5 font-mono font-semibold text-emerald-950">{successInfo.reference}</dd>
                        </div>
                        <div>
                          <dt className="text-[11px] font-semibold uppercase tracking-wide text-emerald-700/70">{t('receipt')}</dt>
                          <dd className="mt-0.5 font-semibold text-emerald-950">{successInfo.receipt}</dd>
                        </div>
                        <div>
                          <dt className="text-[11px] font-semibold uppercase tracking-wide text-emerald-700/70">{t('amountDue')}</dt>
                          <dd className="mt-0.5 font-semibold text-emerald-950">ETB {formatAmount(successInfo.amount)}</dd>
                        </div>
                      </dl>
                      <Button className="mt-4" variant="primary" onClick={resetAll}>
                        <HandCoins className="h-4 w-4" />
                        {t('newSearch')}
                      </Button>
                    </div>
                  </div>
                </div>
              ) : notPayable ? (
                <div className="border-t border-slate-200 px-5 py-5">
                  <Alert variant={lookup.status === 'CANCELLED' ? 'error' : 'info'}>
                    {lookup.status === 'CANCELLED' ? t('cancelled') : t('alreadyPaid')}
                  </Alert>
                </div>
              ) : (
                <div className="border-t border-slate-200 bg-slate-50/50 px-5 py-5">
                  <h3 className="flex items-center gap-2 text-sm font-semibold text-navy-950">
                    <Banknote className="h-4 w-4 text-emerald-600" />
                    {t('cashBadge')}
                  </h3>
                  <div className="mt-3 flex flex-col gap-3 sm:flex-row sm:items-end">
                    <div className="flex-1">
                      <Label htmlFor="receipt">{t('receiptLabel')}</Label>
                      <Input
                        id="receipt"
                        value={receipt}
                        onChange={(event) => setReceipt(event.target.value)}
                        placeholder={t('receiptPlaceholder')}
                        disabled={submitting}
                        autoComplete="off"
                      />
                    </div>
                    <Button onClick={() => void onConfirm()} disabled={submitting} className="sm:w-56">
                      {submitting ? <Spinner className="h-4 w-4" /> : <CheckCircle2 className="h-4 w-4" />}
                      {submitting ? t('processing') : t('confirmPayment')}
                    </Button>
                  </div>
                  {formError ? <Alert variant="error" className="mt-3">{formError}</Alert> : null}
                </div>
              )}
            </Card>
          ) : null}
        </div>

        <aside className="space-y-5">
          <Card className="overflow-hidden">
            <div className="brand-gradient-soft border-b border-slate-200 px-5 py-5">
              <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-navy-900 text-gold-300 shadow-sm">
                <CircleDollarSign className="h-5 w-5" />
              </div>
              <h2 className="mt-3 text-base font-semibold text-navy-950">{t('summaryTitle')}</h2>
              <p className="mt-1 text-sm text-slate-600">{t('subtitle')}</p>
            </div>
            <ol className="space-y-4 px-5 py-5">
              {[t('summary1'), t('summary2'), t('summary3')].map((step, index) => (
                <li key={step} className="flex items-start gap-3 text-sm text-slate-600">
                  <span className="flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-navy-900 text-[11px] font-bold text-white">
                    {index + 1}
                  </span>
                  <span className="pt-0.5">{step}</span>
                </li>
              ))}
            </ol>
          </Card>

          <div className="relative overflow-hidden rounded-xl navy-gradient p-5 text-white shadow-card">
            <div className="absolute inset-y-0 left-0 w-1.5 brand-gradient" />
            <p className="text-xs font-semibold uppercase tracking-[0.18em] text-gold-300">{tCommon('etb')} · EFP</p>
            <p className="mt-2 text-sm leading-relaxed text-navy-100/85">{t('instructions')}</p>
            <div className="mt-4 flex gap-1.5">
              <span className="h-1.5 w-8 rounded-full bg-emerald-400" />
              <span className="h-1.5 w-8 rounded-full bg-gold-300" />
              <span className="h-1.5 w-8 rounded-full bg-red-500" />
            </div>
          </div>
        </aside>
      </div>
    </div>
  );
}
