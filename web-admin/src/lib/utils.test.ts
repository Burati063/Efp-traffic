import { describe, expect, it } from 'vitest';
import { buildReportCsv, csvCell, reportFilename, summarizeReport } from './reports';
import { normalizeReference, errorKey } from './utils';

describe('report helpers', () => {
  it('escapes commas, quotes and newlines for CSV', () => {
    expect(csvCell('plain')).toBe('plain');
    expect(csvCell('a,b')).toBe('"a,b"');
    expect(csvCell('say "hi"')).toBe('"say ""hi"""');
    expect(csvCell('line1\nline2')).toBe('"line1\nline2"');
  });

  it('builds a BOM-prefixed CSV with headers', () => {
    const csv = buildReportCsv(['Ref', 'Driver'], [['ET-TP-2026-000001', 'Abebe, Kebede']]);
    expect(csv.startsWith('\uFEFF')).toBe(true);
    expect(csv).toContain('Ref,Driver');
    expect(csv).toContain('ET-TP-2026-000001,"Abebe, Kebede"');
  });

  it('summarizes collected and outstanding amounts', () => {
    const rows = [
      { reference_number: 'A', penalty_date: '2026-01-01', driver_name: 'A', licence_number: 'L1', officer_name: 'O', category: 'C', offence: 'X', amount: 100, status: 'ISSUED' as const, payment_method: '', payment_ref: '' },
      { reference_number: 'B', penalty_date: '2026-01-01', driver_name: 'B', licence_number: 'L2', officer_name: 'O', category: 'C', offence: 'X', amount: 200, status: 'PAID' as const, payment_method: 'CHAPA', payment_ref: 'T' },
      { reference_number: 'C', penalty_date: '2026-01-01', driver_name: 'C', licence_number: 'L3', officer_name: 'O', category: 'C', offence: 'X', amount: 300, status: 'PAID_PHYSICAL' as const, payment_method: 'CASH', payment_ref: 'R' },
      { reference_number: 'D', penalty_date: '2026-01-01', driver_name: 'D', licence_number: 'L4', officer_name: 'O', category: 'C', offence: 'X', amount: 500, status: 'CANCELLED' as const, payment_method: '', payment_ref: '' },
    ];
    expect(summarizeReport(rows)).toEqual({ count: 4, total: 1100, collected: 500, outstanding: 100 });
  });

  it('builds a stable filename from the range and language', () => {
    expect(reportFilename('2026-01-01', '2026-01-31', 'am')).toBe('efp-traffic-report-2026-01-01_2026-01-31-am.csv');
    expect(reportFilename('', '', 'en')).toBe('efp-traffic-report-start_end-en.csv');
  });
});

describe('general helpers', () => {
  it('normalizes a reference number from SMS text', () => {
    expect(normalizeReference('  et-tp-2026-000123 ')).toBe('ET-TP-2026-000123');
  });

  it('finds a known backend error code inside a database message', () => {
    expect(errorKey(new Error('PENALTY_NOT_PAYABLE: already paid'))).toBe('PENALTY_NOT_PAYABLE');
    expect(errorKey(new Error('some unknown failure'))).toBe('generic');
    expect(errorKey({ error: 'DUPLICATE_RECEIPT', detail: 'x' })).toBe('DUPLICATE_RECEIPT');
  });
});
