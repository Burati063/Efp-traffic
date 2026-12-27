// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'EFP Traffic';

  @override
  String get appTagline => 'Traffic Penalty Management';

  @override
  String get governmentName => 'Ethiopian Federal Police';

  @override
  String get loading => 'Loading...';

  @override
  String get retry => 'Retry';

  @override
  String get refresh => 'Refresh';

  @override
  String get search => 'Search';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get done => 'Done';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get ok => 'OK';

  @override
  String get errorGeneric => 'Something went wrong. Try again.';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get amharic => 'አማርኛ';

  @override
  String get logout => 'Sign out';

  @override
  String get signIn => 'Sign in';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get notAvailable => '—';

  @override
  String get delete => 'Delete';

  @override
  String get discardConfirm =>
      'Delete this queued penalty? It was not issued and will not be saved.';

  @override
  String get selectPaymentMethod => 'Select payment method';

  @override
  String selectPaymentMethodForAmount(String amount) {
    return 'Pay $amount ETB with:';
  }

  @override
  String simulatingPayment(String method) {
    return 'Simulating $method payment...';
  }

  @override
  String get simulatedPaymentNote => 'Test mode — no real money is charged.';

  @override
  String get policeLoginTitle => 'Officer sign in';

  @override
  String get policeLoginSubtitle =>
      'Use your Police ID and password to issue penalties.';

  @override
  String get policeId => 'Police ID';

  @override
  String get policeIdHint => 'e.g. FP-001';

  @override
  String get password => 'Password';

  @override
  String get signInButton => 'Sign in';

  @override
  String get signingIn => 'Signing in...';

  @override
  String get invalidCredentials => 'The Police ID or password is incorrect.';

  @override
  String get notOfficerAccount =>
      'This account is not an active Police Officer account.';

  @override
  String get configMissing =>
      'Supabase is not configured. Start the app with --dart-define=SUPABASE_URL=... and --dart-define=SUPABASE_ANON_KEY=...';

  @override
  String get sessionExpired => 'Your session has ended. Sign in again.';

  @override
  String get policeLoginFooter =>
      'Use the account created by your administrator.';

  @override
  String get policeHomeTitle => 'Officer Dashboard';

  @override
  String welcomeOfficer(String name) {
    return 'Welcome, $name';
  }

  @override
  String get statIssuedToday => 'Issued today';

  @override
  String get statPendingSync => 'Pending sync';

  @override
  String get statMyTotal => 'My total penalties';

  @override
  String get newPenaltyManual => 'New penalty';

  @override
  String get newPenaltyManualHint =>
      'Enter driver and offence details manually';

  @override
  String get newPenaltyAuto => 'Find driver';

  @override
  String get newPenaltyAutoHint => 'Search existing drivers and auto-fill';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncing => 'Syncing...';

  @override
  String syncSummary(int synced, int failed) {
    return '$synced synced, $failed failed';
  }

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get pendingQueueTitle => 'Pending sync';

  @override
  String get noPending => 'No pending penalties. Everything is synced.';

  @override
  String get recentPenalties => 'Recent penalties';

  @override
  String get noRecentPenalties =>
      'No penalties yet. Create your first penalty.';

  @override
  String get loadFailed => 'Could not load data.';

  @override
  String get pendingBadge => 'Pending sync';

  @override
  String get statusIssued => 'Unpaid';

  @override
  String get statusPaid => 'Paid online';

  @override
  String get statusPaidPhysical => 'Paid at office';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String queuedSince(String time) {
    return 'Saved $time';
  }

  @override
  String lastError(String error) {
    return 'Last error: $error';
  }

  @override
  String get retrySync => 'Sync now';

  @override
  String get manualPenaltyTitle => 'New penalty';

  @override
  String get autoPenaltyTitle => 'New penalty — found driver';

  @override
  String get driverSection => 'Driver';

  @override
  String get licenceNumber => 'Licence number';

  @override
  String get licenceNumberHint => 'e.g. AA-100001';

  @override
  String get fullName => 'Full name';

  @override
  String get phone => 'Phone';

  @override
  String get phoneHint => '09... or 07...';

  @override
  String get licenceLevel => 'Licence level';

  @override
  String get licenceLevelHint => 'Optional, e.g. Automobile Level 3';

  @override
  String get vehicleType => 'Vehicle type';

  @override
  String get privateVehicle => 'Private vehicle';

  @override
  String get otherVehicle => 'Other vehicle';

  @override
  String get smsLanguage => 'SMS language';

  @override
  String get penaltySection => 'Penalty';

  @override
  String get category => 'Category';

  @override
  String get selectCategory => 'Select category';

  @override
  String get offence => 'Offence';

  @override
  String get selectOffence => 'Select offence';

  @override
  String get amount => 'Fine amount (ETB)';

  @override
  String defaultFineRange(String amount, String min, String max) {
    return 'Default ETB $amount · allowed ETB $min – $max';
  }

  @override
  String get penaltyDate => 'Penalty date';

  @override
  String get notes => 'Notes';

  @override
  String get notesHint => 'Optional';

  @override
  String get submitPenalty => 'Issue penalty';

  @override
  String get submitting => 'Issuing...';

  @override
  String get validationRequired => 'Please fill in all required fields.';

  @override
  String get validationPhone => 'Enter a valid Ethiopian mobile number.';

  @override
  String validationAmount(String min, String max) {
    return 'Enter an amount between $min and $max ETB.';
  }

  @override
  String get validationCategory => 'Select a category and an offence.';

  @override
  String get offlineQueuedNotice =>
      'You are offline. The penalty will be saved to the queue and synced when the internet returns.';

  @override
  String get loadCatalogueFailed => 'Could not load the penalty catalogue.';

  @override
  String get findDriverTitle => 'Find driver';

  @override
  String get findDriverHint =>
      'Search by name, licence number or phone. Then add the offence.';

  @override
  String get searchDrivers => 'Search drivers';

  @override
  String get searchingDrivers => 'Searching...';

  @override
  String get noDriversFound => 'No drivers found. Use manual entry instead.';

  @override
  String get useDriver => 'Use this driver';

  @override
  String get autoFilled => 'Driver details loaded. Add the offence and submit.';

  @override
  String get searchMinChars => 'Type at least 2 characters.';

  @override
  String get penaltyIssuedTitle => 'Penalty issued';

  @override
  String penaltyIssuedBody(String reference) {
    return 'Reference $reference was created and the SMS step ran.';
  }

  @override
  String get queuedTitle => 'Saved to offline queue';

  @override
  String get queuedBody =>
      'This penalty was saved on the phone. It will sync automatically and get its reference number when the internet returns.';

  @override
  String get referenceNumber => 'Reference number';

  @override
  String get amountLabel => 'Amount';

  @override
  String get driverLabel => 'Driver';

  @override
  String get smsStatus => 'SMS';

  @override
  String get smsSimulated => 'Simulated SMS (demo)';

  @override
  String get smsSent => 'SMS sent';

  @override
  String get smsFailed =>
      'SMS could not be sent. You can resend it from the web admin.';

  @override
  String get annexBWarningTitle => 'Annex B action triggered';

  @override
  String get annexBWarningBody =>
      'This driver has reached a licence-action threshold. Inform the driver and follow the Annex B procedure.';

  @override
  String get issueAnother => 'Issue another';

  @override
  String get backToHome => 'Back to home';

  @override
  String get citizenLoginTitle => 'Driver sign in';

  @override
  String get citizenLoginSubtitle =>
      'Sign in with your phone number to see your penalty history and messages.';

  @override
  String get citizenSignInTab => 'Sign in';

  @override
  String get citizenRegisterTab => 'Create account';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get registerButton => 'Create account';

  @override
  String get registering => 'Creating account...';

  @override
  String get citizenAuthHint =>
      'You can look up any penalty by reference number without signing in.';

  @override
  String get passwordMin => 'Use at least 8 characters.';

  @override
  String get registrationFailed => 'Could not create the account.';

  @override
  String get phoneTaken =>
      'This phone number is already registered. Try signing in.';

  @override
  String get signInToSeeHistory =>
      'Sign in with your phone number to see your penalties and messages.';

  @override
  String get createAccountPrompt => 'New here? Create an account';

  @override
  String get haveAccountPrompt => 'Already have an account? Sign in';

  @override
  String welcomeCitizen(String name) {
    return 'Hello, $name';
  }

  @override
  String get notCitizenAccount => 'This account is not a citizen account.';

  @override
  String get citizenHomeTitle => 'EFP Traffic';

  @override
  String get lookupTitle => 'Pay a traffic penalty';

  @override
  String get lookupHint =>
      'Enter the reference number from your SMS to see the fine and pay.';

  @override
  String get referenceHint => 'ET-TP-2026-000001';

  @override
  String get lookupButton => 'Look up penalty';

  @override
  String get lookingUp => 'Looking up...';

  @override
  String get notFoundReference =>
      'No penalty was found for this reference number.';

  @override
  String get myPenalties => 'My penalties';

  @override
  String myOutstanding(String amount) {
    return 'Outstanding: ETB $amount';
  }

  @override
  String unpaidCount(int count) {
    return '$count unpaid';
  }

  @override
  String get noPenalties => 'No penalties found for this phone number.';

  @override
  String get payNow => 'Pay now';

  @override
  String get viewDetails => 'View details';

  @override
  String get penaltyDetailsTitle => 'Penalty details';

  @override
  String get statusLabel => 'Status';

  @override
  String get penaltyDateLabel => 'Penalty date';

  @override
  String get categoryLabel => 'Category';

  @override
  String get offenceLabel => 'Offence';

  @override
  String get amountDue => 'Amount due';

  @override
  String get driverName => 'Driver';

  @override
  String get licenceLabel => 'Licence number';

  @override
  String get payWithChapa => 'Pay with Chapa';

  @override
  String get paymentMethodsHint => 'Telebirr · CBE Birr · M-Pesa · Ebirr';

  @override
  String get startingPayment => 'Starting payment...';

  @override
  String get simulatedCheckoutTitle => 'Chapa test payment';

  @override
  String simulatedCheckoutBody(String amount) {
    return 'Chapa is in simulation mode. Tap the button to simulate a successful payment of ETB $amount.';
  }

  @override
  String get paySimulated => 'Pay (simulated)';

  @override
  String get checkPayment => 'Check payment';

  @override
  String get checkingPayment => 'Checking payment...';

  @override
  String get paymentSuccessTitle => 'Payment successful';

  @override
  String paymentSuccessBody(String reference) {
    return 'Penalty $reference is now paid. Keep this receipt.';
  }

  @override
  String get paymentFailed => 'The payment was not completed. Try again.';

  @override
  String get paymentPending =>
      'The payment is still pending. Complete it in the checkout page, then check again.';

  @override
  String get receipt => 'Receipt';

  @override
  String get paidAtLabel => 'Paid at';

  @override
  String get methodLabel => 'Method';

  @override
  String get paidOnline => 'Chapa online';

  @override
  String get paidCash => 'Cash at office';

  @override
  String get noPaymentNeeded => 'This penalty is already paid or cancelled.';

  @override
  String get openCheckoutFailed => 'Could not open the Chapa checkout page.';

  @override
  String get completeInBrowser =>
      'Complete the payment in the checkout page, then return here and tap Check payment.';

  @override
  String get annexBNote =>
      'A licence action may apply. Contact the Traffic Police office for details.';

  @override
  String get notesLabel => 'Notes';

  @override
  String get tabLookup => 'Look up';

  @override
  String get tabHistory => 'My penalties';

  @override
  String get tabMessages => 'Messages';

  @override
  String get tabAccount => 'Account';

  @override
  String get historyTitle => 'My penalties';

  @override
  String get paymentHistoryEmpty => 'No penalties yet.';

  @override
  String get messagesTitle => 'SMS messages';

  @override
  String get messagesHint =>
      'In simulation mode, SMS messages sent to your phone number appear here.';

  @override
  String get noMessages => 'No messages yet.';

  @override
  String get simulatedSmsBadge => 'Simulated SMS';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountLanguage => 'App language';

  @override
  String get accountSignedInAs => 'Signed in as';

  @override
  String get accountGuestTitle => 'Sign in for history';

  @override
  String get accountGuestBody =>
      'Create a free account with your phone number to see your penalty history and SMS messages. You can always pay by reference number without signing in.';

  @override
  String get errorNotAuthorized => 'You do not have permission to do this.';

  @override
  String get errorPenaltyNotFound => 'Penalty not found.';

  @override
  String get errorPenaltyNotPayable => 'This penalty is not open for payment.';

  @override
  String get errorPenaltyCancelled => 'This penalty is cancelled.';

  @override
  String get errorInvalidPhone => 'Enter a valid Ethiopian mobile number.';

  @override
  String get errorAmountOutOfRange =>
      'The amount is outside the allowed range for this category.';

  @override
  String get errorChapaInit => 'Could not start the Chapa payment.';

  @override
  String get errorChapaVerify => 'Could not verify the Chapa payment.';

  @override
  String get errorPaymentMismatch => 'The payment does not match the penalty.';

  @override
  String get errorSmsFailed => 'The SMS could not be sent.';

  @override
  String get errorPhoneTaken =>
      'This phone number is already registered. Try signing in.';

  @override
  String get errorPasswordMin => 'Password must have at least 8 characters.';

  @override
  String get errorFullNameRequired => 'Full name is required.';

  @override
  String get errorNetwork => 'No connection. Check the internet and try again.';

  @override
  String get errorUnknown => 'Something went wrong. Try again.';
}
