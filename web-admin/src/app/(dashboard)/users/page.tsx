'use client';

import { useCallback, useEffect, useMemo, useState } from 'react';
import { useTranslations } from 'next-intl';
import { KeyRound, Pencil, Plus, Power, RefreshCw, ShieldCheck, UserRound } from 'lucide-react';
import { supabase } from '@/lib/supabase';
import { useStaff } from '@/components/AppShell';
import type { Language, StaffProfile } from '@/lib/types';
import { errorKey, formatDate, roleLabelKey } from '@/lib/utils';
import {
  AccessDenied,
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

type StaffRole = 'officer' | 'office_staff' | 'admin';

interface UserForm {
  id?: string;
  role: StaffRole;
  full_name: string;
  phone: string;
  police_id: string;
  email: string;
  password: string;
  preferred_language: Language;
}

async function edgeErrorCode(error: unknown): Promise<string> {
  const context = (error as { context?: { json?: () => Promise<unknown> } } | null)?.context;
  if (context && typeof context.json === 'function') {
    try {
      const body = (await context.json()) as { error?: string; detail?: string };
      if (body?.error) return errorKey(body);
    } catch {
      // Ignore parse errors and fall back to the generic mapper.
    }
  }
  return errorKey(error);
}

export default function UsersPage() {
  const t = useTranslations('users');
  const tCommon = useTranslations('common');
  const tErrors = useTranslations('errors');
  const profile = useStaff();
  const isAdmin = profile.role === 'admin';

  const [users, setUsers] = useState<StaffProfile[]>([]);
  const [roleFilter, setRoleFilter] = useState<string>('all');
  const [loading, setLoading] = useState(true);
  const [loadError, setLoadError] = useState('');
  const [notice, setNotice] = useState('');
  const [actionError, setActionError] = useState('');

  const [form, setForm] = useState<UserForm | null>(null);
  const [saving, setSaving] = useState(false);
  const [formError, setFormError] = useState('');
  const [togglingId, setTogglingId] = useState<string | null>(null);

  const [resetUser, setResetUser] = useState<StaffProfile | null>(null);
  const [newPassword, setNewPassword] = useState('');
  const [resetting, setResetting] = useState(false);
  const [resetError, setResetError] = useState('');

  const load = useCallback(async () => {
    if (!isAdmin) return;
    setLoading(true);
    setLoadError('');
    const { data, error } = await supabase
      .from('profiles')
      .select('*')
      .in('role', ['officer', 'office_staff', 'admin'])
      .order('created_at', { ascending: false });
    if (error) {
      setLoadError(`${t('loadError')} ${tErrors(errorKey(error))}`);
    } else {
      setUsers((data ?? []) as StaffProfile[]);
    }
    setLoading(false);
  }, [isAdmin, t, tErrors]);

  useEffect(() => {
    void load();
  }, [load]);

  const filtered = useMemo(() => {
    return roleFilter === 'all' ? users : users.filter((user) => user.role === roleFilter);
  }, [users, roleFilter]);

  if (!isAdmin) {
    return (
      <div>
        <PageHeader title={t('title')} subtitle={t('subtitle')} />
        <AccessDenied message={t('adminOnly')} />
      </div>
    );
  }

  const openNew = () => {
    setFormError('');
    setForm({
      role: 'officer',
      full_name: '',
      phone: '',
      police_id: '',
      email: '',
      password: '',
      preferred_language: 'en',
    });
  };

  const openEdit = (user: StaffProfile) => {
    setFormError('');
    setForm({
      id: user.id,
      role: user.role as StaffRole,
      full_name: user.full_name,
      phone: user.phone ?? '',
      police_id: user.police_id ?? '',
      email: '',
      password: '',
      preferred_language: user.preferred_language,
    });
  };

  const saveUser = async () => {
    if (!form) return;
    setFormError('');
    if (form.full_name.trim().length < 2) {
      setFormError(tErrors('FULL_NAME_REQUIRED'));
      return;
    }
    if (form.role === 'officer' && !form.police_id.trim()) {
      setFormError(tErrors('POLICE_ID_REQUIRED'));
      return;
    }
    if (!form.id && form.password.length < 8) {
      setFormError(tErrors('PASSWORD_MIN_8'));
      return;
    }
    if (!form.id && form.role !== 'officer' && !form.email.trim()) {
      setFormError(tErrors('VALID_EMAIL_REQUIRED'));
      return;
    }
    setSaving(true);
    try {
      const body = form.id
        ? {
            action: 'update',
            id: form.id,
            role: form.role,
            full_name: form.full_name.trim(),
            phone: form.phone.trim(),
            police_id: form.role === 'officer' ? form.police_id.trim() : null,
            preferred_language: form.preferred_language,
          }
        : {
            action: 'create',
            role: form.role,
            full_name: form.full_name.trim(),
            phone: form.phone.trim(),
            police_id: form.role === 'officer' ? form.police_id.trim() : undefined,
            email: form.role === 'officer' ? undefined : form.email.trim(),
            password: form.password,
            preferred_language: form.preferred_language,
          };
      const { data, error } = await supabase.functions.invoke('admin-users', { body });
      if (error) {
        setFormError(`${form.id ? t('saveFailed') : t('saveFailed')} ${tErrors(await edgeErrorCode(error))}`);
        return;
      }
      const result = data as { user?: StaffProfile; login_email?: string };
      setForm(null);
      if (form.id) {
        setNotice(t('saved'));
      } else if (result?.login_email) {
        setNotice(t('createdOfficer', { email: result.login_email }));
      } else {
        setNotice(t('created'));
      }
      await load();
    } catch (err) {
      setFormError(`${t('saveFailed')} ${tErrors(await edgeErrorCode(err))}`);
    } finally {
      setSaving(false);
    }
  };

  const toggleActive = async (user: StaffProfile) => {
    const next = !user.is_active;
    if (!next && !window.confirm(t('deactivateConfirm'))) return;
    setActionError('');
    setNotice('');
    setTogglingId(user.id);
    const { error } = await supabase.functions.invoke('admin-users', {
      body: { action: 'set_active', id: user.id, is_active: next },
    });
    setTogglingId(null);
    if (error) {
      setActionError(`${t('actionFailed')} ${tErrors(await edgeErrorCode(error))}`);
      return;
    }
    setNotice(t('saved'));
    await load();
  };

  const submitReset = async () => {
    if (!resetUser) return;
    setResetError('');
    if (newPassword.length < 8) {
      setResetError(t('passwordMin'));
      return;
    }
    setResetting(true);
    const { error } = await supabase.functions.invoke('admin-users', {
      body: { action: 'reset_password', id: resetUser.id, password: newPassword },
    });
    setResetting(false);
    if (error) {
      setResetError(`${t('resetFailed')} ${tErrors(await edgeErrorCode(error))}`);
      return;
    }
    setResetUser(null);
    setNewPassword('');
    setNotice(t('resetSuccess'));
  };

  const roleOptions: StaffRole[] = ['officer', 'office_staff', 'admin'];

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
            <Button size="sm" onClick={openNew}>
              <Plus className="h-4 w-4" /> {t('addUser')}
            </Button>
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
      {actionError ? <Alert variant="error" className="mb-5">{actionError}</Alert> : null}
      {loadError ? <Alert variant="error" className="mb-5">{loadError}</Alert> : null}

      <div className="mb-5 grid gap-4 lg:grid-cols-2">
        <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-card">
          <div className="flex items-start gap-3">
            <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-navy-50 text-navy-700"><ShieldCheck className="h-5 w-5" /></div>
            <div>
              <h2 className="text-sm font-semibold text-navy-950">{t('officerLoginTitle')}</h2>
              <p className="mt-1 text-xs leading-relaxed text-slate-500">{t('officerLoginHint')}</p>
            </div>
          </div>
        </div>
        <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-card">
          <div className="flex items-start gap-3">
            <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-gold-50 text-gold-700"><UserRound className="h-5 w-5" /></div>
            <div>
              <h2 className="text-sm font-semibold text-navy-950">{t('staffLoginTitle')}</h2>
              <p className="mt-1 text-xs leading-relaxed text-slate-500">{t('staffLoginHint')}</p>
            </div>
          </div>
        </div>
      </div>

      <Card className="overflow-hidden">
        <div className="flex flex-col gap-3 border-b border-slate-200 px-5 py-4 sm:flex-row sm:items-center sm:justify-between">
          <p className="text-sm font-medium text-navy-950">{filtered.length} / {users.length}</p>
          <div className="flex items-center gap-2">
            <span className="text-xs font-medium text-slate-500">{t('filterRole')}</span>
            <Select value={roleFilter} onChange={(event) => setRoleFilter(event.target.value)} className="h-9 w-44">
              <option value="all">{t('allRoles')}</option>
              <option value="officer">{t('officer')}</option>
              <option value="office_staff">{t('officeStaff')}</option>
              <option value="admin">{t('admin')}</option>
            </Select>
          </div>
        </div>

        {loading && users.length === 0 ? (
          <LoadingBlock label={tCommon('loading')} />
        ) : filtered.length === 0 ? (
          <EmptyState title={t('noUsers')} />
        ) : (
          <div className="overflow-x-auto">
            <table className="min-w-full divide-y divide-slate-200">
              <thead className="bg-slate-50">
                <tr>
                  <th className={thClass}>{t('fullName')}</th>
                  <th className={thClass}>{t('role')}</th>
                  <th className={thClass}>{t('phone')}</th>
                  <th className={thClass}>{t('policeId')}</th>
                  <th className={thClass}>{t('preferredLanguage')}</th>
                  <th className={thClass}>{t('status')}</th>
                  <th className={`${thClass} text-right`}>{tCommon('actions')}</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {filtered.map((user) => {
                  const isSelf = user.id === profile.id;
                  return (
                    <tr key={user.id} className="hover:bg-slate-50/70">
                      <td className={tdClass}>
                        <div className="flex items-center gap-2.5">
                          <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-navy-900 text-xs font-bold text-white">
                            {user.full_name.split(/\s+/).slice(0, 2).map((part) => part[0]?.toUpperCase() ?? '').join('') || 'EF'}
                          </div>
                          <div>
                            <p className="font-medium text-navy-950">
                              {user.full_name}
                              {isSelf ? <span className="ml-2 rounded-full bg-gold-100 px-2 py-0.5 text-[10px] font-semibold text-gold-800">{t('selfBadge')}</span> : null}
                            </p>
                            <p className="text-xs text-slate-400">{formatDate(user.created_at)}</p>
                          </div>
                        </div>
                      </td>
                      <td className={tdClass}>
                        <Badge variant={user.role === 'admin' ? 'navy' : user.role === 'officer' ? 'gold' : 'info'}>
                          {t(roleLabelKey(user.role).split('.')[1])}
                        </Badge>
                      </td>
                      <td className={tdClass}>{user.phone || '—'}</td>
                      <td className={`${tdClass} font-mono text-xs`}>{user.police_id || '—'}</td>
                      <td className={tdClass}>{user.preferred_language === 'am' ? tCommon('amharic') : tCommon('english')}</td>
                      <td className={tdClass}>
                        <Badge variant={user.is_active ? 'success' : 'danger'}>
                          {user.is_active ? tCommon('active') : tCommon('inactive')}
                        </Badge>
                      </td>
                      <td className={`${tdClass} text-right`}>
                        <div className="inline-flex items-center gap-1.5">
                          <Button variant="secondary" size="sm" onClick={() => openEdit(user)}>
                            <Pencil className="h-3.5 w-3.5" /> {tCommon('edit')}
                          </Button>
                          <Button
                            variant="ghost"
                            size="icon"
                            onClick={() => { setResetUser(user); setNewPassword(''); setResetError(''); }}
                            title={t('resetPassword')}
                            aria-label={t('resetPassword')}
                          >
                            <KeyRound className="h-4 w-4" />
                          </Button>
                          <Button
                            variant="ghost"
                            size="sm"
                            onClick={() => void toggleActive(user)}
                            disabled={isSelf || togglingId === user.id}
                            className={user.is_active ? 'text-rose-600 hover:bg-rose-50' : 'text-emerald-700 hover:bg-emerald-50'}
                          >
                            {togglingId === user.id ? <Spinner className="h-4 w-4" /> : <Power className="h-3.5 w-3.5" />}
                            {user.is_active ? t('deactivate') : t('activate')}
                          </Button>
                        </div>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        )}
      </Card>

      {/* Create / edit modal */}
      <Modal
        open={form !== null}
        onClose={() => { if (!saving) setForm(null); }}
        title={form?.id ? t('editUser') : t('addUser')}
        size="lg"
        footer={
          <>
            <Button variant="secondary" onClick={() => setForm(null)} disabled={saving}>{tCommon('cancel')}</Button>
            <Button onClick={() => void saveUser()} disabled={saving}>
              {saving ? <Spinner className="h-4 w-4" /> : null}
              {saving ? tCommon('saving') : form?.id ? t('updateUser') : t('createUser')}
            </Button>
          </>
        }
      >
        {form ? (
          <div className="space-y-4">
            {formError ? <Alert variant="error">{formError}</Alert> : null}
            <div className="grid gap-4 sm:grid-cols-2">
              <Field label={t('role')}>
                <Select value={form.role} onChange={(e) => setForm({ ...form, role: e.target.value as StaffRole })}>
                  {roleOptions.map((role) => (
                    <option key={role} value={role}>{t(role === 'officer' ? 'officer' : role === 'office_staff' ? 'officeStaff' : 'admin')}</option>
                  ))}
                </Select>
              </Field>
              <Field label={t('preferredLanguage')}>
                <Select value={form.preferred_language} onChange={(e) => setForm({ ...form, preferred_language: e.target.value as Language })}>
                  <option value="en">{tCommon('english')}</option>
                  <option value="am">{tCommon('amharic')}</option>
                </Select>
              </Field>
            </div>

            <div className="grid gap-4 sm:grid-cols-2">
              <Field label={t('fullName')}>
                <Input value={form.full_name} onChange={(e) => setForm({ ...form, full_name: e.target.value })} />
              </Field>
              <Field label={t('phone')}>
                <Input value={form.phone} onChange={(e) => setForm({ ...form, phone: e.target.value })} placeholder="0911234567" inputMode="tel" />
              </Field>
            </div>

            {form.role === 'officer' ? (
              <Field label={t('policeId')} hint={t('policeIdHint')}>
                <Input value={form.police_id} onChange={(e) => setForm({ ...form, police_id: e.target.value.toUpperCase() })} placeholder="FP-001" className="font-mono uppercase" />
              </Field>
            ) : (
              <>
                {!form.id ? (
                  <div className="grid gap-4 sm:grid-cols-2">
                    <Field label={t('email')} hint={t('emailHint')}>
                      <Input type="email" value={form.email} onChange={(e) => setForm({ ...form, email: e.target.value })} placeholder="staff@efp.gov.et" />
                    </Field>
                    <Field label={t('password')} hint={t('passwordHint')}>
                      <Input type="text" value={form.password} onChange={(e) => setForm({ ...form, password: e.target.value })} autoComplete="new-password" />
                    </Field>
                  </div>
                ) : (
                  <p className="rounded-lg border border-slate-200 bg-slate-50 px-3.5 py-2.5 text-xs text-slate-500">{t('emailHint')}</p>
                )}
              </>
            )}

            {form.role === 'officer' && !form.id ? (
              <Field label={t('password')} hint={t('passwordHint')}>
                <Input type="text" value={form.password} onChange={(e) => setForm({ ...form, password: e.target.value })} autoComplete="new-password" />
              </Field>
            ) : null}

            {form.id ? (
              <div className="rounded-lg border border-slate-200 bg-slate-50 px-3.5 py-3 text-xs text-slate-500">
                {t('passwordHint')}
              </div>
            ) : null}
          </div>
        ) : null}
      </Modal>

      {/* Reset password modal */}
      <Modal
        open={resetUser !== null}
        onClose={() => { if (!resetting) setResetUser(null); }}
        title={t('resetPassword')}
        size="sm"
        footer={
          <>
            <Button variant="secondary" onClick={() => setResetUser(null)} disabled={resetting}>{tCommon('cancel')}</Button>
            <Button onClick={() => void submitReset()} disabled={resetting}>
              {resetting ? <Spinner className="h-4 w-4" /> : null}
              {resetting ? tCommon('saving') : t('reset')}
            </Button>
          </>
        }
      >
        {resetUser ? (
          <div className="space-y-4">
            <p className="text-sm text-slate-600">{resetUser.full_name}</p>
            {resetError ? <Alert variant="error">{resetError}</Alert> : null}
            <Field label={t('newPassword')} hint={t('passwordMin')}>
              <Input type="text" value={newPassword} onChange={(e) => setNewPassword(e.target.value)} autoComplete="new-password" />
            </Field>
          </div>
        ) : null}
      </Modal>
    </div>
  );
}
