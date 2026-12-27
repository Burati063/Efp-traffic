'use client';

import { useCallback, useEffect, useMemo, useState, type FormEvent } from 'react';
import { useTranslations } from 'next-intl';
import { AlertTriangle, History, Pencil, Plus, RefreshCw, Search, Trash2, Users } from 'lucide-react';
import { supabase } from '@/lib/supabase';
import { useStaff } from '@/components/AppShell';
import { useAppLocale } from '@/i18n/LocaleProvider';
import type { AnnexBAction, Driver, DriverType, Language, PenaltyStatus } from '@/lib/types';
import { errorKey, formatAmount, formatDate, nameFor, statusBadgeClass } from '@/lib/utils';
import {
  Alert,
  Badge,
  Button,
  Card,
  EmptyState,
  Field,
  Input,
  LoadingBlock,
  Modal,
  PageHeader,
  Select,
  Spinner,
  tdClass,
  thClass,
} from '@/components/ui';

interface DriverForm {
  id?: string;
  licence_number: string;
  full_name: string;
  phone: string;
  licence_level: string;
  vehicle_type: DriverType;
  preferred_language: Language;
}

interface HistoryRow {
  id: string;
  reference_number: string;
  penalty_date: string;
  amount: number;
  status: PenaltyStatus;
  annex_b_actions: AnnexBAction[] | null;
  penalty_offences: { name_en: string; name_am: string; is_annex_b: boolean } | null;
  penalty_categories: { is_grave: boolean } | null;
}

