// Shared data models for the Police and Citizen apps.

Map<String, dynamic> asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}

String asString(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  return value.toString();
}

String? asStringOrNull(dynamic value) {
  if (value == null) return null;
  final text = value.toString();
  return text.isEmpty ? null : text;
}

double asDouble(dynamic value, {double fallback = 0}) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}

int asInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

bool asBool(dynamic value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) return value.toLowerCase() == 'true' || value == '1';
  return fallback;
}

DateTime? parseDate(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  final text = value.toString();
  if (text.isEmpty) return null;
  return DateTime.tryParse(text) ?? DateTime.tryParse('${text}T00:00:00Z');
}

String isoDateOnly(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

class StaffProfile {
  const StaffProfile({
    required this.id,
    required this.role,
    required this.fullName,
    this.phone,
    this.policeId,
    this.preferredLanguage = 'en',
    this.isActive = true,
  });

  final String id;
  final String role;
  final String fullName;
  final String? phone;
  final String? policeId;
  final String preferredLanguage;
  final bool isActive;

  bool get isOfficer => role == 'officer';
  bool get isAdmin => role == 'admin';
  bool get isCitizen => role == 'citizen';

  factory StaffProfile.fromMap(Map<String, dynamic> map) => StaffProfile(
        id: asString(map['id']),
        role: asString(map['role']),
        fullName: asString(map['full_name']),
        phone: asStringOrNull(map['phone']),
        policeId: asStringOrNull(map['police_id']),
        preferredLanguage: asString(map['preferred_language'], fallback: 'en'),
        isActive: asBool(map['is_active'], fallback: true),
      );
}

class Driver {
  const Driver({
    required this.id,
    required this.licenceNumber,
    required this.fullName,
    required this.phone,
    this.licenceLevel,
    this.vehicleType = 'private',
    this.preferredLanguage = 'en',
  });

  final String id;
  final String licenceNumber;
  final String fullName;
  final String phone;
  final String? licenceLevel;
  final String vehicleType;
  final String preferredLanguage;

  factory Driver.fromMap(Map<String, dynamic> map) => Driver(
        id: asString(map['id']),
        licenceNumber: asString(map['licence_number']),
        fullName: asString(map['full_name']),
        phone: asString(map['phone']),
        licenceLevel: asStringOrNull(map['licence_level']),
        vehicleType: asString(map['vehicle_type'], fallback: 'private'),
        preferredLanguage: asString(map['preferred_language'], fallback: 'en'),
      );
}

class PenaltyCategory {
  const PenaltyCategory({
    required this.id,
    required this.categoryNumber,
    required this.nameEn,
    required this.nameAm,
    required this.defaultAmount,
    required this.minAmount,
    required this.maxAmount,
    required this.demeritPoints,
    required this.isGrave,
    required this.isActive,
  });

  final String id;
  final int categoryNumber;
  final String nameEn;
  final String nameAm;
  final double defaultAmount;
  final double minAmount;
  final double maxAmount;
  final int demeritPoints;
  final bool isGrave;
  final bool isActive;

  String nameFor(String languageCode) => languageCode == 'am' ? (nameAm.isNotEmpty ? nameAm : nameEn) : nameEn;

  factory PenaltyCategory.fromMap(Map<String, dynamic> map) => PenaltyCategory(
        id: asString(map['id']),
        categoryNumber: asInt(map['category_number']),
        nameEn: asString(map['name_en']),
        nameAm: asString(map['name_am']),
        defaultAmount: asDouble(map['default_amount']),
        minAmount: asDouble(map['min_amount']),
        maxAmount: asDouble(map['max_amount'], fallback: asDouble(map['default_amount'])),
        demeritPoints: asInt(map['demerit_points']),
        isGrave: asBool(map['is_grave']),
        isActive: asBool(map['is_active'], fallback: true),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'category_number': categoryNumber,
        'name_en': nameEn,
        'name_am': nameAm,
        'default_amount': defaultAmount,
        'min_amount': minAmount,
        'max_amount': maxAmount,
        'demerit_points': demeritPoints,
        'is_grave': isGrave,
        'is_active': isActive,
      };
}

class PenaltyOffence {
  const PenaltyOffence({
    required this.id,
    required this.categoryId,
    required this.offenceCode,
    required this.nameEn,
    required this.nameAm,
    required this.defaultAmount,
    required this.isAnnexB,
    required this.isActive,
    required this.sortOrder,
  });

  final String id;
  final String categoryId;
  final String offenceCode;
  final String nameEn;
  final String nameAm;
  final double defaultAmount;
  final bool isAnnexB;
  final bool isActive;
  final int sortOrder;

  String nameFor(String languageCode) => languageCode == 'am' ? (nameAm.isNotEmpty ? nameAm : nameEn) : nameEn;

  factory PenaltyOffence.fromMap(Map<String, dynamic> map) => PenaltyOffence(
        id: asString(map['id']),
        categoryId: asString(map['category_id']),
        offenceCode: asString(map['offence_code']),
        nameEn: asString(map['name_en']),
        nameAm: asString(map['name_am']),
        defaultAmount: asDouble(map['default_amount']),
        isAnnexB: asBool(map['is_annex_b']),
        isActive: asBool(map['is_active'], fallback: true),
        sortOrder: asInt(map['sort_order']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'category_id': categoryId,
        'offence_code': offenceCode,
        'name_en': nameEn,
        'name_am': nameAm,
        'default_amount': defaultAmount,
        'is_annex_b': isAnnexB,
        'is_active': isActive,
        'sort_order': sortOrder,
      };
}

class CatalogueData {
  const CatalogueData({required this.categories, required this.offences});

  final List<PenaltyCategory> categories;
  final List<PenaltyOffence> offences;

  List<PenaltyOffence> offencesFor(String categoryId) {
    final list = offences.where((o) => o.categoryId == categoryId && o.isActive).toList();
    list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return list;
  }

  PenaltyCategory? categoryById(String? id) {
    if (id == null) return null;
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'categories': categories.map((c) => c.toJson()).toList(),
        'offences': offences.map((o) => o.toJson()).toList(),
      };

  factory CatalogueData.fromJson(Map<String, dynamic> json) => CatalogueData(
        categories: (json['categories'] as List? ?? const [])
            .map((e) => PenaltyCategory.fromMap(asMap(e)))
            .toList(),
        offences: (json['offences'] as List? ?? const [])
            .map((e) => PenaltyOffence.fromMap(asMap(e)))
            .toList(),
      );
}

class AnnexBAction {
  const AnnexBAction({
    required this.ruleId,
    required this.scope,
    required this.threshold,
    required this.action,
    required this.durationMonths,
    required this.descriptionEn,
    required this.descriptionAm,
  });

  final String ruleId;
  final String scope;
  final int threshold;
  final String action;
  final int durationMonths;
  final String descriptionEn;
  final String descriptionAm;

  String descriptionFor(String languageCode) =>
      languageCode == 'am' ? (descriptionAm.isNotEmpty ? descriptionAm : descriptionEn) : descriptionEn;

  factory AnnexBAction.fromMap(Map<String, dynamic> map) => AnnexBAction(
        ruleId: asString(map['rule_id']),
        scope: asString(map['scope']),
        threshold: asInt(map['threshold']),
        action: asString(map['action']),
        durationMonths: asInt(map['duration_months']),
        descriptionEn: asString(map['description_en']),
        descriptionAm: asString(map['description_am']),
      );

  Map<String, dynamic> toJson() => {
        'rule_id': ruleId,
        'scope': scope,
        'threshold': threshold,
        'action': action,
        'duration_months': durationMonths,
        'description_en': descriptionEn,
        'description_am': descriptionAm,
      };
}

List<AnnexBAction> parseAnnexBActions(dynamic value) {
  if (value is! List) return const [];
  return value.map((e) => AnnexBAction.fromMap(asMap(e))).toList();
}

/// A penalty created on the phone. The UUID [id] is generated once and reused
/// when the offline queue retries, so the server can never create duplicates.
class PenaltyDraft {
  const PenaltyDraft({
    required this.id,
    required this.licenceNumber,
    required this.fullName,
    required this.phone,
    required this.licenceLevel,
    required this.vehicleType,
    required this.categoryId,
    required this.offenceId,
    required this.amount,
    required this.penaltyDate,
    required this.language,
    required this.notes,
  });

  final String id;
  final String licenceNumber;
  final String fullName;
  final String phone;
  final String? licenceLevel;
  final String vehicleType;
  final String categoryId;
  final String offenceId;
  final double amount;
  final DateTime penaltyDate;
  final String language;
  final String? notes;

  Map<String, dynamic> rpcParams() => {
        'p_id': id,
        'p_licence_number': licenceNumber.trim().toUpperCase(),
        'p_full_name': fullName.trim(),
        'p_phone': phone.trim(),
        'p_licence_level': (licenceLevel ?? '').trim().isEmpty ? null : licenceLevel!.trim(),
        'p_vehicle_type': vehicleType,
        'p_category_id': categoryId,
        'p_offence_id': offenceId,
        'p_amount': amount,
        'p_penalty_date': isoDateOnly(penaltyDate),
        'p_language': language,
        'p_notes': (notes ?? '').trim().isEmpty ? null : notes!.trim(),
      };

  Map<String, dynamic> toJson() => {
        'id': id,
        'licence_number': licenceNumber,
        'full_name': fullName,
        'phone': phone,
        'licence_level': licenceLevel,
        'vehicle_type': vehicleType,
        'category_id': categoryId,
        'offence_id': offenceId,
        'amount': amount,
        'penalty_date': isoDateOnly(penaltyDate),
        'language': language,
        'notes': notes,
      };

  factory PenaltyDraft.fromJson(Map<String, dynamic> map) => PenaltyDraft(
        id: asString(map['id']),
        licenceNumber: asString(map['licence_number']),
        fullName: asString(map['full_name']),
        phone: asString(map['phone']),
        licenceLevel: asStringOrNull(map['licence_level']),
        vehicleType: asString(map['vehicle_type'], fallback: 'private'),
        categoryId: asString(map['category_id']),
        offenceId: asString(map['offence_id']),
        amount: asDouble(map['amount']),
        penaltyDate: parseDate(map['penalty_date']) ?? DateTime.now(),
        language: asString(map['language'], fallback: 'en'),
        notes: asStringOrNull(map['notes']),
      );
}

class IssuedPenalty {
  const IssuedPenalty({
    required this.id,
    required this.referenceNumber,
    required this.driverId,
    required this.officerId,
    required this.amount,
    required this.penaltyDate,
    required this.status,
    required this.annexBActions,
    this.paymentMethod,
    this.paymentRef,
    this.createdAt,
  });

  final String id;
  final String referenceNumber;
  final String driverId;
  final String officerId;
  final double amount;
  final String penaltyDate;
  final String status;
  final String? paymentMethod;
  final String? paymentRef;
  final List<AnnexBAction> annexBActions;
  final DateTime? createdAt;

  factory IssuedPenalty.fromMap(Map<String, dynamic> map) => IssuedPenalty(
        id: asString(map['id']),
        referenceNumber: asString(map['reference_number']),
        driverId: asString(map['driver_id']),
        officerId: asString(map['officer_id']),
        amount: asDouble(map['amount']),
        penaltyDate: asString(map['penalty_date']),
        status: asString(map['status'], fallback: 'ISSUED'),
        paymentMethod: asStringOrNull(map['payment_method']),
        paymentRef: asStringOrNull(map['payment_ref']),
        annexBActions: parseAnnexBActions(map['annex_b_actions']),
        createdAt: parseDate(map['created_at']),
      );
}

class IssueResult {
  const IssueResult({
    required this.penalty,
    required this.driver,
    required this.alreadyExisted,
  });

  final IssuedPenalty penalty;
  final Driver? driver;
  final bool alreadyExisted;

  factory IssueResult.fromMap(Map<String, dynamic> map) => IssueResult(
        penalty: IssuedPenalty.fromMap(asMap(map['penalty'])),
        driver: map['driver'] == null ? null : Driver.fromMap(asMap(map['driver'])),
        alreadyExisted: asBool(map['already_existed']),
      );
}

class LookupPenalty {
  const LookupPenalty({
    required this.id,
    required this.referenceNumber,
    required this.fullName,
    required this.licenceNumber,
    required this.categoryNameEn,
    required this.categoryNameAm,
    required this.offenceNameEn,
    required this.offenceNameAm,
    required this.amount,
    required this.penaltyDate,
    required this.status,
    this.paymentMethod,
    this.paymentRef,
    this.paidAt,
    this.notes,
    this.annexBActions = const [],
    this.createdAt,
  });

  final String id;
  final String referenceNumber;
  final String fullName;
  final String licenceNumber;
  final String categoryNameEn;
  final String categoryNameAm;
  final String offenceNameEn;
  final String offenceNameAm;
  final double amount;
  final String penaltyDate;
  final String status;
  final String? paymentMethod;
  final String? paymentRef;
  final DateTime? paidAt;
  final String? notes;
  final List<AnnexBAction> annexBActions;
  final DateTime? createdAt;

  String categoryFor(String languageCode) =>
      languageCode == 'am' ? (categoryNameAm.isNotEmpty ? categoryNameAm : categoryNameEn) : categoryNameEn;
  String offenceFor(String languageCode) =>
      languageCode == 'am' ? (offenceNameAm.isNotEmpty ? offenceNameAm : offenceNameEn) : offenceNameEn;

  bool get isPayable => status == 'ISSUED';
  bool get isPaid => status == 'PAID' || status == 'PAID_PHYSICAL';

  LookupPenalty copyWith({
    String? status,
    String? paymentMethod,
    String? paymentRef,
    DateTime? paidAt,
  }) =>
      LookupPenalty(
        id: id,
        referenceNumber: referenceNumber,
        fullName: fullName,
        licenceNumber: licenceNumber,
        categoryNameEn: categoryNameEn,
        categoryNameAm: categoryNameAm,
        offenceNameEn: offenceNameEn,
        offenceNameAm: offenceNameAm,
        amount: amount,
        penaltyDate: penaltyDate,
        status: status ?? this.status,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        paymentRef: paymentRef ?? this.paymentRef,
        paidAt: paidAt ?? this.paidAt,
        notes: notes,
        annexBActions: annexBActions,
        createdAt: createdAt,
      );

  factory LookupPenalty.fromMap(Map<String, dynamic> map) => LookupPenalty(
        id: asString(map['id']),
        referenceNumber: asString(map['reference_number']),
        fullName: asString(map['full_name']),
        licenceNumber: asString(map['licence_number']),
        categoryNameEn: asString(map['category_name_en']),
        categoryNameAm: asString(map['category_name_am']),
        offenceNameEn: asString(map['offence_name_en']),
        offenceNameAm: asString(map['offence_name_am']),
        amount: asDouble(map['amount']),
        penaltyDate: asString(map['penalty_date']),
        status: asString(map['status'], fallback: 'ISSUED'),
        paymentMethod: asStringOrNull(map['payment_method']),
        paymentRef: asStringOrNull(map['payment_ref']),
        paidAt: parseDate(map['paid_at']),
        notes: asStringOrNull(map['notes']),
        annexBActions: parseAnnexBActions(map['annex_b_actions']),
        createdAt: parseDate(map['created_at']),
      );
}

/// A penalty row shown in "My penalties" and "Recent penalties" lists.
class PenaltyListItem {
  const PenaltyListItem({
    required this.id,
    required this.referenceNumber,
    required this.driverName,
    required this.licenceNumber,
    required this.categoryNameEn,
    required this.categoryNameAm,
    required this.offenceNameEn,
    required this.offenceNameAm,
    required this.amount,
    required this.penaltyDate,
    required this.status,
    required this.annexBActions,
    this.paymentMethod,
    this.paymentRef,
    this.createdAt,
  });

  final String id;
  final String referenceNumber;
  final String driverName;
  final String licenceNumber;
  final String categoryNameEn;
  final String categoryNameAm;
  final String offenceNameEn;
  final String offenceNameAm;
  final double amount;
  final String penaltyDate;
  final String status;
  final String? paymentMethod;
  final String? paymentRef;
  final List<AnnexBAction> annexBActions;
  final DateTime? createdAt;

  String categoryFor(String languageCode) =>
      languageCode == 'am' ? (categoryNameAm.isNotEmpty ? categoryNameAm : categoryNameEn) : categoryNameEn;
  String offenceFor(String languageCode) =>
      languageCode == 'am' ? (offenceNameAm.isNotEmpty ? offenceNameAm : offenceNameEn) : offenceNameEn;

  factory PenaltyListItem.fromMap(Map<String, dynamic> map) {
    final driver = map['drivers'] == null ? const <String, dynamic>{} : asMap(map['drivers']);
    final category = map['penalty_categories'] == null ? const <String, dynamic>{} : asMap(map['penalty_categories']);
    final offence = map['penalty_offences'] == null ? const <String, dynamic>{} : asMap(map['penalty_offences']);
    return PenaltyListItem(
      id: asString(map['id']),
      referenceNumber: asString(map['reference_number']),
      driverName: asString(driver['full_name']),
      licenceNumber: asString(driver['licence_number']),
      categoryNameEn: asString(category['name_en']),
      categoryNameAm: asString(category['name_am']),
      offenceNameEn: asString(offence['name_en']),
      offenceNameAm: asString(offence['name_am']),
      amount: asDouble(map['amount']),
      penaltyDate: asString(map['penalty_date']),
      status: asString(map['status'], fallback: 'ISSUED'),
      paymentMethod: asStringOrNull(map['payment_method']),
      paymentRef: asStringOrNull(map['payment_ref']),
      annexBActions: parseAnnexBActions(map['annex_b_actions']),
      createdAt: parseDate(map['created_at']),
    );
  }
}

class SmsLogEntry {
  const SmsLogEntry({
    required this.id,
    required this.phone,
    required this.message,
    required this.provider,
    required this.status,
    this.sentAt,
    this.createdAt,
    this.penaltyReference,
  });

  final String id;
  final String phone;
  final String message;
  final String provider;
  final String status;
  final DateTime? sentAt;
  final DateTime? createdAt;
  final String? penaltyReference;

  factory SmsLogEntry.fromMap(Map<String, dynamic> map) {
    final penalty = map['penalty'] == null ? const <String, dynamic>{} : asMap(map['penalty']);
    return SmsLogEntry(
      id: asString(map['id']),
      phone: asString(map['phone']),
      message: asString(map['message']),
      provider: asString(map['provider'], fallback: 'simulation'),
      status: asString(map['status']),
      sentAt: parseDate(map['sent_at']),
      createdAt: parseDate(map['created_at']),
      penaltyReference: asStringOrNull(penalty['reference_number']),
    );
  }
}

class SmsSendResult {
  const SmsSendResult({required this.status, required this.provider, this.message, this.error});

  final String status; // sent | simulated | failed
  final String provider;
  final String? message;
  final String? error;

  bool get isFailure => status == 'failed';
  bool get isSimulated => status == 'simulated';

  factory SmsSendResult.fromMap(Map<String, dynamic> map) => SmsSendResult(
        status: asString(map['status'], fallback: 'failed'),
        provider: asString(map['provider'], fallback: 'simulation'),
        message: asStringOrNull(map['message']),
        error: asStringOrNull(map['error'] ?? map['detail']),
      );
}

class InitiatePaymentResult {
  const InitiatePaymentResult({
    required this.simulated,
    required this.txRef,
    required this.amount,
    this.checkoutUrl,
    this.referenceNumber,
  });

  final bool simulated;
  final String txRef;
  final double amount;
  final String? checkoutUrl;
  final String? referenceNumber;

  factory InitiatePaymentResult.fromMap(Map<String, dynamic> map) => InitiatePaymentResult(
        simulated: asBool(map['simulated']),
        txRef: asString(map['tx_ref']),
        amount: asDouble(map['amount']),
        checkoutUrl: asStringOrNull(map['checkout_url']),
        referenceNumber: asStringOrNull(map['reference_number']),
      );
}

class VerifyPaymentResult {
  const VerifyPaymentResult({required this.paid, required this.status, required this.txRef, this.simulated});

  final bool paid;
  final String status;
  final String txRef;
  final bool? simulated;

  factory VerifyPaymentResult.fromMap(Map<String, dynamic> map, String fallbackTxRef) => VerifyPaymentResult(
        paid: asBool(map['paid']),
        status: asString(map['status'], fallback: 'pending'),
        txRef: asString(map['tx_ref'], fallback: fallbackTxRef),
        simulated: map['simulated'] == null ? null : asBool(map['simulated']),
      );
}
