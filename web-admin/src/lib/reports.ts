import type { Language, PenaltyStatus } from './types';

export interface ReportRow {
  reference_number: string;
  penalty_date: string;
  driver_name: string;
  licence_number: string;
  officer_name: string;
  category: string;
  offence: string;
  amount: number;
  status: PenaltyStatus;
  payment_method: string;
  payment_ref: string;
}

export interface ReportSummary {
  count: number;
  total: number;
  collected: number;
  outstanding: number;
}

export function summarizeReport(rows: ReportRow[]): ReportSummary {
  return rows.reduce<ReportSummary>(
    (acc, row) => {
      acc.count += 1;
      acc.total += Number(row.amount) || 0;
      if (row.status === 'PAID' || row.status === 'PAID_PHYSICAL') {
        acc.collected += Number(row.amount) || 0;
      }
      if (row.status === 'ISSUED') {
        acc.outstanding += Number(row.amount) || 0;
      }
      return acc;
    },
    { count: 0, total: 0, collected: 0, outstanding: 0 },
  );
}

export function csvCell(value: unknown): string {
  const text = value === null || value === undefined ? '' : String(value);
  if (/[",\r\n]/.test(text)) {
    return `"${text.replace(/"/g, '""')}"`;
  }
  return text;
}

export function buildReportCsv(headers: string[], rows: Array<Array<unknown>>): string {
  const lines = [headers, ...rows].map((line) => line.map(csvCell).join(','));
  // UTF-8 BOM helps Excel display Amharic text correctly.
  return `\uFEFF${lines.join('\r\n')}\r\n`;
}

export function reportStatusLabel(status: PenaltyStatus, t: (key: string) => string): string {
  switch (status) {
    case 'ISSUED':
      return t('dashboard.statusIssued');
    case 'PAID':
      return t('dashboard.statusPaid');
    case 'PAID_PHYSICAL':
      return t('dashboard.statusPaidPhysical');
    default:
      return t('dashboard.statusCancelled');
  }
}

export function reportFilename(from: string, to: string, language: Language): string {
  const range = `${from || 'start'}_${to || 'end'}`;
  return `efp-traffic-report-${range}-${language}.csv`;
}
