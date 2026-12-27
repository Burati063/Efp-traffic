// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appName => 'EFP Traffic';

  @override
  String get appTagline => 'የትራፊክ ቅጣት አስተዳደር';

  @override
  String get governmentName => 'የኢፌዴሪ ፖሊስ';

  @override
  String get loading => 'በመጫን ላይ...';

  @override
  String get retry => 'እንደገና ሞክር';

  @override
  String get refresh => 'አድስ';

  @override
  String get search => 'ፈልግ';

  @override
  String get save => 'አስቀምጥ';

  @override
  String get cancel => 'ተወው';

  @override
  String get close => 'ዝጋ';

  @override
  String get back => 'ተመለስ';

  @override
  String get done => 'ተጠናቅቋል';

  @override
  String get yes => 'አዎ';

  @override
  String get no => 'አይ';

  @override
  String get ok => 'እሺ';

  @override
  String get errorGeneric => 'የተሳሳተ ነገር ተፈጥሯል። እንደገና ይሞክሩ።';

  @override
  String get language => 'ቋንቋ';

  @override
  String get english => 'English';

  @override
  String get amharic => 'አማርኛ';

  @override
  String get logout => 'ውጣ';

  @override
  String get signIn => 'ግባ';

  @override
  String get copy => 'ቅዳ';

  @override
  String get copied => 'ተቀድቷል';

  @override
  String get notAvailable => '—';

  @override
  String get delete => 'አጥፋ';

  @override
  String get discardConfirm => 'ይህን በወረፋ ላይ ያለ ቅጣት ያጥፉ? አልተሰጠም፤ አይቀመጥም።';

  @override
  String get selectPaymentMethod => 'የክፍያ ዘዴ ይምረጡ';

  @override
  String selectPaymentMethodForAmount(String amount) {
    return '$amount ብር በሚከተለው ዘዴ ይክፈሉ፦';
  }

  @override
  String simulatingPayment(String method) {
    return 'የ$method ክፍያ በማስመሰል ላይ...';
  }

  @override
  String get simulatedPaymentNote => 'የሙከራ ሁነታ — እውነተኛ ገንዘብ አይቀነስም።';

  @override
  String get policeLoginTitle => 'የመኮንን መግቢያ';

  @override
  String get policeLoginSubtitle => 'ቅጣት ለመስጠት የፖሊስ መታወቂያዎንና የይለፍ ቃልዎን ይጠቀሙ።';

  @override
  String get policeId => 'የፖሊስ መታወቂያ';

  @override
  String get policeIdHint => 'ለምሳሌ FP-001';

  @override
  String get password => 'የይለፍ ቃል';

  @override
  String get signInButton => 'ግባ';

  @override
  String get signingIn => 'በመግባት ላይ...';

  @override
  String get invalidCredentials => 'የፖሊስ መታወቂያው ወይም የይለፍ ቃሉ ትክክል አይደለም።';

  @override
  String get notOfficerAccount => 'ይህ መለያ ንቁ የፖሊስ መኮንን መለያ አይደለም።';

  @override
  String get configMissing =>
      'Supabase አልተዋቀረም። መተግበሪያውን በ --dart-define=SUPABASE_URL=... እና --dart-define=SUPABASE_ANON_KEY=... ያስጀምሩ።';

  @override
  String get sessionExpired => 'ክፍለ ጊዜዎ አልቋል። እንደገና ይግቡ።';

  @override
  String get policeLoginFooter => 'በአስተዳዳሪው የተፈጠረውን መለያ ይጠቀሙ።';

  @override
  String get policeHomeTitle => 'የመኮንን ዳሽቦርድ';

  @override
  String welcomeOfficer(String name) {
    return 'እንኳን ደህና መጡ፣ $name';
  }

  @override
  String get statIssuedToday => 'ዛሬ የተሰጡ';

  @override
  String get statPendingSync => 'በመጠባበቅ ላይ';

  @override
  String get statMyTotal => 'የእኔ ጠቅላላ ቅጣቶች';

  @override
  String get newPenaltyManual => 'አዲስ ቅጣት';

  @override
  String get newPenaltyManualHint => 'የአሽከርካሪና የጥፋት ዝርዝርን በእጅ ያስገቡ';

  @override
  String get newPenaltyAuto => 'አሽከርካሪ ፈልግ';

  @override
  String get newPenaltyAutoHint => 'ያሉትን አሽከርካሪዎች ይፈልጉ እና በራስ-ሰር ይሙሉ';

  @override
  String get syncNow => 'አሁን አመሳስል';

  @override
  String get syncing => 'በማመሳሰል ላይ...';

  @override
  String syncSummary(int synced, int failed) {
    return '$synced ተመሳስለዋል፣ $failed አልተሳኩም';
  }

  @override
  String get online => 'በመስመር ላይ';

  @override
  String get offline => 'ከመስመር ውጭ';

  @override
  String get pendingQueueTitle => 'በመጠባበቅ ላይ ያሉ';

  @override
  String get noPending => 'በመጠባበቅ ላይ ያለ ቅጣት የለም። ሁሉም ተመሳስለዋል።';

  @override
  String get recentPenalties => 'የቅርብ ጊዜ ቅጣቶች';

  @override
  String get noRecentPenalties => 'እስካሁን ቅጣት የለም። የመጀመሪያዎን ቅጣት ይፍጠሩ።';

  @override
  String get loadFailed => 'መረጃ መጫን አልተቻለም።';

  @override
  String get pendingBadge => 'በመጠባበቅ ላይ';

  @override
  String get statusIssued => 'ያልተከፈለ';

  @override
  String get statusPaid => 'በኢንተርኔት ተከፍሏል';

  @override
  String get statusPaidPhysical => 'በቢሮ ተከፍሏል';

  @override
  String get statusCancelled => 'ተሰርዟል';

  @override
  String queuedSince(String time) {
    return 'የተቀመጠበት $time';
  }

  @override
  String lastError(String error) {
    return 'የመጨረሻ ስህተት፡ $error';
  }

  @override
  String get retrySync => 'አሁን አመሳስል';

  @override
  String get manualPenaltyTitle => 'አዲስ ቅጣት';

  @override
  String get autoPenaltyTitle => 'አዲስ ቅጣት — የተገኘ አሽከርካሪ';

  @override
  String get driverSection => 'አሽከርካሪ';

  @override
  String get licenceNumber => 'የፈቃድ ቁጥር';

  @override
  String get licenceNumberHint => 'ለምሳሌ AA-100001';

  @override
  String get fullName => 'ሙሉ ስም';

  @override
  String get phone => 'ስልክ';

  @override
  String get phoneHint => '09... ወይም 07...';

  @override
  String get licenceLevel => 'የፈቃድ ደረጃ';

  @override
  String get licenceLevelHint => 'አማራጭ፣ ለምሳሌ Automobile Level 3';

  @override
  String get vehicleType => 'የተሽከርካሪ አይነት';

  @override
  String get privateVehicle => 'የግል ተሽከርካሪ';

  @override
  String get otherVehicle => 'ሌላ ተሽከርካሪ';

  @override
  String get smsLanguage => 'የSMS ቋንቋ';

  @override
  String get penaltySection => 'ቅጣት';

  @override
  String get category => 'ምድብ';

  @override
  String get selectCategory => 'ምድብ ይምረጡ';

  @override
  String get offence => 'ጥፋት';

  @override
  String get selectOffence => 'ጥፋት ይምረጡ';

  @override
  String get amount => 'የቅጣት መጠን (ብር)';

  @override
  String defaultFineRange(String amount, String min, String max) {
    return 'ነባሪ $amount ብር · የተፈቀደ $min–$max ብር';
  }

  @override
  String get penaltyDate => 'የቅጣት ቀን';

  @override
  String get notes => 'ማስታወሻ';

  @override
  String get notesHint => 'አማራጭ';

  @override
  String get submitPenalty => 'ቅጣቱን ስጥ';

  @override
  String get submitting => 'በመስጠት ላይ...';

  @override
  String get validationRequired => 'እባክዎ ሁሉንም አስፈላጊ መስኮች ይሙሉ።';

  @override
  String get validationPhone => 'ትክክለኛ የኢትዮጵያ ሞባይል ቁጥር ያስገቡ።';

  @override
  String validationAmount(String min, String max) {
    return 'ከ$min እስከ $max ብር መካከል መጠን ያስገቡ።';
  }

  @override
  String get validationCategory => 'ምድብና ጥፋት ይምረጡ።';

  @override
  String get offlineQueuedNotice =>
      'ከመስመር ውጭ ነዎት። ቅጣቱ ተቀምጦ በኢንተርኔት ሲመጣ ይመሳሰላል።';

  @override
  String get loadCatalogueFailed => 'የቅጣት ካታሎግ መጫን አልተቻለም።';

  @override
  String get findDriverTitle => 'አሽከርካሪ ፈልግ';

  @override
  String get findDriverHint => 'በስም፣ በፈቃድ ቁጥር ወይም በስልክ ይፈልጉ። ከዚያ ጥፋቱን ይጨምሩ።';

  @override
  String get searchDrivers => 'አሽከርካሪዎችን ፈልግ';

  @override
  String get searchingDrivers => 'በመፈለግ ላይ...';

  @override
  String get noDriversFound => 'አሽከርካሪ አልተገኘም። በእጅ ያስገቡ።';

  @override
  String get useDriver => 'ይህን አሽከርካሪ ተጠቀም';

  @override
  String get autoFilled => 'የአሽከርካሪ መረጃ ተጭኗል። ጥፋቱን ጨምረው ያስገቡ።';

  @override
  String get searchMinChars => 'ቢያንስ 2 ቁምፊዎችን ይጻፉ።';

  @override
  String get penaltyIssuedTitle => 'ቅጣቱ ተሰጥቷል';

  @override
  String penaltyIssuedBody(String reference) {
    return 'ማጣቀሻ $reference ተፈጥሯል፤ የSMS ደረጃውም ተፈጽሟል።';
  }

  @override
  String get queuedTitle => 'ወደ ከመስመር ውጭ ወረፋ ተቀምጧል';

  @override
  String get queuedBody =>
      'ይህ ቅጣት በስልኩ ላይ ተቀምጧል። ኢንተርኔት ሲመጣ በራስ-ሰር ይመሳሰላል እና ማጣቀሻ ቁጥሩን ያገኛል።';

  @override
  String get referenceNumber => 'የማጣቀሻ ቁጥር';

  @override
  String get amountLabel => 'መጠን';

  @override
  String get driverLabel => 'አሽከርካሪ';

  @override
  String get smsStatus => 'SMS';

  @override
  String get smsSimulated => 'የተመሰለ SMS (ማሳያ)';

  @override
  String get smsSent => 'SMS ተልኳል';

  @override
  String get smsFailed => 'SMS መላክ አልተቻለም። ከዌብ አስተዳደር እንደገና መላክ ይችላሉ።';

  @override
  String get annexBWarningTitle => 'የአባሪ B እርምጃ ተነስቷል';

  @override
  String get annexBWarningBody =>
      'ይህ አሽከርካሪ የፈቃድ እርምጃ ገደብ ላይ ደርሷል። አሽከርካሪውን ያሳውቁ እና የአባሪ B ሂደቱን ይከተሉ።';

  @override
  String get issueAnother => 'ሌላ ስጥ';

  @override
  String get backToHome => 'ወደ መነሻ ተመለስ';

  @override
  String get citizenLoginTitle => 'የአሽከርካሪ መግቢያ';

  @override
  String get citizenLoginSubtitle => 'የቅጣት ታሪክዎንና መልእክቶችዎን ለማየት በስልክ ቁጥርዎ ይግቡ።';

  @override
  String get citizenSignInTab => 'ግባ';

  @override
  String get citizenRegisterTab => 'መለያ ፍጠር';

  @override
  String get phoneNumber => 'የስልክ ቁጥር';

  @override
  String get registerButton => 'መለያ ፍጠር';

  @override
  String get registering => 'መለያ በመፍጠር ላይ...';

  @override
  String get citizenAuthHint => 'ያለመግባት በማጣቀሻ ቁጥር ማንኛውንም ቅጣት መመልከት ይችላሉ።';

  @override
  String get passwordMin => 'ቢያንስ 8 ቁምፊዎችን ይጠቀሙ።';

  @override
  String get registrationFailed => 'መለያ መፍጠር አልተቻለም።';

  @override
  String get phoneTaken => 'ይህ ስልክ ቁጥር አስቀድሞ ተመዝግቧል። ይግቡ።';

  @override
  String get signInToSeeHistory => 'ቅጣቶችዎንና መልእክቶችዎን ለማየት በስልክ ቁጥርዎ ይግቡ።';

  @override
  String get createAccountPrompt => 'አዲስ ነዎት? መለያ ይፍጠሩ';

  @override
  String get haveAccountPrompt => 'መለያ አለዎት? ይግቡ';

  @override
  String welcomeCitizen(String name) {
    return 'ሰላም፣ $name';
  }

  @override
  String get notCitizenAccount => 'ይህ የዜጋ መለያ አይደለም።';

  @override
  String get citizenHomeTitle => 'EFP Traffic';

  @override
  String get lookupTitle => 'የትራፊክ ቅጣት ይክፈሉ';

  @override
  String get lookupHint => 'የቅጣቱን መጠን ለማየትና ለመክፈል ከSMS ያገኙትን ማጣቀሻ ቁጥር ያስገቡ።';

  @override
  String get referenceHint => 'ET-TP-2026-000001';

  @override
  String get lookupButton => 'ቅጣት ፈልግ';

  @override
  String get lookingUp => 'በመፈለግ ላይ...';

  @override
  String get notFoundReference => 'በዚህ ማጣቀሻ ቁጥር ቅጣት አልተገኘም።';

  @override
  String get myPenalties => 'የእኔ ቅጣቶች';

  @override
  String myOutstanding(String amount) {
    return 'ያልተከፈለ፡ $amount ብር';
  }

  @override
  String unpaidCount(int count) {
    return '$count ያልተከፈሉ';
  }

  @override
  String get noPenalties => 'በዚህ ስልክ ቁጥር ቅጣት አልተገኘም።';

  @override
  String get payNow => 'አሁን ክፈል';

  @override
  String get viewDetails => 'ዝርዝር ተመልከት';

  @override
  String get penaltyDetailsTitle => 'የቅጣት ዝርዝር';

  @override
  String get statusLabel => 'ሁኔታ';

  @override
  String get penaltyDateLabel => 'የቅጣት ቀን';

  @override
  String get categoryLabel => 'ምድብ';

  @override
  String get offenceLabel => 'ጥፋት';

  @override
  String get amountDue => 'የሚከፈል መጠን';

  @override
  String get driverName => 'አሽከርካሪ';

  @override
  String get licenceLabel => 'የፈቃድ ቁጥር';

  @override
  String get payWithChapa => 'በChapa ክፈል';

  @override
  String get paymentMethodsHint => 'ቴሌብር · ሲቢኢ ብር · ኤም-ፔሳ · ኢብር';

  @override
  String get startingPayment => 'ክፍያ በመጀመር ላይ...';

  @override
  String get simulatedCheckoutTitle => 'የChapa የሙከራ ክፍያ';

  @override
  String simulatedCheckoutBody(String amount) {
    return 'Chapa በማስመሰል ሁነታ ላይ ነው። የ$amount ብር ክፍያን ለማስመሰል ይጫኑ።';
  }

  @override
  String get paySimulated => 'ክፈል (የተመሰለ)';

  @override
  String get checkPayment => 'ክፍያውን አረጋግጥ';

  @override
  String get checkingPayment => 'ክፍያውን በማረጋገጥ ላይ...';

  @override
  String get paymentSuccessTitle => 'ክፍያው ተሳክቷል';

  @override
  String paymentSuccessBody(String reference) {
    return 'ቅጣት $reference አሁን ተከፍሏል። ይህን ደረሰኝ ያስቀምጡ።';
  }

  @override
  String get paymentFailed => 'ክፍያው አልተጠናቀቀም። እንደገና ይሞክሩ።';

  @override
  String get paymentPending =>
      'ክፍያው አሁንም በመጠባበቅ ላይ ነው። በክፍያ ገጹ ያጠናቅቁ እና እንደገና ያረጋግጡ።';

  @override
  String get receipt => 'ደረሰኝ';

  @override
  String get paidAtLabel => 'የተከፈለበት ጊዜ';

  @override
  String get methodLabel => 'ዘዴ';

  @override
  String get paidOnline => 'በChapa በኢንተርኔት';

  @override
  String get paidCash => 'በቢሮ ጥሬ ገንዘብ';

  @override
  String get noPaymentNeeded => 'ይህ ቅጣት አስቀድሞ ተከፍሏል ወይም ተሰርዟል።';

  @override
  String get openCheckoutFailed => 'የChapa ክፍያ ገጽ መክፈት አልተቻለም።';

  @override
  String get completeInBrowser =>
      'በክፍያ ገጹ ክፍያውን ያጠናቅቁ፣ ከዚያ ወደዚህ ተመልሰው “ክፍያውን አረጋግጥ” ይጫኑ።';

  @override
  String get annexBNote => 'የፈቃድ እርምጃ ሊኖር ይችላል። ዝርዝሩን ለትራፊክ ፖሊስ ቢሮ ያግኙ።';

  @override
  String get notesLabel => 'ማስታወሻ';

  @override
  String get tabLookup => 'ፈልግ';

  @override
  String get tabHistory => 'የእኔ ቅጣቶች';

  @override
  String get tabMessages => 'መልእክቶች';

  @override
  String get tabAccount => 'መለያ';

  @override
  String get historyTitle => 'የእኔ ቅጣቶች';

  @override
  String get paymentHistoryEmpty => 'እስካሁን ቅጣት የለም።';

  @override
  String get messagesTitle => 'የSMS መልእክቶች';

  @override
  String get messagesHint => 'በማስመሰል ሁነታ ወደ ስልክ ቁጥርዎ የተላኩ መልእክቶች እዚህ ይታያሉ።';

  @override
  String get noMessages => 'እስካሁን መልእክት የለም።';

  @override
  String get simulatedSmsBadge => 'የተመሰለ SMS';

  @override
  String get accountTitle => 'መለያ';

  @override
  String get accountLanguage => 'የመተግበሪያ ቋንቋ';

  @override
  String get accountSignedInAs => 'የገቡበት መለያ';

  @override
  String get accountGuestTitle => 'ለታሪክ ይግቡ';

  @override
  String get accountGuestBody =>
      'የቅጣት ታሪክዎንና የSMS መልእክቶችዎን ለማየት በስልክ ቁጥርዎ ነጻ መለያ ይፍጠሩ። ያለመግባትም በማጣቀሻ ቁጥር መክፈል ይችላሉ።';

  @override
  String get errorNotAuthorized => 'ይህን ለማድረግ ፈቃድ የለዎትም።';

  @override
  String get errorPenaltyNotFound => 'ቅጣቱ አልተገኘም።';

  @override
  String get errorPenaltyNotPayable => 'ይህ ቅጣት ለክፍያ ክፍት አይደለም።';

  @override
  String get errorPenaltyCancelled => 'ይህ ቅጣት ተሰርዟል።';

  @override
  String get errorInvalidPhone => 'ትክክለኛ የኢትዮጵያ ሞባይል ቁጥር ያስገቡ።';

  @override
  String get errorAmountOutOfRange => 'መጠኑ ለዚህ ምድብ ከተፈቀደው ወሰን ውጭ ነው።';

  @override
  String get errorChapaInit => 'የChapa ክፍያን መጀመር አልተቻለም።';

  @override
  String get errorChapaVerify => 'የChapa ክፍያን ማረጋገጥ አልተቻለም።';

  @override
  String get errorPaymentMismatch => 'ክፍያው ከቅጣቱ ጋር አይመሳሰልም።';

  @override
  String get errorSmsFailed => 'SMS መላክ አልተቻለም።';

  @override
  String get errorPhoneTaken => 'ይህ ስልክ ቁጥር አስቀድሞ ተመዝግቧል። ይግቡ።';

  @override
  String get errorPasswordMin => 'የይለፍ ቃል ቢያንስ 8 ቁምፊዎች ሊኖሩት ይገባል።';

  @override
  String get errorFullNameRequired => 'ሙሉ ስም ያስፈልጋል።';

  @override
  String get errorNetwork => 'ግንኙነት የለም። ኢንተርኔቱን ያረጋግጡ እና እንደገና ይሞክሩ።';

  @override
  String get errorUnknown => 'የተሳሳተ ነገር ተፈጥሯል። እንደገና ይሞክሩ።';
}
