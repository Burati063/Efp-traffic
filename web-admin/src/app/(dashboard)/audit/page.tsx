'use client';

import { useCallback, useEffect, useState } from 'react';
import { useTranslations } from 'next-intl';
import { Eye, RefreshCw, ScrollText } from 'lucide-react';
import { supabase } from '@/lib/supabase';
import { useStaff } from '@/components/AppShell';
import type { AuditLog } from '@/lib/types';
import { errorKey, formatDateTime } from '@/lib/utils';
import {
  AccessDenied,
  Alert,
  Badge,
  Button,
  Card,
  EmptyState,
  LoadingBlock,
  Modal,
  PageHeader,
  Select,
  Spinner,
  tdClass,
  thClass,
} from '@/components/ui';

const ENTITIES = ['penalties', 'payments', 'drivers', 'profiles', 'penalty_categories', 'penalty_offences', 'annex_b_rules'];

export default function AuditPage() {
  const t = useTranslations('audit');
  const tCommon = useTranslations('common');
  const tErrors = useTranslations('errors');
  const profile = useStaff();
  const isAdmin = profile.role === 'admin';

  const [logs, setLogs] = useState<AuditLog[]>([]);
  const [entityFilter, setEntityFilter] = useState('all');
  const [tick, setTick] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [selected, setSelected] = useState<AuditLog | null>(null);

  const load = useCallback(async () => {
    if (!isAdmin) return;
    setLoading(true);
    setError('');
    let query = supabase
      .from('audit_logs')
      .select('*, user:profiles!audit_logs_user_id_fkey(full_name, role)')
      .order('created_at', { ascending: false })
      .limit(250);
    if (entityFilter !== 'all') query = query.eq('entity', entityFilter);
    const { data, error: queryError } = await query;
    if (queryError) {
      setError(`${t('loadError')} ${tErrors(errorKey(queryError))}`);
    } else {
      setLogs((data ?? []) as unknown as AuditLog[]);
    }
    setLoading(false);
  }, [isAdmin, entityFilter, t, tErrors]);

  useEffect(() => {
    void load();
  }, [load, tick]);

  if (!isAdmin) {
    return (
      <div>
        <PageHeader title={t('title')} subtitle={t('subtitle')} />
        <AccessDenied message={t('adminOnly')} />
      </div>
    );
  }

  const actionLabel = (action: string) => {
    if (action === 'CREATE') return t('actionCreate');
    if (action === 'UPDATE') return t('actionUpdate');
    if (action === 'DELETE') return t('actionDelete');
    return action;
  };

  const actionVariant = (action: string): 'success' | 'info' | 'danger' | 'default' => {
    if (action === 'CREATE') return 'success';
    if (action === 'UPDATE') return 'info';
    if (action === 'DELETE') return 'danger';
    return 'default';
  };

  const entityLabel = (entity: string) => {
    if (ENTITIES.includes(entity)) {
      return t(`entity_${entity}` as 'entity_penalties');
    }
    return entity;
  };

  const pretty = (value: Record<string, unknown> | null) => {
    if (!value) return '—';
    return JSON.stringify(value, null, 2);
  };

  return (
    <div>
      <PageHeader
        title={t('title')}
        subtitle={t('subtitle')}
        actions={
          <Button variant="secondary" size="sm" onClick={() => setTick((value) => value + 1)} disabled={loading}>
            {loading ? <Spinner className="h-4 w-4" /> : <RefreshCw className="h-4 w-4" />}
            {tCommon('refresh')}
          </Button>
        }
      />

      {error ? <Alert variant="error" className="mb-5">{error}</Alert> : null}

      <Card className="overflow-hidden">
        <div className="flex flex-col gap-3 border-b border-slate-200 px-5 py-4 sm:flex-row sm:items-center sm:justify-between">
          <p className="text-xs text-slate-500">{t('showingLatest')}</p>
          <div className="flex items-center gap-2">
            <span className="text-xs font-medium text-slate-500">{t('filterEntity')}</span>
            <Select value={entityFilter} onChange={(event) => setEntityFilter(event.target.value)} className="h-9 w-56">
              <option value="all">{t('allEntities')}</option>
              {ENTITIES.map((entity) => (
                <option key={entity} value={entity}>{entityLabel(entity)}</option>
              ))}
            </Select>
          </div>
        </div>

        {loading && logs.length === 0 ? (
          <LoadingBlock label={tCommon('loading')} />
        ) : logs.length === 0 ? (
          <EmptyState
            title={t('noLogs')}
            action={<div className="flex h-11 w-11 items-center justify-center rounded-full bg-slate-100 text-slate-400"><ScrollText className="h-5 w-5" /></div>}
          />
        ) : (
          <div className="overflow-x-auto">
            <table className="min-w-full divide-y divide-slate-200">
              <thead className="bg-slate-50">
                <tr>
                  <th className={thClass}>{t('when')}</th>
                  <th className={thClass}>{t('user')}</th>
                  <th className={thClass}>{t('action')}</th>
                  <th className={thClass}>{t('entity')}</th>
                  <th className={thClass}>{t('entityId')}</th>
                  <th className={thClass}>{t('ipAddress')}</th>
                  <th className={`${thClass} text-right`}>{t('details')}</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {logs.map((log) => (
                  <tr key={log.id} className="hover:bg-slate-50/70">
                    <td className={tdClass}>{formatDateTime(log.created_at)}</td>
                    <td className={tdClass}>
                      <p className="font-medium text-navy-950">{log.user?.full_name ?? t('systemUser')}</p>
                      {log.user ? <p className="text-xs text-slate-500">{log.user.role}</p> : null}
                    </td>
                    <td className={tdClass}>
                      <Badge variant={actionVariant(log.action)}>{actionLabel(log.action)}</Badge>
                    </td>
                    <td className={tdClass}>{entityLabel(log.entity)}</td>
                    <td className={`${tdClass} max-w-[180px] truncate font-mono text-xs text-slate-500`} title={log.entity_id ?? ''}>
                      {log.entity_id ?? '—'}
                    </td>
                    <td className={`${tdClass} text-xs text-slate-500`}>{log.ip_address ?? '—'}</td>
                    <td className={`${tdClass} text-right`}>
                      <Button variant="secondary" size="sm" onClick={() => setSelected(log)}>
                        <Eye className="h-3.5 w-3.5" /> {t('details')}
                      </Button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </Card>

      <Modal
        open={selected !== null}
        onClose={() => setSelected(null)}
        title={selected ? `${actionLabel(selected.action)} · ${entityLabel(selected.entity)}` : ''}
        size="lg"
        footer={<Button variant="secondary" onClick={() => setSelected(null)}>{tCommon('close')}</Button>}
      >
        {selected ? (
          <div className="space-y-4">
            <div className="grid gap-x-6 gap-y-3 rounded-xl border border-slate-200 bg-slate-50 px-4 py-3 text-sm sm:grid-cols-2">
              <div>
                <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-400">{t('when')}</p>
                <p className="mt-0.5 text-slate-800">{formatDateTime(selected.created_at)}</p>
              </div>
              <div>
                <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-400">{t('user')}</p>
                <p className="mt-0.5 text-slate-800">{selected.user?.full_name ?? t('systemUser')}</p>
              </div>
              <div>
                <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-400">{t('entityId')}</p>
                <p className="mt-0.5 break-all font-mono text-xs text-slate-700">{selected.entity_id ?? '—'}</p>
              </div>
              <div>
                <p className="text-[11px] font-semibold uppercase tracking-wide text-slate-400">{t('ipAddress')}</p>
                <p className="mt-0.5 text-slate-800">{selected.ip_address ?? '—'}</p>
              </div>
            </div>
            <div className="grid gap-4 lg:grid-cols-2">
              <div>
                <h3 className="mb-1.5 text-sm font-semibold text-navy-950">{t('oldValue')}</h3>
                <pre className="max-h-80 overflow-auto rounded-xl border border-slate-200 bg-slate-950 p-3.5 text-[11px] leading-relaxed text-slate-100">{pretty(selected.old_value)}</pre>
              </div>
              <div>
                <h3 className="mb-1.5 text-sm font-semibold text-navy-950">{t('newValue')}</h3>
                <pre className="max-h-80 overflow-auto rounded-xl border border-slate-200 bg-slate-950 p-3.5 text-[11px] leading-relaxed text-slate-100">{pretty(selected.new_value)}</pre>
              </div>
            </div>
          </div>
        ) : null}
      </Modal>
    </div>
  );
}
