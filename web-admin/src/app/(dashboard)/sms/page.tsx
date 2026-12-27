'use client';

import { useCallback, useEffect, useMemo, useState } from 'react';
import { useTranslations } from 'next-intl';
import { MessageSquareText, RefreshCw, Search, Send } from 'lucide-react';
import { isSmsSimulation, supabase } from '@/lib/supabase';
import type { SmsLog } from '@/lib/types';
import { errorKey, formatDateTime } from '@/lib/utils';
import {
  Alert,
  Badge,
  Button,
  Card,
  EmptyState,
  Input,
  LoadingBlock,
  PageHeader,
  Select,
  Spinner,
  tdClass,
  thClass,
} from '@/components/ui';

async function edgeErrorCode(error: unknown): Promise<string> {
  const context = (error as { context?: { json?: () => Promise<unknown> } } | null)?.context;
  if (context && typeof context.json === 'function') {
    try {
      const body = (await context.json()) as { error?: string; detail?: string };
      if (body?.error) return errorKey(body);
    } catch {
      // fall through
    }
  }
  return errorKey(error);
}

export default function SmsPage() {
  const t = useTranslations('sms');
  const tCommon = useTranslations('common');
  const tErrors = useTranslations('errors');

  const [logs, setLogs] = useState<SmsLog[]>([]);
  const [statusFilter, setStatusFilter] = useState('all');
  const [search, setSearch] = useState('');
  const [tick, setTick] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');
  const [actionError, setActionError] = useState('');
  const [resendingId, setResendingId] = useState<string | null>(null);

  const load = useCallback(async () => {
    setLoading(true);
    setError('');
    let query = supabase
      .from('sms_logs')
      .select('*, penalty:penalties!sms_logs_penalty_id_fkey(reference_number)')
      .order('created_at', { ascending: false })
      .limit(250);
    if (statusFilter !== 'all') query = query.eq('status', statusFilter);
    const { data, error: queryError } = await query;
    if (queryError) {
      setError(`${t('loadError')} ${tErrors(errorKey(queryError))}`);
    } else {
      setLogs((data ?? []) as unknown as SmsLog[]);
    }
    setLoading(false);
  }, [statusFilter, t, tErrors]);

  useEffect(() => {
    void load();
  }, [load, tick]);

  const filteredLogs = useMemo(() => {
    const term = search.trim().toLowerCase();
    if (!term) return logs;
    return logs.filter(
      (log) =>
        log.phone.toLowerCase().includes(term) ||
        log.message.toLowerCase().includes(term) ||
        (log.penalty?.reference_number ?? '').toLowerCase().includes(term),
    );
  }, [logs, search]);

  const resend = async (log: SmsLog) => {
    if (!log.penalty_id) return;
    if (!window.confirm(t('resendConfirm', { phone: log.phone }))) return;
    setNotice('');
    setActionError('');
    setResendingId(log.id);
    const { data, error: invokeError } = await supabase.functions.invoke('send-sms', {
      body: { penalty_id: log.penalty_id },
    });
    setResendingId(null);
    if (invokeError) {
      setActionError(`${t('resendFailed')} ${tErrors(await edgeErrorCode(invokeError))}`);
      return;
    }
    const result = data as { simulated?: boolean };
    setNotice(result?.simulated ? t('resendSimulated') : t('resendSuccess'));
    setTick((value) => value + 1);
  };

  const statusVariant = (status: string): 'success' | 'warning' | 'danger' | 'default' => {
    if (status === 'sent') return 'success';
    if (status === 'simulated') return 'warning';
    if (status === 'failed') return 'danger';
    return 'default';
  };

  const statusLabel = (status: string) => {
    if (status === 'sent') return t('statusSent');
    if (status === 'simulated') return t('statusSimulated');
    if (status === 'failed') return t('statusFailed');
    return status;
  };

  return (
    <div>
      <PageHeader
        title={t('title')}
        subtitle={t('subtitle')}
        actions={
          <Button variant="secondary" size="sm" onClick={() => setTick((value) => value + 1)} disabled={loading}>
            {loading ? <Spinner className="h-4 w-4" /> : <RefreshCw className="h-4 w-4" />}
            {t('refresh')}
          </Button>
        }
      />

      <div className={`mb-5 rounded-xl border p-4 ${isSmsSimulation ? 'border-amber-200 bg-amber-50' : 'border-emerald-200 bg-emerald-50'}`}>
        <div className="flex items-start gap-3">
          <div className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-xl ${isSmsSimulation ? 'bg-amber-100 text-amber-700' : 'bg-emerald-100 text-emerald-700'}`}>
            <MessageSquareText className="h-5 w-5" />
          </div>
          <div>
            <h2 className={`text-sm font-semibold ${isSmsSimulation ? 'text-amber-950' : 'text-emerald-950'}`}>
              {isSmsSimulation ? t('modeSimulation') : t('modeLive')}
            </h2>
            <p className={`mt-1 text-xs leading-relaxed ${isSmsSimulation ? 'text-amber-800' : 'text-emerald-800'}`}>
              {isSmsSimulation ? t('modeSimulationHint') : t('modeLiveHint')}
            </p>
          </div>
        </div>
      </div>

      {notice ? (
        <Alert variant="success" className="mb-5">
          <div className="flex items-center justify-between gap-3">
            <span>{notice}</span>
            <button type="button" onClick={() => setNotice('')} className="text-xs font-semibold underline">{tCommon('close')}</button>
          </div>
        </Alert>
      ) : null}
      {actionError ? <Alert variant="error" className="mb-5">{actionError}</Alert> : null}
      {error ? <Alert variant="error" className="mb-5">{error}</Alert> : null}

      <Card className="overflow-hidden">
        <div className="flex flex-col gap-3 border-b border-slate-200 px-5 py-4 sm:flex-row sm:items-center">
          <div className="relative flex-1">
            <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
            <Input
              value={search}
              onChange={(event) => setSearch(event.target.value)}
              placeholder={t('searchPlaceholder')}
              className="pl-9"
            />
          </div>
          <Select value={statusFilter} onChange={(event) => setStatusFilter(event.target.value)} className="sm:w-48">
            <option value="all">{t('allStatuses')}</option>
            <option value="simulated">{t('statusSimulated')}</option>
            <option value="sent">{t('statusSent')}</option>
            <option value="failed">{t('statusFailed')}</option>
          </Select>
        </div>

        {loading && logs.length === 0 ? (
          <LoadingBlock label={tCommon('loading')} />
        ) : filteredLogs.length === 0 ? (
          <EmptyState
            title={t('noLogs')}
            action={<div className="flex h-11 w-11 items-center justify-center rounded-full bg-slate-100 text-slate-400"><MessageSquareText className="h-5 w-5" /></div>}
          />
        ) : (
          <div className="overflow-x-auto">
            <table className="min-w-full divide-y divide-slate-200">
              <thead className="bg-slate-50">
                <tr>
                  <th className={thClass}>{t('sentAt')}</th>
                  <th className={thClass}>{t('phone')}</th>
                  <th className={thClass}>{t('penaltyRef')}</th>
                  <th className={thClass}>{t('message')}</th>
                  <th className={thClass}>{t('provider')}</th>
                  <th className={thClass}>{t('status')}</th>
                  <th className={`${thClass} text-right`}>{tCommon('actions')}</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {filteredLogs.map((log) => (
                  <tr key={log.id} className="align-top hover:bg-slate-50/70">
                    <td className={tdClass}>{formatDateTime(log.sent_at ?? log.created_at)}</td>
                    <td className={`${tdClass} font-mono text-xs font-semibold text-navy-900`}>{log.phone}</td>
                    <td className={`${tdClass} font-mono text-xs`}>{log.penalty?.reference_number ?? '—'}</td>
                    <td className={`${tdClass} max-w-[420px] whitespace-normal break-words text-xs leading-relaxed text-slate-600`}>
                      {log.message}
                      {log.error ? <p className="mt-1 text-rose-600">{log.error}</p> : null}
                    </td>
                    <td className={tdClass}>
                      <Badge variant={log.provider === 'simulation' ? 'gold' : 'navy'}>{log.provider}</Badge>
                    </td>
                    <td className={tdClass}>
                      <Badge variant={statusVariant(log.status)}>{statusLabel(log.status)}</Badge>
                    </td>
                    <td className={`${tdClass} text-right`}>
                      <Button
                        variant="secondary"
                        size="sm"
                        onClick={() => void resend(log)}
                        disabled={!log.penalty_id || resendingId === log.id}
                      >
                        {resendingId === log.id ? <Spinner className="h-3.5 w-3.5" /> : <Send className="h-3.5 w-3.5" />}
                        {t('resend')}
                      </Button>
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