export default function DriversPage() {
  const t = useTranslations('drivers');
  const tDash = useTranslations('dashboard');
  const tCatalogue = useTranslations('catalogue');
  const tCommon = useTranslations('common');
  const tErrors = useTranslations('errors');
  const profile = useStaff();
  const { locale } = useAppLocale();
  const canEdit = profile.role === 'admin';

  const [drivers, setDrivers] = useState<Driver[]>([]);
  const [search, setSearch] = useState('');
  const [tick, setTick] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');

  const [form, setForm] = useState<DriverForm | null>(null);
  const [saving, setSaving] = useState(false);
  const [formError, setFormError] = useState('');
  const [deletingId, setDeletingId] = useState<string | null>(null);

  const [historyDriver, setHistoryDriver] = useState<Driver | null>(null);
  const [history, setHistory] = useState<HistoryRow[]>([]);
  const [historyLoading, setHistoryLoading] = useState(false);
  const [historyError, setHistoryError] = useState('');

  useEffect(() => {
    const handle = setTimeout(() => setTick((value) => value + 1), 350);
    return () => clearTimeout(handle);
  }, [search]);

  const load = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      let query = supabase
        .from('drivers')
        .select('*')
        .order('full_name', { ascending: true })
        .limit(200);
      const term = search.trim().replace(/[,()%*]/g, ' ').trim();
      if (term) {
        query = query.or(`full_name.ilike.%${term}%,licence_number.ilike.%${term}%,phone.ilike.%${term}%`);
      }
      const { data, error: queryError } = await query;
      if (queryError) throw queryError;
      setDrivers((data ?? []) as Driver[]);
    } catch (err) {
      setError(`${t('loadError')} ${tErrors(errorKey(err))}`);
    } finally {
      setLoading(false);
    }
  }, [search, t, tErrors]);

  useEffect(() => {
    void load();
  }, [load, tick]);

  const openNew = () => {
    setFormError('');
    setForm({
      licence_number: '',
      full_name: '',
      phone: '',
      licence_level: '',
      vehicle_type: 'private',
      preferred_language: 'en',
    });
  };

  const openEdit = (driver: Driver) => {
    setFormError('');
    setForm({
      id: driver.id,
      licence_number: driver.licence_number,
      full_name: driver.full_name,
      phone: driver.phone,
      licence_level: driver.licence_level ?? '',
      vehicle_type: driver.vehicle_type,
      preferred_language: driver.preferred_language,
    });
  };

  const saveDriver = async () => {
    if (!form) return;
    setFormError('');
    if (!form.licence_number.trim()) {
      setFormError(tErrors('LICENCE_REQUIRED'));
      return;
    }
    if (!form.full_name.trim()) {
      setFormError(tErrors('NAME_REQUIRED'));
      return;
    }
    if (!form.phone.trim()) {
      setFormError(tErrors('INVALID_PHONE'));
      return;
    }
    const payload = {
      licence_number: form.licence_number.trim().toUpperCase(),
      full_name: form.full_name.trim(),
      phone: form.phone.trim(),
      licence_level: form.licence_level.trim() || null,
      vehicle_type: form.vehicle_type,
      preferred_language: form.preferred_language,
    };
    setSaving(true);
    try {
      const result = form.id
        ? await supabase.from('drivers').update(payload).eq('id', form.id)
        : await supabase.from('drivers').insert(payload);
      if (result.error) throw result.error;
      setForm(null);
      setNotice(t('saved'));
      await load();
    } catch (err) {
      setFormError(`${t('saveFailed')} ${tErrors(errorKey(err))}`);
    } finally {
      setSaving(false);
    }
  };

  const deleteDriver = async (driver: Driver) => {
    if (!window.confirm(t('deleteConfirm'))) return;
    setNotice('');
    setDeletingId(driver.id);
    const { error: deleteError } = await supabase.from('drivers').delete().eq('id', driver.id);
    setDeletingId(null);
    if (deleteError) {
      setError(t('deleteFailed'));
      return;
    }
    setNotice(t('saved'));
    await load();
  };

  const openHistory = async (driver: Driver) => {
    setHistoryDriver(driver);
    setHistory([]);
    setHistoryError('');
    setHistoryLoading(true);
    const { data, error: queryError } = await supabase
      .from('penalties')
      .select(
        'id, reference_number, penalty_date, amount, status, annex_b_actions, penalty_offences(name_en, name_am, is_annex_b), penalty_categories(is_grave)',
      )
      .eq('driver_id', driver.id)
      .order('penalty_date', { ascending: false })
      .order('created_at', { ascending: false })
      .limit(500);
    setHistoryLoading(false);
    if (queryError) {
      setHistoryError(`${t('loadError')} ${tErrors(errorKey(queryError))}`);
      return;
    }
    setHistory((data ?? []) as unknown as HistoryRow[]);
  };

  const stats = useMemo(() => {
    const active = history.filter((row) => row.status !== 'CANCELLED');
    const grave = active.filter((row) => row.penalty_offences?.is_annex_b || row.penalty_categories?.is_grave).length;
    const actionMap = new Map<string, AnnexBAction>();
    history.forEach((row) => {
      (row.annex_b_actions ?? []).forEach((action) => {
        actionMap.set(`${action.rule_id}-${action.threshold}`, action);
      });
    });
    return { total: active.length, grave, actions: Array.from(actionMap.values()) };
  }, [history]);

  const onSearch = (event: FormEvent) => {
    event.preventDefault();
    setTick((value) => value + 1);
  };

  return (
    <div>
      <PageHeader
        title={t('title')}
        subtitle={t('subtitle')}
        actions={
          <>
            <Button variant="secondary" size="sm" onClick={() => void load()} disabled={loading}>
              {loading ? <Spinner className="h-4 w-4" /> : <RefreshCw className="h-4 w-4" />}
              {tCommon('refresh')}
            </Button>
            {canEdit ? (
              <Button size="sm" onClick={openNew}>
                <Plus className="h-4 w-4" /> {t('addDriver')}
              </Button>
            ) : null}
          </>
        }
      />

      {notice ? (
        <Alert variant="success" className="mb-5">
          <div className="flex items-center justify-between gap-3">
            <span>{notice}</span>
            <button type="button" onClick={() => setNotice('')} className="text-xs font-semibold underline">{tCommon('close')}</button>
          </div>
        </Alert>
      ) : null}
      {error ? <Alert variant="error" className="mb-5">{error}</Alert> : null}

      <Card className="overflow-hidden">
        <form onSubmit={onSearch} className="flex flex-col gap-3 border-b border-slate-200 px-5 py-4 sm:flex-row sm:items-center">
          <div className="relative flex-1">
            <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
            <Input
              value={search}
              onChange={(event) => setSearch(event.target.value)}
              placeholder={t('searchPlaceholder')}
              className="pl-9"
            />
          </div>
          <p className="whitespace-nowrap text-xs text-slate-500">{t('resultCount', { count: drivers.length })}</p>
        </form>

        {loading && drivers.length === 0 ? (
          <LoadingBlock label={tCommon('loading')} />
        ) : drivers.length === 0 ? (
          <EmptyState
            title={t('noDrivers')}
            action={canEdit ? (
              <Button size="sm" variant="secondary" onClick={openNew}>
                <Plus className="h-4 w-4" /> {t('addDriver')}
              </Button>
            ) : undefined}
          />
        ) : (
          <div className="overflow-x-auto">
            <table className="min-w-full divide-y divide-slate-200">
              <thead className="bg-slate-50">
                <tr>
                  <th className={thClass}>{t('fullName')} / {t('licenceNumber')}</th>
                  <th className={thClass}>{t('phone')}</th>
                  <th className={thClass}>{t('licenceLevel')}</th>
                  <th className={thClass}>{t('vehicleType')}</th>
                  <th className={thClass}>{t('preferredLanguage')}</th>
                  <th className={`${thClass} text-right`}>{tCommon('actions')}</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {drivers.map((driver) => (
                  <tr key={driver.id} className="hover:bg-slate-50/70">
                    <td className={tdClass}>
                      <div className="flex items-center gap-3">
                        <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-navy-50 text-navy-700">
                          <Users className="h-4 w-4" />
                        </div>
                        <div>
                          <p className="font-medium text-navy-950">{driver.full_name}</p>
                          <p className="font-mono text-xs text-slate-500">{driver.licence_number}</p>
                        </div>
                      </div>
                    </td>
                    <td className={tdClass}>{driver.phone}</td>
                    <td className={`${tdClass} text-slate-600`}>{driver.licence_level || '—'}</td>
                    <td className={tdClass}>
                      <Badge variant={driver.vehicle_type === 'other' ? 'gold' : 'navy'}>
                        {driver.vehicle_type === 'other' ? tCatalogue('otherDriver') : tCatalogue('privateDriver')}
                      </Badge>
                    </td>
                    <td className={tdClass}>{driver.preferred_language === 'am' ? tCommon('amharic') : tCommon('english')}</td>
                    <td className={`${tdClass} text-right`}>
                      <div className="inline-flex items-center gap-1.5">
                        <Button variant="secondary" size="sm" onClick={() => void openHistory(driver)}>
                          <History className="h-3.5 w-3.5" /> {t('history')}
                        </Button>
                        {canEdit ? (
                          <>
                            <Button variant="ghost" size="icon" onClick={() => openEdit(driver)} aria-label={tCommon('edit')}>
                              <Pencil className="h-4 w-4" />
                            </Button>
                            <Button
                              variant="ghost"
                              size="icon"
                              onClick={() => void deleteDriver(driver)}
                              disabled={deletingId === driver.id}
                              className="text-rose-600 hover:bg-rose-50"
                              aria-label={tCommon('delete')}
                            >
                              {deletingId === driver.id ? <Spinner className="h-4 w-4" /> : <Trash2 className="h-4 w-4" />}
                            </Button>
                          </>
                        ) : null}
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </Card>

      {/* Driver form modal */}
      <Modal
        open={form !== null}
        onClose={() => { if (!saving) setForm(null); }}
        title={form?.id ? t('editDriver') : t('addDriver')}
        footer={
          <>
            <Button variant="secondary" onClick={() => setForm(null)} disabled={saving}>{tCommon('cancel')}</Button>
            <Button onClick={() => void saveDriver()} disabled={saving}>
              {saving ? <Spinner className="h-4 w-4" /> : null}
              {saving ? tCommon('saving') : tCommon('save')}
            </Button>
          </>
        }
      >
        {form ? (
          <div className="space-y-4">
            {formError ? <Alert variant="error">{formError}</Alert> : null}
            <div className="grid gap-4 sm:grid-cols-2">
              <Field label={t('licenceNumber')}>
                <Input value={form.licence_number} onChange={(e) => setForm({ ...form, licence_number: e.target.value.toUpperCase() })} className="font-mono uppercase" />
              </Field>
              <Field label={t('fullName')}>
                <Input value={form.full_name} onChange={(e) => setForm({ ...form, full_name: e.target.value })} />
              </Field>
            </div>
            <div className="grid gap-4 sm:grid-cols-2">
              <Field label={t('phone')} hint={t('phoneHint')}>
                <Input value={form.phone} onChange={(e) => setForm({ ...form, phone: e.target.value })} placeholder="0911234567" inputMode="tel" />
              </Field>
              <Field label={t('licenceLevel')}>
                <Input value={form.licence_level} onChange={(e) => setForm({ ...form, licence_level: e.target.value })} placeholder="Automobile - Level 3" />
              </Field>
            </div>
            <div className="grid gap-4 sm:grid-cols-2">
              <Field label={t('vehicleType')}>
                <Select value={form.vehicle_type} onChange={(e) => setForm({ ...form, vehicle_type: e.target.value as DriverType })}>
                  <option value="private">{tCatalogue('privateDriver')}</option>
                  <option value="other">{tCatalogue('otherDriver')}</option>
                </Select>
              </Field>
              <Field label={t('preferredLanguage')}>
                <Select value={form.preferred_language} onChange={(e) => setForm({ ...form, preferred_language: e.target.value as Language })}>
                  <option value="en">{tCommon('english')}</option>
                  <option value="am">{tCommon('amharic')}</option>
                </Select>
              </Field>
            </div>
          </div>
        ) : null}
      </Modal>

      {/* History modal */}
      <Modal
        open={historyDriver !== null}
        onClose={() => setHistoryDriver(null)}
        title={historyDriver ? t('historyFor', { name: historyDriver.full_name }) : ''}
        size="lg"
        footer={<Button variant="secondary" onClick={() => setHistoryDriver(null)}>{t('close')}</Button>}
      >
        {historyDriver ? (
          <div className="space-y-5">
            <div className="flex flex-wrap items-center gap-x-5 gap-y-2 rounded-xl border border-slate-200 bg-slate-50 px-4 py-3 text-sm">
              <span className="font-mono text-xs font-semibold text-navy-900">{historyDriver.licence_number}</span>
              <span className="text-slate-600">{historyDriver.phone}</span>
              <Badge variant={historyDriver.vehicle_type === 'other' ? 'gold' : 'navy'}>
                {historyDriver.vehicle_type === 'other' ? tCatalogue('otherDriver') : tCatalogue('privateDriver')}
              </Badge>
            </div>

            {historyError ? <Alert variant="error">{historyError}</Alert> : null}

            {historyLoading ? (
              <LoadingBlock label={tCommon('loading')} />
            ) : (
              <>
                <div className="grid gap-3 sm:grid-cols-3">
                  <div className="rounded-xl border border-slate-200 bg-white p-4">
                    <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-400">{t('totalOffences')}</p>
                    <p className="mt-1 text-2xl font-bold text-navy-950">{stats.total}</p>
                  </div>
                  <div className="rounded-xl border border-slate-200 bg-white p-4">
                    <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-400">{t('graveOffences')}</p>
                    <p className="mt-1 text-2xl font-bold text-rose-600">{stats.grave}</p>
                  </div>
                  <div className="rounded-xl border border-slate-200 bg-white p-4">
                    <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-400">{t('triggeredActions')}</p>
                    <p className="mt-1 text-2xl font-bold text-amber-600">{stats.actions.length}</p>
                  </div>
                </div>

                <div>
                  <h3 className="mb-2 text-sm font-semibold text-navy-950">{t('triggeredActions')}</h3>
                  {stats.actions.length === 0 ? (
                    <p className="rounded-xl border border-dashed border-slate-200 px-4 py-3 text-sm text-slate-500">{t('noActions')}</p>
                  ) : (
                    <div className="space-y-2">
                      {stats.actions
                        .sort((a, b) => a.threshold - b.threshold)
                        .map((action) => (
                          <div key={`${action.rule_id}-${action.threshold}`} className="flex items-start gap-3 rounded-xl border border-rose-200 bg-rose-50 px-4 py-3">
                            <AlertTriangle className="mt-0.5 h-4 w-4 shrink-0 text-rose-600" />
                            <div>
                              <p className="text-sm font-medium text-rose-900">{nameFor(locale, action.description_en, action.description_am)}</p>
                              <p className="mt-0.5 text-xs text-rose-700/80">
                                {action.scope === 'grave' ? tCatalogue('scopeGrave') : tCatalogue('scopeAny')} · #{action.threshold}
                                {action.duration_months > 0 ? ` · ${action.duration_months} ${tCatalogue('months')}` : ''}
                              </p>
                            </div>
                          </div>
                        ))}
                    </div>
                  )}
                </div>

                <div>
                  <h3 className="mb-2 text-sm font-semibold text-navy-950">{t('history')}</h3>
                  {history.length === 0 ? (
                    <p className="rounded-xl border border-dashed border-slate-200 px-4 py-5 text-center text-sm text-slate-500">{t('noHistory')}</p>
                  ) : (
                    <div className="overflow-x-auto rounded-xl border border-slate-200">
                      <table className="min-w-full divide-y divide-slate-200">
                        <thead className="bg-slate-50">
                          <tr>
                            <th className={thClass}>{t('reference')}</th>
                            <th className={thClass}>{t('date')}</th>
                            <th className={thClass}>{t('offence')}</th>
                            <th className={`${thClass} text-right`}>{t('amount')}</th>
                            <th className={thClass}>{t('status')}</th>
                            <th className={thClass}>{t('historicalActions')}</th>
                          </tr>
                        </thead>
                        <tbody className="divide-y divide-slate-100">
                          {history.map((row) => (
                            <tr key={row.id} className="align-top">
                              <td className={`${tdClass} font-mono text-xs font-semibold text-navy-900`}>{row.reference_number}</td>
                              <td className={tdClass}>{formatDate(row.penalty_date)}</td>
                              <td className={`${tdClass} max-w-[260px] whitespace-normal`}>
                                <p className="text-sm text-slate-700">{nameFor(locale, row.penalty_offences?.name_en, row.penalty_offences?.name_am)}</p>
                                {(row.penalty_offences?.is_annex_b || row.penalty_categories?.is_grave) ? (
                                  <Badge variant="danger" className="mt-1">{tCatalogue('badgeGrave')}</Badge>
                                ) : null}
                              </td>
                              <td className={`${tdClass} text-right font-semibold text-navy-950`}>{formatAmount(row.amount)}</td>
                              <td className={tdClass}>
                                <span className={`inline-flex rounded-full px-2.5 py-0.5 text-xs font-medium ring-1 ring-inset ${statusBadgeClass(row.status)}`}>
                                  {tDash(row.status === 'ISSUED' ? 'statusIssued' : row.status === 'PAID' ? 'statusPaid' : row.status === 'PAID_PHYSICAL' ? 'statusPaidPhysical' : 'statusCancelled')}
                                </span>
                              </td>
                              <td className={`${tdClass} max-w-[220px] whitespace-normal text-xs text-slate-600`}>
                                {(row.annex_b_actions ?? []).length > 0
                                  ? (row.annex_b_actions ?? []).map((action) => nameFor(locale, action.description_en, action.description_am)).join(' ')
                                  : '—'}
                              </td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    </div>
                  )}
                  <p className="mt-3 text-xs text-slate-500">{t('historyHint')}</p>
                </div>
              </>
            )}
          </div>
        ) : null}
      </Modal>
    </div>
  );
}
