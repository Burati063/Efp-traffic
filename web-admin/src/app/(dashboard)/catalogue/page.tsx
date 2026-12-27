'use client';

import { useCallback, useEffect, useMemo, useState } from 'react';
import { useTranslations } from 'next-intl';
import { AlertTriangle, Pencil, Plus, RefreshCw, Search, Trash2 } from 'lucide-react';
import { supabase } from '@/lib/supabase';
import { useStaff } from '@/components/AppShell';
import { useAppLocale } from '@/i18n/LocaleProvider';
import type { AnnexBActionType, AnnexBRule, DriverType, PenaltyCategory, PenaltyOffence } from '@/lib/types';
import { errorKey, formatAmount, nameFor } from '@/lib/utils';
import {
  Alert,
  Badge,
  Button,
  Card,
  Checkbox,
  EmptyState,
  Field,
  Input,
  LoadingBlock,
  Modal,
  PageHeader,
  Select,
  Spinner,
  Textarea,
  tdClass,
  thClass,
} from '@/components/ui';

type Tab = 'categories' | 'offences' | 'rules';

interface CategoryForm {
  id?: string;
  category_number: string;
  name_en: string;
  name_am: string;
  default_amount: string;
  min_amount: string;
  max_amount: string;
  demerit_points: string;
  is_grave: boolean;
  is_active: boolean;
}

interface OffenceForm {
  id?: string;
  category_id: string;
  offence_code: string;
  name_en: string;
  name_am: string;
  default_amount: string;
  is_annex_b: boolean;
  is_active: boolean;
  sort_order: string;
}

interface RuleForm {
  id?: string;
  driver_type: DriverType;
  offence_scope: 'grave' | 'any';
  offence_count_threshold: string;
  action: AnnexBActionType;
  duration_months: string;
  description_en: string;
  description_am: string;
  is_active: boolean;
}

const ACTION_KEYS: Record<AnnexBActionType, string> = {
  suspend: 'actionSuspend',
  revoke: 'actionRevoke',
  reexamine_rules: 'actionReexamineRules',
  reexamine_practical: 'actionReexaminePractical',
  reexamine_obstacles: 'actionReexamineObstacles',
  cancel: 'actionCancel',
};

const ACTIONS: AnnexBActionType[] = ['suspend', 'revoke', 'reexamine_rules', 'reexamine_practical', 'reexamine_obstacles', 'cancel'];

