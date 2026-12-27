export type UserRole = 'officer' | 'office_staff' | 'admin' | 'citizen';
export type PenaltyStatus = 'ISSUED' | 'PAID' | 'PAID_PHYSICAL' | 'CANCELLED';
export type PaymentMethod = 'CHAPA' | 'CASH';
export type Language = 'en' | 'am';
export type DriverType = 'private' | 'other';
export type AnnexBScope = 'grave' | 'any';
export type AnnexBActionType =
  | 'suspend'
  | 'revoke'
  | 'reexamine_rules'
  | 'reexamine_practical'
  | 'reexamine_obstacles'
  | 'cancel';

export interface StaffProfile {
  id: string;
  role: UserRole;
  full_name: string;
  phone: string | null;
  police_id: string | null;
  preferred_language: Language;
  is_active: boolean;
  created_at: string;
  updated_at: string;
}

export interface Driver {
  id: string;
  licence_number: string;
  full_name: string;
  phone: string;
  licence_level: string | null;
  vehicle_type: DriverType;
  preferred_language: Language;
  created_by: string | null;
  created_at: string;
  updated_at: string;
}

export interface PenaltyCategory {
  id: string;
  category_number: number;
  name_en: string;
  name_am: string;
  default_amount: number;
  min_amount: number;
  max_amount: number;
  demerit_points: number;
  is_grave: boolean;
  is_active: boolean;
  created_at?: string;
  updated_at?: string;
}

export interface PenaltyOffence {
  id: string;
  category_id: string;
  offence_code: string;
  name_en: string;
  name_am: string;
  default_amount: number;
  is_annex_b: boolean;
  is_active: boolean;
  sort_order: number;
  created_at?: string;
  updated_at?: string;
}

export interface AnnexBRule {
  id: string;
  driver_type: DriverType;
  offence_scope: AnnexBScope;
  offence_count_threshold: number;
  action: AnnexBActionType;
  duration_months: number;
  description_en: string;
  description_am: string;
  is_active: boolean;
  created_at?: string;
  updated_at?: string;
}

export interface AnnexBAction {
  rule_id: string;
  scope: AnnexBScope;
  threshold: number;
  action: AnnexBActionType;
  duration_months: number;
  description_en: string;
  description_am: string;
}

export interface Penalty {
  id: string;
  reference_number: string;
  driver_id: string;
  officer_id: string;
  category_id: string;
  offence_id: string;
  amount: number;
  penalty_date: string;
  status: PenaltyStatus;
  payment_method: PaymentMethod | null;
  payment_ref: string | null;
  language: Language;
  notes: string | null;
  annex_b_actions: AnnexBAction[];
  cancelled_reason: string | null;
  cancelled_by: string | null;
  cancelled_at: string | null;
  created_at: string;
  updated_at: string;
}

export interface PenaltyRow extends Penalty {
  drivers: Pick<Driver, 'full_name' | 'licence_number' | 'phone' | 'vehicle_type' | 'licence_level'> | null;
  penalty_categories: Pick<PenaltyCategory, 'name_en' | 'name_am' | 'category_number'> | null;
  penalty_offences: Pick<PenaltyOffence, 'name_en' | 'name_am' | 'offence_code'> | null;
  officer: { full_name: string } | null;
}

export interface Payment {
  id: string;
  penalty_id: string;
  amount: number;
  method: PaymentMethod;
  transaction_ref: string;
  status: 'PENDING' | 'SUCCESS' | 'FAILED';
  paid_at: string | null;
  provider_response: Record<string, unknown> | null;
  created_at: string;
  updated_at: string;
}

export interface AuditLog {
  id: string;
  user_id: string | null;
  action: string;
  entity: string;
  entity_id: string | null;
  old_value: Record<string, unknown> | null;
  new_value: Record<string, unknown> | null;
  ip_address: string | null;
  created_at: string;
  user: { full_name: string; role: UserRole } | null;
}

export interface SmsLog {
  id: string;
  penalty_id: string | null;
  phone: string;
  message: string;
  provider: string;
  status: string;
  error: string | null;
  sent_at: string | null;
  created_at: string;
  penalty: { reference_number: string } | null;
}

export interface LookupPenalty {
  id: string;
  reference_number: string;
  full_name: string;
  licence_number: string;
  category_name_en: string;
  category_name_am: string;
  offence_name_en: string;
  offence_name_am: string;
  amount: number;
  penalty_date: string;
  status: PenaltyStatus;
  payment_method: PaymentMethod | null;
  payment_ref: string | null;
  paid_at: string | null;
  language: Language;
  notes: string | null;
  created_at: string;
}

export interface DashboardStats {
  total_penalties: number;
  collected: number;
  outstanding: number;
  issued_count: number;
  paid_count: number;
  paid_physical_count: number;
  cancelled_count: number;
  annex_b_triggered: number;
  today_count: number;
  by_status: { status: PenaltyStatus; count: number }[];
  by_category: {
    category_number: number;
    name_en: string;
    name_am: string;
    count: number;
    collected: number;
    outstanding: number;
  }[];
  by_officer: { officer_id: string; full_name: string; total: number; collected: number }[];
  daily: { day: string; label: string; count: number; collected: number }[];
  monthly: { month: string; label: string; count: number; collected: number }[];
}

export const PENALTY_SELECT =
  'id, reference_number, driver_id, officer_id, category_id, offence_id, amount, penalty_date, status, payment_method, payment_ref, language, notes, annex_b_actions, cancelled_reason, cancelled_by, cancelled_at, created_at, updated_at, ' +
  'drivers(full_name, licence_number, phone, vehicle_type, licence_level), ' +
  'penalty_categories(name_en, name_am, category_number), ' +
  'penalty_offences(name_en, name_am, offence_code), ' +
  'officer:profiles!penalties_officer_id_fkey(full_name)';
