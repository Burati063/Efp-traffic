import { clsx, type ClassValue } from 'clsx';
import { twMerge } from 'tailwind-merge';
import type { PenaltyStatus, UserRole, Language } from './types';

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs));
}

export function formatAmount(value: number | string | null | undefined): string {
  const num = Number(value ?? 0);
  if (!Number.isFinite(num)) return '0.00';
  return num.toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
}

export function formatNumber(value: number | string | null | undefined): string {
  const num = Number(value ?? 0);
  if (!Number.isFinite(num)) return '0';
  return num.toLocaleString('en-US');
}

export function formatDate(value?: string | null): string {
  if (!value) return '—';
  const dateOnly = /^\d{4}-\d{2}-\d{2}$/.test(value);
  const d = new Date(dateOnly ? `${value}T00:00:00Z` : value);
  if (Number.isNaN(d.getTime())) return value;
  return new Intl.DateTimeFormat('en-GB', {
    day: '2-digit',
    month: 'short',
    year: 'numeric',
    timeZone: dateOnly ? 'UTC' : 'Africa/Addis_Ababa',
  }).format(d);
}

export function formatDateTime(value?: string | null): string {
  if (!value) return '—';
  const d = new Date(value);
  if (Number.isNaN(d.getTime())) return value;
  return new Intl.DateTimeFormat('en-GB', {
    day: '2-digit',
    month: 'short',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
    hour12: false,
    timeZone: 'Africa/Addis_Ababa',
  }).format(d);
}

export function normalizeReference(value: string): string {
  return value.trim().toUpperCase().replace(/\s+/g, '');
}

export function todayIso(): string {
  return new Date().toISOString().slice(0, 10);
}

export function daysAgoIso(days: number): string {
  const d = new Date();
  d.setDate(d.getDate() - days);
  return d.toISOString().slice(0, 10);
}

export function nameFor(locale: string, en: string | null | undefined, am: string | null | undefined): string {
  return locale === 'am' ? (am || en || '—') : (en || am || '—');
}

export function statusLabelKey(status: PenaltyStatus): string {
  switch (status) {
    case 'ISSUED':
      return 'dashboard.statusIssued';
    case 'PAID':
      return 'dashboard.statusPaid';
    case 'PAID_PHYSICAL':
      return 'dashboard.statusPaidPhysical';
    default:
      return 'dashboard.statusCancelled';
  }
}

export function statusBadgeClass(status: PenaltyStatus | string): string {
  switch (status) {
    case 'PAID':
    case 'PAID_PHYSICAL':
    case 'SUCCESS':
    case 'sent':
    case 'simulated':
      return 'bg-emerald-50 text-emerald-700 ring-emerald-600/20';
    case 'ISSUED':
    case 'PENDING':
      return 'bg-amber-50 text-amber-800 ring-amber-600/20';
    case 'CANCELLED':
    case 'FAILED':
    case 'failed':
      return 'bg-rose-50 text-rose-700 ring-rose-600/20';
    default:
      return 'bg-slate-100 text-slate-700 ring-slate-500/20';
  }
}

export function roleLabelKey(role: UserRole): string {
  switch (role) {
    case 'officer':
      return 'users.officer';
    case 'office_staff':
      return 'users.officeStaff';
    case 'admin':
      return 'users.admin';
    default:
      return 'users.citizen';
  }
}

export function localeCode(locale: string): Language {
  return locale === 'am' ? 'am' : 'en';
}

export async function copyToClipboard(text: string): Promise<boolean> {
  try {
    await navigator.clipboard.writeText(text);
    return true;
  } catch {
    return false;
  }
}

// Known error codes returned by RPCs and Edge Functions, or Postgres messages.
const KNOWN_ERROR_CODES = [
  'NOT_AUTHORIZED',
  'UNAUTHENTICATED',
  'PENALTY_NOT_FOUND',
  'PENALTY_NOT_PAYABLE',
  'PENALTY_CANCELLED',
  'INVALID_PHONE',
  'LICENCE_REQUIRED',
  'NAME_REQUIRED',
  'INVALID_CATEGORY',
  'INVALID_OFFENCE',
  'AMOUNT_OUT_OF_RANGE',
  'RECEIPT_REQUIRED',
  'DUPLICATE_RECEIPT',
  'REASON_REQUIRED',
  'CANNOT_CANCEL_PAID',
  'INVALID_ROLE',
  'FULL_NAME_REQUIRED',
  'PASSWORD_MIN_8',
  'POLICE_ID_REQUIRED',
  'POLICE_ID_TAKEN',
  'VALID_EMAIL_REQUIRED',
  'EMAIL_TAKEN',
  'USER_CREATE_FAILED',
  'PROFILE_CREATE_FAILED',
  'USER_NOT_FOUND',
  'CANNOT_CHANGE_OWN_ROLE',
  'CANNOT_DEACTIVATE_SELF',
  'USER_UPDATE_FAILED',
  'PASSWORD_RESET_FAILED',
  'SMS_SEND_FAILED',
  'CHAPA_INIT_FAILED',
  'CHAPA_VERIFY_FAILED',
  'PAYMENT_NOT_FOUND',
  'PAYMENT_MISMATCH',
  'PAYMENT_SETTLE_FAILED',
];

export function errorKey(raw: unknown): string {
  const text = errorText(raw);
  for (const code of KNOWN_ERROR_CODES) {
    if (text.includes(code)) return code;
  }
  return 'generic';
}

export function errorText(raw: unknown): string {
  if (!raw) return '';
  if (typeof raw === 'string') return raw;
  if (raw instanceof Error) return raw.message;
  if (typeof raw === 'object') {
    const obj = raw as Record<string, unknown>;
    if (typeof obj.error === 'string') {
      return typeof obj.detail === 'string' ? `${obj.error}: ${obj.detail}` : obj.error;
    }
    if (typeof obj.message === 'string') return obj.message;
  }
  return String(raw);
}