export default function CataloguePage() {
  const t = useTranslations('catalogue');
  const tCommon = useTranslations('common');
  const tErrors = useTranslations('errors');
  const profile = useStaff();
  const { locale } = useAppLocale();
  const canEdit = profile.role === 'admin';

  const [categories, setCategories] = useState<PenaltyCategory[]>([]);
  const [offences, setOffences] = useState<PenaltyOffence[]>([]);
  const [rules, setRules] = useState<AnnexBRule[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');
  const [actionError, setActionError] = useState('');
  const [tab, setTab] = useState<Tab>('categories');

  // Filters
  const [offenceCategoryFilter, setOffenceCategoryFilter] = useState('all');
  const [offenceSearch, setOffenceSearch] = useState('');

  // Modal + forms
  const [categoryForm, setCategoryForm] = useState<CategoryForm | null>(null);
  const [offenceForm, setOffenceForm] = useState<OffenceForm | null>(null);
  const [ruleForm, setRuleForm] = useState<RuleForm | null>(null);
  const [saving, setSaving] = useState(false);
  const [formError, setFormError] = useState('');
  const [deletingId, setDeletingId] = useState<string | null>(null);

  const load = useCallback(async () => {
    setLoading(true);
    setError('');
    const [catRes, offRes, ruleRes] = await Promise.all([
      supabase.from('penalty_categories').select('*').order('category_number', { ascending: true }),
      supabase.from('penalty_offences').select('*'),
      supabase.from('annex_b_rules').select('*'),
    ]);
    if (catRes.error || offRes.error || ruleRes.error) {
      const err = catRes.error ?? offRes.error ?? ruleRes.error;
      setError(`${t('saveFailed')} ${tErrors(errorKey(err))}`);
    } else {
      setCategories((catRes.data ?? []) as PenaltyCategory[]);
      setOffences((offRes.data ?? []) as PenaltyOffence[]);
      setRules((ruleRes.data ?? []) as AnnexBRule[]);
    }
    setLoading(false);
  }, [t, tErrors]);

  useEffect(() => {
    void load();
  }, [load]);

  const categoryById = useMemo(() => {
    const map = new Map<string, PenaltyCategory>();
    categories.forEach((category) => map.set(category.id, category));
    return map;
  }, [categories]);

  const sortedOffences = useMemo(() => {
    return [...offences].sort((a, b) => {
      const ac = categoryById.get(a.category_id)?.category_number ?? 99;
      const bc = categoryById.get(b.category_id)?.category_number ?? 99;
      return ac - bc || a.sort_order - b.sort_order || a.offence_code.localeCompare(b.offence_code);
    });
  }, [offences, categoryById]);

  const filteredOffences = useMemo(() => {
    const term = offenceSearch.trim().toLowerCase();
    return sortedOffences.filter((offence) => {
      if (offenceCategoryFilter !== 'all' && offence.category_id !== offenceCategoryFilter) return false;
      if (!term) return true;
      return (
        offence.name_en.toLowerCase().includes(term) ||
        offence.name_am.includes(term) ||
        offence.offence_code.toLowerCase().includes(term)
      );
    });
  }, [sortedOffences, offenceCategoryFilter, offenceSearch]);

  const sortedRules = useMemo(() => {
    return [...rules].sort((a, b) => {
      const driverOrder = (value: DriverType) => (value === 'private' ? 0 : 1);
      const scopeOrder = (value: string) => (value === 'grave' ? 0 : 1);
      return (
        driverOrder(a.driver_type) - driverOrder(b.driver_type) ||
        scopeOrder(a.offence_scope) - scopeOrder(b.offence_scope) ||
        a.offence_count_threshold - b.offence_count_threshold
      );
    });
  }, [rules]);

  const invalidateFilters = () => {
    // Category lookups are kept in sync by useMemo; nothing else to refresh.
  };

  // -------------------------------------------------------------------------
  // Category handlers
  // -------------------------------------------------------------------------
  const openNewCategory = () => {
    const nextNumber = Math.min(6, (categories.reduce((max, c) => Math.max(max, c.category_number), 0) % 6) + 1);
    const highest = categories.find((c) => c.category_number === nextNumber);
    setFormError('');
    setCategoryForm({
      category_number: String(nextNumber),
      name_en: '',
      name_am: '',
      default_amount: highest ? String(highest.default_amount) : '100',
      min_amount: '0',
      max_amount: highest ? String(highest.max_amount) : '200',
      demerit_points: '0',
      is_grave: false,
      is_active: true,
    });
  };

  const openEditCategory = (category: PenaltyCategory) => {
    setFormError('');
    setCategoryForm({
      id: category.id,
      category_number: String(category.category_number),
      name_en: category.name_en,
      name_am: category.name_am,
      default_amount: String(category.default_amount),
      min_amount: String(category.min_amount),
      max_amount: String(category.max_amount),
      demerit_points: String(category.demerit_points),
      is_grave: category.is_grave,
      is_active: category.is_active,
    });
  };

  const saveCategory = async () => {
    if (!categoryForm) return;
    setFormError('');
    if (!categoryForm.name_en.trim() || !categoryForm.name_am.trim()) {
      setFormError(tErrors('NAME_REQUIRED'));
      return;
    }
    const categoryNumber = Number(categoryForm.category_number);
    const defaultAmount = Number(categoryForm.default_amount);
    const minAmount = Number(categoryForm.min_amount);
    const maxAmount = Number(categoryForm.max_amount);
    const demerit = Number(categoryForm.demerit_points);
    if (!Number.isInteger(categoryNumber) || categoryNumber < 1 || categoryNumber > 6) {
      setFormError(t('categoryNumber'));
      return;
    }
    if (
      ![defaultAmount, minAmount, maxAmount, demerit].every(Number.isFinite) ||
      minAmount < 0 ||
      maxAmount < 0 ||
      defaultAmount < 0 ||
      demerit < 0 ||
      minAmount > defaultAmount ||
      defaultAmount > maxAmount
    ) {
      setFormError(t('amountRangeHint'));
      return;
    }
    const payload = {
      category_number: categoryNumber,
      name_en: categoryForm.name_en.trim(),
      name_am: categoryForm.name_am.trim(),
      default_amount: defaultAmount,
      min_amount: minAmount,
      max_amount: maxAmount,
      demerit_points: Math.trunc(demerit),
      is_grave: categoryForm.is_grave,
      is_active: categoryForm.is_active,
    };
    setSaving(true);
    try {
      const result = categoryForm.id
        ? await supabase.from('penalty_categories').update(payload).eq('id', categoryForm.id)
        : await supabase.from('penalty_categories').insert(payload);
      if (result.error) throw result.error;
      setCategoryForm(null);
      setNotice(t('saved'));
      await load();
    } catch (err) {
      setFormError(`${t('saveFailed')} ${tErrors(errorKey(err))}`);
    } finally {
      setSaving(false);
    }
  };

  const deleteCategory = async (category: PenaltyCategory) => {
    if (!window.confirm(t('deleteConfirm'))) return;
    setActionError('');
    setDeletingId(category.id);
    const { error: deleteError } = await supabase.from('penalty_categories').delete().eq('id', category.id);
    setDeletingId(null);
    if (deleteError) {
      setActionError(t('deleteFailed'));
      return;
    }
    setNotice(t('deleted'));
    invalidateFilters();
    await load();
  };

  // -------------------------------------------------------------------------
  // Offence handlers
  // -------------------------------------------------------------------------
  const openNewOffence = () => {
    const category = categories.find((c) => c.id === offenceCategoryFilter) ?? categories[0];
    setFormError('');
    setOffenceForm({
      category_id: category?.id ?? '',
      offence_code: '',
      name_en: '',
      name_am: '',
      default_amount: category ? String(category.default_amount) : '100',
      is_annex_b: category?.is_grave ?? false,
      is_active: true,
      sort_order: String(
        offences.filter((o) => o.category_id === category?.id).reduce((max, o) => Math.max(max, o.sort_order), 0) + 1,
      ),
    });
  };

  const openEditOffence = (offence: PenaltyOffence) => {
    setFormError('');
    setOffenceForm({
      id: offence.id,
      category_id: offence.category_id,
      offence_code: offence.offence_code,
      name_en: offence.name_en,
      name_am: offence.name_am,
      default_amount: String(offence.default_amount),
      is_annex_b: offence.is_annex_b,
      is_active: offence.is_active,
      sort_order: String(offence.sort_order),
    });
  };

  const changeOffenceCategory = (categoryId: string) => {
    setOffenceForm((prev) => {
      if (!prev) return prev;
      const category = categories.find((c) => c.id === categoryId);
      return {
        ...prev,
        category_id: categoryId,
        default_amount: !prev.id && category ? String(category.default_amount) : prev.default_amount,
        is_annex_b: !prev.id && category ? category.is_grave : prev.is_annex_b,
      };
    });
  };

  const saveOffence = async () => {
    if (!offenceForm) return;
    setFormError('');
    if (!offenceForm.category_id) {
      setFormError(tErrors('INVALID_CATEGORY'));
      return;
    }
    if (!offenceForm.name_en.trim() || !offenceForm.name_am.trim()) {
      setFormError(tErrors('NAME_REQUIRED'));
      return;
    }
    if (!offenceForm.offence_code.trim()) {
      setFormError(t('offenceCode'));
      return;
    }
    const amount = Number(offenceForm.default_amount);
    const sortOrder = Number(offenceForm.sort_order);
    if (!Number.isFinite(amount) || amount < 0 || !Number.isFinite(sortOrder)) {
      setFormError(t('saveFailed'));
      return;
    }
    const payload = {
      category_id: offenceForm.category_id,
      offence_code: offenceForm.offence_code.trim().toUpperCase(),
      name_en: offenceForm.name_en.trim(),
      name_am: offenceForm.name_am.trim(),
      default_amount: amount,
      is_annex_b: offenceForm.is_annex_b,
      is_active: offenceForm.is_active,
      sort_order: Math.trunc(sortOrder),
    };
    setSaving(true);
    try {
      const result = offenceForm.id
        ? await supabase.from('penalty_offences').update(payload).eq('id', offenceForm.id)
        : await supabase.from('penalty_offences').insert(payload);
      if (result.error) throw result.error;
      setOffenceForm(null);
      setNotice(t('saved'));
      await load();
    } catch (err) {
      setFormError(`${t('saveFailed')} ${tErrors(errorKey(err))}`);
    } finally {
      setSaving(false);
    }
  };

  const deleteOffence = async (offence: PenaltyOffence) => {
    if (!window.confirm(t('deleteConfirm'))) return;
    setActionError('');
    setDeletingId(offence.id);
    const { error: deleteError } = await supabase.from('penalty_offences').delete().eq('id', offence.id);
    setDeletingId(null);
    if (deleteError) {
      setActionError(t('deleteFailed'));
      return;
    }
    setNotice(t('deleted'));
    await load();
  };

  // -------------------------------------------------------------------------
  // Annex B rule handlers
  // -------------------------------------------------------------------------
  const openNewRule = () => {
    setFormError('');
    setRuleForm({
      driver_type: 'private',
      offence_scope: 'grave',
      offence_count_threshold: '3',
      action: 'suspend',
      duration_months: '3',
      description_en: '',
      description_am: '',
      is_active: true,
    });
  };

  const openEditRule = (rule: AnnexBRule) => {
    setFormError('');
    setRuleForm({
      id: rule.id,
      driver_type: rule.driver_type,
      offence_scope: rule.offence_scope,
      offence_count_threshold: String(rule.offence_count_threshold),
      action: rule.action,
      duration_months: String(rule.duration_months),
      description_en: rule.description_en,
      description_am: rule.description_am,
      is_active: rule.is_active,
    });
  };

  const saveRule = async () => {
    if (!ruleForm) return;
    setFormError('');
    const threshold = Number(ruleForm.offence_count_threshold);
    const duration = Number(ruleForm.duration_months);
    if (!Number.isInteger(threshold) || threshold < 1) {
      setFormError(t('threshold'));
      return;
    }
    if (!Number.isInteger(duration) || duration < 0) {
      setFormError(t('durationHint'));
      return;
    }
    if (!ruleForm.description_en.trim() || !ruleForm.description_am.trim()) {
      setFormError(t('saveFailed'));
      return;
    }
    const payload = {
      driver_type: ruleForm.driver_type,
      offence_scope: ruleForm.offence_scope,
      offence_count_threshold: threshold,
      action: ruleForm.action,
      duration_months: duration,
      description_en: ruleForm.description_en.trim(),
      description_am: ruleForm.description_am.trim(),
      is_active: ruleForm.is_active,
    };
    setSaving(true);
    try {
      const result = ruleForm.id
        ? await supabase.from('annex_b_rules').update(payload).eq('id', ruleForm.id)
        : await supabase.from('annex_b_rules').insert(payload);
      if (result.error) throw result.error;
      setRuleForm(null);
      setNotice(t('saved'));
      await load();
    } catch (err) {
      setFormError(`${t('saveFailed')} ${tErrors(errorKey(err))}`);
    } finally {
      setSaving(false);
    }
  };

  const deleteRule = async (rule: AnnexBRule) => {
    if (!window.confirm(t('deleteConfirm'))) return;
    setActionError('');
    setDeletingId(rule.id);
    const { error: deleteError } = await supabase.from('annex_b_rules').delete().eq('id', rule.id);
    setDeletingId(null);
    if (deleteError) {
      setActionError(t('deleteFailed'));
      return;
    }
    setNotice(t('deleted'));
    await load();
  };

  const switchTab = (next: Tab) => {
    setTab(next);
    setNotice('');
    setActionError('');
  };

  const tabs: { id: Tab; label: string; count: number }[] = [
    { id: 'categories', label: t('tabsCategories'), count: categories.length },
    { id: 'offences', label: t('tabsOffences'), count: offences.length },
    { id: 'rules', label: t('tabsAnnexB'), count: rules.length },
  ];

  return (
    <div>
      <PageHeader
        title={t('title')}
        subtitle={t('subtitle')}
        actions={
          <Button variant="secondary" size="sm" onClick={() => void load()} disabled={loading}>
            {loading ? <Spinner className="h-4 w-4" /> : <RefreshCw className="h-4 w-4" />}
            {tCommon('refresh')}
          </Button>
        }
      />

      {!canEdit ? <Alert variant="info" className="mb-5">{t('readOnly')}</Alert> : null}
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

      <div className="mb-5 flex flex-col gap-3 rounded-xl border border-slate-200 bg-white p-2 shadow-card sm:flex-row sm:items-center sm:justify-between">
        <div className="flex flex-wrap gap-1" role="tablist">
          {tabs.map((item) => (
            <button
              key={item.id}
              type="button"
              role="tab"
              aria-selected={tab === item.id}
              onClick={() => switchTab(item.id)}
              className={`flex items-center gap-2 rounded-lg px-4 py-2.5 text-sm font-medium transition ${
                tab === item.id ? 'bg-navy-900 text-white shadow-sm' : 'text-slate-600 hover:bg-slate-100 hover:text-navy-900'
              }`}
            >
              {item.label}
              <span className={`rounded-full px-2 py-0.5 text-[11px] font-semibold ${tab === item.id ? 'bg-white/15 text-gold-200' : 'bg-slate-100 text-slate-500'}`}>
                {item.count}
              </span>
            </button>
          ))}
        </div>
        <div className="px-2 pb-1 sm:pb-0">
          {tab === 'categories' ? (
            <Button size="sm" onClick={openNewCategory} disabled={!canEdit}>
              <Plus className="h-4 w-4" /> {t('addCategory')}
            </Button>
          ) : null}
          {tab === 'offences' ? (
            <Button size="sm" onClick={openNewOffence} disabled={!canEdit || categories.length === 0}>
              <Plus className="h-4 w-4" /> {t('addOffence')}
            </Button>
          ) : null}
          {tab === 'rules' ? (
            <Button size="sm" onClick={openNewRule} disabled={!canEdit}>
              <Plus className="h-4 w-4" /> {t('addRule')}
            </Button>
          ) : null}
        </div>
      </div>

      {loading && categories.length === 0 ? (
        <Card><LoadingBlock label={tCommon('loading')} /></Card>
      ) : null}

      {/* Categories tab */}
      {!loading || categories.length > 0 ? (
        tab === 'categories' ? (
          <Card className="overflow-hidden">
            <div className="border-b border-slate-200 px-5 py-3">
              <p className="text-xs text-slate-500">{t('amountRangeHint')}</p>
            </div>
            <div className="overflow-x-auto">
              <table className="min-w-full divide-y divide-slate-200">
                <thead className="bg-slate-50">
                  <tr>
                    <th className={thClass}>{t('categoryNumber')}</th>
                    <th className={thClass}>{t('nameEn')} / {t('nameAm')}</th>
                    <th className={`${thClass} text-right`}>{t('defaultAmount')}</th>
                    <th className={`${thClass} text-right`}>{t('minAmount')} – {t('maxAmount')}</th>
                    <th className={thClass}>{t('graveCategory')}</th>
                    <th className={thClass}>{tCommon('status')}</th>
                    <th className={`${thClass} text-right`}>{tCommon('actions')}</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {categories.map((category) => (
                    <tr key={category.id} className="align-top hover:bg-slate-50/70">
                      <td className="px-3 py-3">
                        <span className="inline-flex h-8 w-8 items-center justify-center rounded-lg bg-navy-900 text-sm font-bold text-white">
                          {category.category_number}
                        </span>
                      </td>
                      <td className={`${tdClass} whitespace-normal`}>
                        <p className="font-medium text-navy-950">{category.name_en}</p>
                        <p className="text-xs text-slate-500">{category.name_am}</p>
                      </td>
                      <td className={`${tdClass} text-right font-semibold text-navy-950`}>{formatAmount(category.default_amount)}</td>
                      <td className={`${tdClass} text-right text-xs text-slate-500`}>
                        {formatAmount(category.min_amount)} – {formatAmount(category.max_amount)}
                      </td>
                      <td className={tdClass}>
                        <Badge variant={category.is_grave ? 'danger' : 'default'}>
                          {category.is_grave ? t('badgeGrave') : t('badgeStandard')}
                        </Badge>
                        {category.demerit_points > 0 ? <span className="ml-2 text-xs text-slate-500">−{category.demerit_points}</span> : null}
                      </td>
                      <td className={tdClass}>
                        <Badge variant={category.is_active ? 'success' : 'default'}>
                          {category.is_active ? t('statusActive') : t('statusInactive')}
                        </Badge>
                      </td>
                      <td className={`${tdClass} text-right`}>
                        <div className="inline-flex items-center gap-1.5">
                          <Button variant="secondary" size="sm" onClick={() => openEditCategory(category)} disabled={!canEdit}>
                            <Pencil className="h-3.5 w-3.5" /> {tCommon('edit')}
                          </Button>
                          <Button variant="ghost" size="icon" onClick={() => void deleteCategory(category)} disabled={!canEdit || deletingId === category.id} className="text-rose-600 hover:bg-rose-50">
                            {deletingId === category.id ? <Spinner className="h-4 w-4" /> : <Trash2 className="h-4 w-4" />}
                          </Button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </Card>
        ) : null
      ) : null}

      {/* Offences tab */}
      {!loading || offences.length > 0 ? (
        tab === 'offences' ? (
          <Card className="overflow-hidden">
            <div className="flex flex-col gap-3 border-b border-slate-200 px-5 py-4 md:flex-row md:items-end">
              <Field label={t('filterCategory')} className="md:w-72">
                <Select value={offenceCategoryFilter} onChange={(event) => setOffenceCategoryFilter(event.target.value)}>
                  <option value="all">{t('allCategories')}</option>
                  {categories.map((category) => (
                    <option key={category.id} value={category.id}>{category.category_number}. {nameFor(locale, category.name_en, category.name_am)}</option>
                  ))}
                </Select>
              </Field>
              <Field label={tCommon('search')} className="flex-1">
                <div className="relative">
                  <Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
                  <Input value={offenceSearch} onChange={(event) => setOffenceSearch(event.target.value)} placeholder={t('searchOffences')} className="pl-9" />
                </div>
              </Field>
              <p className="pb-2 text-xs text-slate-500">{filteredOffences.length} / {offences.length}</p>
            </div>
            {filteredOffences.length === 0 ? (
              <EmptyState title={t('noOffences')} />
            ) : (
              <div className="overflow-x-auto">
                <table className="min-w-full divide-y divide-slate-200">
                  <thead className="bg-slate-50">
                    <tr>
                      <th className={thClass}>{t('offenceCode')}</th>
                      <th className={thClass}>{t('nameEn')} / {t('nameAm')}</th>
                      <th className={thClass}>{t('category')}</th>
                      <th className={`${thClass} text-right`}>{t('defaultAmount')}</th>
                      <th className={thClass}>{t('scope')}</th>
                      <th className={thClass}>{tCommon('status')}</th>
                      <th className={`${thClass} text-right`}>{tCommon('actions')}</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100">
                    {filteredOffences.map((offence) => {
                      const category = categoryById.get(offence.category_id);
                      return (
                        <tr key={offence.id} className="align-top hover:bg-slate-50/70">
                          <td className={`${tdClass} font-mono text-xs font-semibold text-navy-900`}>{offence.offence_code}</td>
                          <td className={`${tdClass} max-w-[430px] whitespace-normal`}>
                            <p className="font-medium text-navy-950">{offence.name_en}</p>
                            <p className="mt-0.5 text-xs text-slate-500">{offence.name_am}</p>
                          </td>
                          <td className={tdClass}>
                            {category ? (
                              <>
                                <p className="text-sm text-slate-700">{nameFor(locale, category.name_en, category.name_am)}</p>
                                <p className="text-xs text-slate-500">{category.category_number}. {category.name_en}</p>
                              </>
                            ) : '—'}
                          </td>
                          <td className={`${tdClass} text-right font-semibold text-navy-950`}>{formatAmount(offence.default_amount)}</td>
                          <td className={tdClass}>
                            <Badge variant={offence.is_annex_b || category?.is_grave ? 'danger' : 'default'}>
                              {offence.is_annex_b || category?.is_grave ? t('badgeGrave') : t('badgeStandard')}
                            </Badge>
                          </td>
                          <td className={tdClass}>
                            <Badge variant={offence.is_active ? 'success' : 'default'}>
                              {offence.is_active ? t('statusActive') : t('statusInactive')}
                            </Badge>
                          </td>
                          <td className={`${tdClass} text-right`}>
                            <div className="inline-flex items-center gap-1.5">
                              <Button variant="secondary" size="sm" onClick={() => openEditOffence(offence)} disabled={!canEdit}>
                                <Pencil className="h-3.5 w-3.5" /> {tCommon('edit')}
                              </Button>
                              <Button variant="ghost" size="icon" onClick={() => void deleteOffence(offence)} disabled={!canEdit || deletingId === offence.id} className="text-rose-600 hover:bg-rose-50">
                                {deletingId === offence.id ? <Spinner className="h-4 w-4" /> : <Trash2 className="h-4 w-4" />}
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
        ) : null
      ) : null}

      {/* Annex B rules tab */}
      {!loading || rules.length > 0 ? (
        tab === 'rules' ? (
          <Card className="overflow-hidden">
            <div className="flex items-start gap-2.5 border-b border-slate-200 bg-amber-50/60 px-5 py-3.5 text-xs leading-relaxed text-amber-900">
              <AlertTriangle className="mt-0.5 h-4 w-4 shrink-0" />
              <span>{t('rulesHint')} {t('durationHint')}</span>
            </div>
            {sortedRules.length === 0 ? (
              <EmptyState title={t('noRules')} />
            ) : (
              <div className="overflow-x-auto">
                <table className="min-w-full divide-y divide-slate-200">
                  <thead className="bg-slate-50">
                    <tr>
                      <th className={thClass}>{t('driverType')}</th>
                      <th className={thClass}>{t('scope')}</th>
                      <th className={thClass}>{t('threshold')}</th>
                      <th className={thClass}>{t('actionLabel')}</th>
                      <th className={thClass}>{t('descriptionEn')} / {t('descriptionAm')}</th>
                      <th className={thClass}>{tCommon('status')}</th>
                      <th className={`${thClass} text-right`}>{tCommon('actions')}</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100">
                    {sortedRules.map((rule) => (
                      <tr key={rule.id} className="align-top hover:bg-slate-50/70">
                        <td className={`${tdClass} whitespace-normal`}>
                          <Badge variant={rule.driver_type === 'private' ? 'navy' : 'gold'}>
                            {rule.driver_type === 'private' ? t('privateDriver') : t('otherDriver')}
                          </Badge>
                        </td>
                        <td className={`${tdClass} whitespace-normal text-xs`}>
                          {rule.offence_scope === 'grave' ? t('scopeGrave') : t('scopeAny')}
                        </td>
                        <td className={tdClass}>
                          <span className="inline-flex h-7 min-w-7 items-center justify-center rounded-full bg-navy-900 px-2 text-xs font-bold text-white">
                            {rule.offence_count_threshold}
                          </span>
                        </td>
                        <td className={`${tdClass} whitespace-normal`}>
                          <p className="font-medium text-navy-950">{t(ACTION_KEYS[rule.action])}</p>
                          <p className="text-xs text-slate-500">
                            {rule.duration_months > 0 ? `${rule.duration_months} ${t('months')}` : '—'}
                          </p>
                        </td>
                        <td className={`${tdClass} max-w-[380px] whitespace-normal`}>
                          <p className="text-sm text-slate-700">{rule.description_en}</p>
                          <p className="mt-0.5 text-xs text-slate-500">{rule.description_am}</p>
                        </td>
                        <td className={tdClass}>
                          <Badge variant={rule.is_active ? 'success' : 'default'}>
                            {rule.is_active ? t('statusActive') : t('statusInactive')}
                          </Badge>
                        </td>
                        <td className={`${tdClass} text-right`}>
                          <div className="inline-flex items-center gap-1.5">
                            <Button variant="secondary" size="sm" onClick={() => openEditRule(rule)} disabled={!canEdit}>
                              <Pencil className="h-3.5 w-3.5" /> {tCommon('edit')}
                            </Button>
                            <Button variant="ghost" size="icon" onClick={() => void deleteRule(rule)} disabled={!canEdit || deletingId === rule.id} className="text-rose-600 hover:bg-rose-50">
                              {deletingId === rule.id ? <Spinner className="h-4 w-4" /> : <Trash2 className="h-4 w-4" />}
                            </Button>
                          </div>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </Card>
        ) : null
      ) : null}

      {/* Category modal */}
      <Modal
        open={categoryForm !== null}
        onClose={() => { if (!saving) setCategoryForm(null); }}
        title={categoryForm?.id ? t('editCategory') : t('addCategory')}
        footer={
          <>
            <Button variant="secondary" onClick={() => setCategoryForm(null)} disabled={saving}>{tCommon('cancel')}</Button>
            <Button onClick={() => void saveCategory()} disabled={saving}>
              {saving ? <Spinner className="h-4 w-4" /> : null}
              {saving ? tCommon('saving') : tCommon('save')}
            </Button>
          </>
        }
      >
        {categoryForm ? (
          <div className="space-y-4">
            {formError ? <Alert variant="error">{formError}</Alert> : null}
            <div className="grid gap-4 sm:grid-cols-3">
              <Field label={t('categoryNumber')}>
                <Input type="number" min={1} max={6} value={categoryForm.category_number} onChange={(e) => setCategoryForm({ ...categoryForm, category_number: e.target.value })} />
              </Field>
              <Field label={t('nameEn')}>
                <Input value={categoryForm.name_en} onChange={(e) => setCategoryForm({ ...categoryForm, name_en: e.target.value })} />
              </Field>
              <Field label={t('nameAm')}>
                <Input value={categoryForm.name_am} onChange={(e) => setCategoryForm({ ...categoryForm, name_am: e.target.value })} />
              </Field>
            </div>
            <div className="grid gap-4 sm:grid-cols-3">
              <Field label={t('minAmount')}>
                <Input type="number" min={0} step="0.01" value={categoryForm.min_amount} onChange={(e) => setCategoryForm({ ...categoryForm, min_amount: e.target.value })} />
              </Field>
              <Field label={t('defaultAmount')}>
                <Input type="number" min={0} step="0.01" value={categoryForm.default_amount} onChange={(e) => setCategoryForm({ ...categoryForm, default_amount: e.target.value })} />
              </Field>
              <Field label={t('maxAmount')}>
                <Input type="number" min={0} step="0.01" value={categoryForm.max_amount} onChange={(e) => setCategoryForm({ ...categoryForm, max_amount: e.target.value })} />
              </Field>
            </div>
            <p className="-mt-1 text-xs text-slate-500">{t('amountRangeHint')}</p>
            <div className="grid gap-4 sm:grid-cols-3">
              <Field label={t('demeritPoints')}>
                <Input type="number" min={0} step={1} value={categoryForm.demerit_points} onChange={(e) => setCategoryForm({ ...categoryForm, demerit_points: e.target.value })} />
              </Field>
              <div className="space-y-2 pt-6">
                <Checkbox label={t('graveCategory')} checked={categoryForm.is_grave} onChange={(e) => setCategoryForm({ ...categoryForm, is_grave: e.target.checked })} />
                <Checkbox label={tCommon('active')} checked={categoryForm.is_active} onChange={(e) => setCategoryForm({ ...categoryForm, is_active: e.target.checked })} />
              </div>
            </div>
            <div className="space-y-1 text-xs text-slate-500">
              <p>{t('graveHint')}</p>
              <p>{t('activeHint')}</p>
            </div>
          </div>
        ) : null}
      </Modal>

      {/* Offence modal */}
      <Modal
        open={offenceForm !== null}
        onClose={() => { if (!saving) setOffenceForm(null); }}
        title={offenceForm?.id ? t('editOffence') : t('addOffence')}
        size="lg"
        footer={
          <>
            <Button variant="secondary" onClick={() => setOffenceForm(null)} disabled={saving}>{tCommon('cancel')}</Button>
            <Button onClick={() => void saveOffence()} disabled={saving}>
              {saving ? <Spinner className="h-4 w-4" /> : null}
              {saving ? tCommon('saving') : tCommon('save')}
            </Button>
          </>
        }
      >
        {offenceForm ? (
          <div className="space-y-4">
            {formError ? <Alert variant="error">{formError}</Alert> : null}
            <div className="grid gap-4 sm:grid-cols-2">
              <Field label={t('category')}>
                <Select value={offenceForm.category_id} onChange={(e) => changeOffenceCategory(e.target.value)}>
                  {categories.map((category) => (
                    <option key={category.id} value={category.id}>
                      {category.category_number}. {category.name_en} / {category.name_am}
                    </option>
                  ))}
                </Select>
              </Field>
              <Field label={t('offenceCode')}>
                <Input value={offenceForm.offence_code} onChange={(e) => setOffenceForm({ ...offenceForm, offence_code: e.target.value.toUpperCase() })} placeholder="C1-01" className="font-mono uppercase" />
              </Field>
            </div>
            <div className="grid gap-4 sm:grid-cols-2">
              <Field label={t('nameEn')}>
                <Input value={offenceForm.name_en} onChange={(e) => setOffenceForm({ ...offenceForm, name_en: e.target.value })} />
              </Field>
              <Field label={t('nameAm')}>
                <Input value={offenceForm.name_am} onChange={(e) => setOffenceForm({ ...offenceForm, name_am: e.target.value })} />
              </Field>
            </div>
            <div className="grid gap-4 sm:grid-cols-2">
              <Field label={t('defaultAmount')}>
                <Input type="number" min={0} step="0.01" value={offenceForm.default_amount} onChange={(e) => setOffenceForm({ ...offenceForm, default_amount: e.target.value })} />
              </Field>
              <Field label={t('sortOrder')}>
                <Input type="number" step={1} value={offenceForm.sort_order} onChange={(e) => setOffenceForm({ ...offenceForm, sort_order: e.target.value })} />
              </Field>
            </div>
            <div className="space-y-2 rounded-lg border border-slate-200 bg-slate-50 px-4 py-3">
              <Checkbox label={t('annexBFlag')} checked={offenceForm.is_annex_b} onChange={(e) => setOffenceForm({ ...offenceForm, is_annex_b: e.target.checked })} />
              <p className="pl-6 text-xs text-slate-500">{t('annexBHint')}</p>
              <Checkbox label={tCommon('active')} checked={offenceForm.is_active} onChange={(e) => setOffenceForm({ ...offenceForm, is_active: e.target.checked })} />
            </div>
          </div>
        ) : null}
      </Modal>

      {/* Rule modal */}
      <Modal
        open={ruleForm !== null}
        onClose={() => { if (!saving) setRuleForm(null); }}
        title={ruleForm?.id ? t('editRule') : t('addRule')}
        size="lg"
        footer={
          <>
            <Button variant="secondary" onClick={() => setRuleForm(null)} disabled={saving}>{tCommon('cancel')}</Button>
            <Button onClick={() => void saveRule()} disabled={saving}>
              {saving ? <Spinner className="h-4 w-4" /> : null}
              {saving ? tCommon('saving') : tCommon('save')}
            </Button>
          </>
        }
      >
        {ruleForm ? (
          <div className="space-y-4">
            {formError ? <Alert variant="error">{formError}</Alert> : null}
            <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
              <Field label={t('driverType')}>
                <Select value={ruleForm.driver_type} onChange={(e) => setRuleForm({ ...ruleForm, driver_type: e.target.value as DriverType })}>
                  <option value="private">{t('privateDriver')}</option>
                  <option value="other">{t('otherDriver')}</option>
                </Select>
              </Field>
              <Field label={t('scope')}>
                <Select value={ruleForm.offence_scope} onChange={(e) => setRuleForm({ ...ruleForm, offence_scope: e.target.value as 'grave' | 'any' })}>
                  <option value="grave">{t('scopeGrave')}</option>
                  <option value="any">{t('scopeAny')}</option>
                </Select>
              </Field>
              <Field label={t('threshold')}>
                <Input type="number" min={1} step={1} value={ruleForm.offence_count_threshold} onChange={(e) => setRuleForm({ ...ruleForm, offence_count_threshold: e.target.value })} />
              </Field>
              <Field label={t('durationMonths')}>
                <Input type="number" min={0} step={1} value={ruleForm.duration_months} onChange={(e) => setRuleForm({ ...ruleForm, duration_months: e.target.value })} />
              </Field>
            </div>
            <Field label={t('actionLabel')}>
              <Select value={ruleForm.action} onChange={(e) => setRuleForm({ ...ruleForm, action: e.target.value as AnnexBActionType })}>
                {ACTIONS.map((action) => (
                  <option key={action} value={action}>{t(ACTION_KEYS[action])}</option>
                ))}
              </Select>
            </Field>
            <p className="-mt-1 text-xs text-slate-500">{t('durationHint')}</p>
            <div className="grid gap-4 sm:grid-cols-2">
              <Field label={t('descriptionEn')}>
                <Textarea rows={3} value={ruleForm.description_en} onChange={(e) => setRuleForm({ ...ruleForm, description_en: e.target.value })} />
              </Field>
              <Field label={t('descriptionAm')}>
                <Textarea rows={3} value={ruleForm.description_am} onChange={(e) => setRuleForm({ ...ruleForm, description_am: e.target.value })} />
              </Field>
            </div>
            <Checkbox label={tCommon('active')} checked={ruleForm.is_active} onChange={(e) => setRuleForm({ ...ruleForm, is_active: e.target.checked })} />
          </div>
        ) : null}
      </Modal>
    </div>
  );
}
