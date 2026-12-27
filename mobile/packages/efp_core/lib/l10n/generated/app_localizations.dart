import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'EFP Traffic'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Traffic Penalty Management'**
  String get appTagline;

  /// No description provided for @governmentName.
  ///
  /// In en, this message translates to:
  /// **'Ethiopian Federal Police'**
  String get governmentName;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorGeneric;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @amharic.
  ///
  /// In en, this message translates to:
  /// **'አማርኛ'**
  String get amharic;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logout;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get notAvailable;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @discardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this queued penalty? It was not issued and will not be saved.'**
  String get discardConfirm;

  /// No description provided for @selectPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Select payment method'**
  String get selectPaymentMethod;

  /// No description provided for @selectPaymentMethodForAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} ETB with:'**
  String selectPaymentMethodForAmount(String amount);

  /// No description provided for @simulatingPayment.
  ///
  /// In en, this message translates to:
  /// **'Simulating {method} payment...'**
  String simulatingPayment(String method);

  /// No description provided for @simulatedPaymentNote.
  ///
  /// In en, this message translates to:
  /// **'Test mode — no real money is charged.'**
  String get simulatedPaymentNote;

  /// No description provided for @policeLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Officer sign in'**
  String get policeLoginTitle;

  /// No description provided for @policeLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your Police ID and password to issue penalties.'**
  String get policeLoginSubtitle;

  /// No description provided for @policeId.
  ///
  /// In en, this message translates to:
  /// **'Police ID'**
  String get policeId;

  /// No description provided for @policeIdHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. FP-001'**
  String get policeIdHint;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get signingIn;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'The Police ID or password is incorrect.'**
  String get invalidCredentials;

  /// No description provided for @notOfficerAccount.
  ///
  /// In en, this message translates to:
  /// **'This account is not an active Police Officer account.'**
  String get notOfficerAccount;

  /// No description provided for @configMissing.
  ///
  /// In en, this message translates to:
  /// **'Supabase is not configured. Start the app with --dart-define=SUPABASE_URL=... and --dart-define=SUPABASE_ANON_KEY=...'**
  String get configMissing;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Sign in again.'**
  String get sessionExpired;

  /// No description provided for @policeLoginFooter.
  ///
  /// In en, this message translates to:
  /// **'Use the account created by your administrator.'**
  String get policeLoginFooter;

  /// No description provided for @policeHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Officer Dashboard'**
  String get policeHomeTitle;

  /// No description provided for @welcomeOfficer.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String welcomeOfficer(String name);

  /// No description provided for @statIssuedToday.
  ///
  /// In en, this message translates to:
  /// **'Issued today'**
  String get statIssuedToday;

  /// No description provided for @statPendingSync.
  ///
  /// In en, this message translates to:
  /// **'Pending sync'**
  String get statPendingSync;

  /// No description provided for @statMyTotal.
  ///
  /// In en, this message translates to:
  /// **'My total penalties'**
  String get statMyTotal;

  /// No description provided for @newPenaltyManual.
  ///
  /// In en, this message translates to:
  /// **'New penalty'**
  String get newPenaltyManual;

  /// No description provided for @newPenaltyManualHint.
  ///
  /// In en, this message translates to:
  /// **'Enter driver and offence details manually'**
  String get newPenaltyManualHint;

  /// No description provided for @newPenaltyAuto.
  ///
  /// In en, this message translates to:
  /// **'Find driver'**
  String get newPenaltyAuto;

  /// No description provided for @newPenaltyAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Search existing drivers and auto-fill'**
  String get newPenaltyAutoHint;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncing;

  /// No description provided for @syncSummary.
  ///
  /// In en, this message translates to:
  /// **'{synced} synced, {failed} failed'**
  String syncSummary(int synced, int failed);

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @pendingQueueTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending sync'**
  String get pendingQueueTitle;

  /// No description provided for @noPending.
  ///
  /// In en, this message translates to:
  /// **'No pending penalties. Everything is synced.'**
  String get noPending;

  /// No description provided for @recentPenalties.
  ///
  /// In en, this message translates to:
  /// **'Recent penalties'**
  String get recentPenalties;

  /// No description provided for @noRecentPenalties.
  ///
  /// In en, this message translates to:
  /// **'No penalties yet. Create your first penalty.'**
  String get noRecentPenalties;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load data.'**
  String get loadFailed;

  /// No description provided for @pendingBadge.
  ///
  /// In en, this message translates to:
  /// **'Pending sync'**
  String get pendingBadge;

  /// No description provided for @statusIssued.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get statusIssued;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid online'**
  String get statusPaid;

  /// No description provided for @statusPaidPhysical.
  ///
  /// In en, this message translates to:
  /// **'Paid at office'**
  String get statusPaidPhysical;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @queuedSince.
  ///
  /// In en, this message translates to:
  /// **'Saved {time}'**
  String queuedSince(String time);

  /// No description provided for @lastError.
  ///
  /// In en, this message translates to:
  /// **'Last error: {error}'**
  String lastError(String error);

  /// No description provided for @retrySync.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get retrySync;

  /// No description provided for @manualPenaltyTitle.
  ///
  /// In en, this message translates to:
  /// **'New penalty'**
  String get manualPenaltyTitle;

  /// No description provided for @autoPenaltyTitle.
  ///
  /// In en, this message translates to:
  /// **'New penalty — found driver'**
  String get autoPenaltyTitle;

  /// No description provided for @driverSection.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get driverSection;

  /// No description provided for @licenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Licence number'**
  String get licenceNumber;

  /// No description provided for @licenceNumberHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. AA-100001'**
  String get licenceNumberHint;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'09... or 07...'**
  String get phoneHint;

  /// No description provided for @licenceLevel.
  ///
  /// In en, this message translates to:
  /// **'Licence level'**
  String get licenceLevel;

  /// No description provided for @licenceLevelHint.
  ///
  /// In en, this message translates to:
  /// **'Optional, e.g. Automobile Level 3'**
  String get licenceLevelHint;

  /// No description provided for @vehicleType.
  ///
  /// In en, this message translates to:
  /// **'Vehicle type'**
  String get vehicleType;

  /// No description provided for @privateVehicle.
  ///
  /// In en, this message translates to:
  /// **'Private vehicle'**
  String get privateVehicle;

  /// No description provided for @otherVehicle.
  ///
  /// In en, this message translates to:
  /// **'Other vehicle'**
  String get otherVehicle;

  /// No description provided for @smsLanguage.
  ///
  /// In en, this message translates to:
  /// **'SMS language'**
  String get smsLanguage;

  /// No description provided for @penaltySection.
  ///
  /// In en, this message translates to:
  /// **'Penalty'**
  String get penaltySection;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get selectCategory;

  /// No description provided for @offence.
  ///
  /// In en, this message translates to:
  /// **'Offence'**
  String get offence;

  /// No description provided for @selectOffence.
  ///
  /// In en, this message translates to:
  /// **'Select offence'**
  String get selectOffence;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Fine amount (ETB)'**
  String get amount;

  /// No description provided for @defaultFineRange.
  ///
  /// In en, this message translates to:
  /// **'Default ETB {amount} · allowed ETB {min} – {max}'**
  String defaultFineRange(String amount, String min, String max);

  /// No description provided for @penaltyDate.
  ///
  /// In en, this message translates to:
  /// **'Penalty date'**
  String get penaltyDate;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get notesHint;

  /// No description provided for @submitPenalty.
  ///
  /// In en, this message translates to:
  /// **'Issue penalty'**
  String get submitPenalty;

  /// No description provided for @submitting.
  ///
  /// In en, this message translates to:
  /// **'Issuing...'**
  String get submitting;

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all required fields.'**
  String get validationRequired;

  /// No description provided for @validationPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Ethiopian mobile number.'**
  String get validationPhone;

  /// No description provided for @validationAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount between {min} and {max} ETB.'**
  String validationAmount(String min, String max);

  /// No description provided for @validationCategory.
  ///
  /// In en, this message translates to:
  /// **'Select a category and an offence.'**
  String get validationCategory;

  /// No description provided for @offlineQueuedNotice.
  ///
  /// In en, this message translates to:
  /// **'You are offline. The penalty will be saved to the queue and synced when the internet returns.'**
  String get offlineQueuedNotice;

  /// No description provided for @loadCatalogueFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the penalty catalogue.'**
  String get loadCatalogueFailed;

  /// No description provided for @findDriverTitle.
  ///
  /// In en, this message translates to:
  /// **'Find driver'**
  String get findDriverTitle;

  /// No description provided for @findDriverHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, licence number or phone. Then add the offence.'**
  String get findDriverHint;

  /// No description provided for @searchDrivers.
  ///
  /// In en, this message translates to:
  /// **'Search drivers'**
  String get searchDrivers;

  /// No description provided for @searchingDrivers.
  ///
  /// In en, this message translates to:
  /// **'Searching...'**
  String get searchingDrivers;

  /// No description provided for @noDriversFound.
  ///
  /// In en, this message translates to:
  /// **'No drivers found. Use manual entry instead.'**
  String get noDriversFound;

  /// No description provided for @useDriver.
  ///
  /// In en, this message translates to:
  /// **'Use this driver'**
  String get useDriver;

  /// No description provided for @autoFilled.
  ///
  /// In en, this message translates to:
  /// **'Driver details loaded. Add the offence and submit.'**
  String get autoFilled;

  /// No description provided for @searchMinChars.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 characters.'**
  String get searchMinChars;

  /// No description provided for @penaltyIssuedTitle.
  ///
  /// In en, this message translates to:
  /// **'Penalty issued'**
  String get penaltyIssuedTitle;

  /// No description provided for @penaltyIssuedBody.
  ///
  /// In en, this message translates to:
  /// **'Reference {reference} was created and the SMS step ran.'**
  String penaltyIssuedBody(String reference);

  /// No description provided for @queuedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved to offline queue'**
  String get queuedTitle;

  /// No description provided for @queuedBody.
  ///
  /// In en, this message translates to:
  /// **'This penalty was saved on the phone. It will sync automatically and get its reference number when the internet returns.'**
  String get queuedBody;

  /// No description provided for @referenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Reference number'**
  String get referenceNumber;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @driverLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get driverLabel;

  /// No description provided for @smsStatus.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get smsStatus;

  /// No description provided for @smsSimulated.
  ///
  /// In en, this message translates to:
  /// **'Simulated SMS (demo)'**
  String get smsSimulated;

  /// No description provided for @smsSent.
  ///
  /// In en, this message translates to:
  /// **'SMS sent'**
  String get smsSent;

  /// No description provided for @smsFailed.
  ///
  /// In en, this message translates to:
  /// **'SMS could not be sent. You can resend it from the web admin.'**
  String get smsFailed;

  /// No description provided for @annexBWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Annex B action triggered'**
  String get annexBWarningTitle;

  /// No description provided for @annexBWarningBody.
  ///
  /// In en, this message translates to:
  /// **'This driver has reached a licence-action threshold. Inform the driver and follow the Annex B procedure.'**
  String get annexBWarningBody;

  /// No description provided for @issueAnother.
  ///
  /// In en, this message translates to:
  /// **'Issue another'**
  String get issueAnother;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @citizenLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver sign in'**
  String get citizenLoginTitle;

  /// No description provided for @citizenLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your phone number to see your penalty history and messages.'**
  String get citizenLoginSubtitle;

  /// No description provided for @citizenSignInTab.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get citizenSignInTab;

  /// No description provided for @citizenRegisterTab.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get citizenRegisterTab;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerButton;

  /// No description provided for @registering.
  ///
  /// In en, this message translates to:
  /// **'Creating account...'**
  String get registering;

  /// No description provided for @citizenAuthHint.
  ///
  /// In en, this message translates to:
  /// **'You can look up any penalty by reference number without signing in.'**
  String get citizenAuthHint;

  /// No description provided for @passwordMin.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get passwordMin;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the account.'**
  String get registrationFailed;

  /// No description provided for @phoneTaken.
  ///
  /// In en, this message translates to:
  /// **'This phone number is already registered. Try signing in.'**
  String get phoneTaken;

  /// No description provided for @signInToSeeHistory.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your phone number to see your penalties and messages.'**
  String get signInToSeeHistory;

  /// No description provided for @createAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get createAccountPrompt;

  /// No description provided for @haveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get haveAccountPrompt;

  /// No description provided for @welcomeCitizen.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String welcomeCitizen(String name);

  /// No description provided for @notCitizenAccount.
  ///
  /// In en, this message translates to:
  /// **'This account is not a citizen account.'**
  String get notCitizenAccount;

  /// No description provided for @citizenHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'EFP Traffic'**
  String get citizenHomeTitle;

  /// No description provided for @lookupTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay a traffic penalty'**
  String get lookupTitle;

  /// No description provided for @lookupHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the reference number from your SMS to see the fine and pay.'**
  String get lookupHint;

  /// No description provided for @referenceHint.
  ///
  /// In en, this message translates to:
  /// **'ET-TP-2026-000001'**
  String get referenceHint;

  /// No description provided for @lookupButton.
  ///
  /// In en, this message translates to:
  /// **'Look up penalty'**
  String get lookupButton;

  /// No description provided for @lookingUp.
  ///
  /// In en, this message translates to:
  /// **'Looking up...'**
  String get lookingUp;

  /// No description provided for @notFoundReference.
  ///
  /// In en, this message translates to:
  /// **'No penalty was found for this reference number.'**
  String get notFoundReference;

  /// No description provided for @myPenalties.
  ///
  /// In en, this message translates to:
  /// **'My penalties'**
  String get myPenalties;

  /// No description provided for @myOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding: ETB {amount}'**
  String myOutstanding(String amount);

  /// No description provided for @unpaidCount.
  ///
  /// In en, this message translates to:
  /// **'{count} unpaid'**
  String unpaidCount(int count);

  /// No description provided for @noPenalties.
  ///
  /// In en, this message translates to:
  /// **'No penalties found for this phone number.'**
  String get noPenalties;

  /// No description provided for @payNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get payNow;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @penaltyDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Penalty details'**
  String get penaltyDetailsTitle;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @penaltyDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Penalty date'**
  String get penaltyDateLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @offenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Offence'**
  String get offenceLabel;

  /// No description provided for @amountDue.
  ///
  /// In en, this message translates to:
  /// **'Amount due'**
  String get amountDue;

  /// No description provided for @driverName.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get driverName;

  /// No description provided for @licenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Licence number'**
  String get licenceLabel;

  /// No description provided for @payWithChapa.
  ///
  /// In en, this message translates to:
  /// **'Pay with Chapa'**
  String get payWithChapa;

  /// No description provided for @paymentMethodsHint.
  ///
  /// In en, this message translates to:
  /// **'Telebirr · CBE Birr · M-Pesa · Ebirr'**
  String get paymentMethodsHint;

  /// No description provided for @startingPayment.
  ///
  /// In en, this message translates to:
  /// **'Starting payment...'**
  String get startingPayment;

  /// No description provided for @simulatedCheckoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Chapa test payment'**
  String get simulatedCheckoutTitle;

  /// No description provided for @simulatedCheckoutBody.
  ///
  /// In en, this message translates to:
  /// **'Chapa is in simulation mode. Tap the button to simulate a successful payment of ETB {amount}.'**
  String simulatedCheckoutBody(String amount);

  /// No description provided for @paySimulated.
  ///
  /// In en, this message translates to:
  /// **'Pay (simulated)'**
  String get paySimulated;

  /// No description provided for @checkPayment.
  ///
  /// In en, this message translates to:
  /// **'Check payment'**
  String get checkPayment;

  /// No description provided for @checkingPayment.
  ///
  /// In en, this message translates to:
  /// **'Checking payment...'**
  String get checkingPayment;

  /// No description provided for @paymentSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment successful'**
  String get paymentSuccessTitle;

  /// No description provided for @paymentSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'Penalty {reference} is now paid. Keep this receipt.'**
  String paymentSuccessBody(String reference);

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'The payment was not completed. Try again.'**
  String get paymentFailed;

  /// No description provided for @paymentPending.
  ///
  /// In en, this message translates to:
  /// **'The payment is still pending. Complete it in the checkout page, then check again.'**
  String get paymentPending;

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// No description provided for @paidAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid at'**
  String get paidAtLabel;

  /// No description provided for @methodLabel.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get methodLabel;

  /// No description provided for @paidOnline.
  ///
  /// In en, this message translates to:
  /// **'Chapa online'**
  String get paidOnline;

  /// No description provided for @paidCash.
  ///
  /// In en, this message translates to:
  /// **'Cash at office'**
  String get paidCash;

  /// No description provided for @noPaymentNeeded.
  ///
  /// In en, this message translates to:
  /// **'This penalty is already paid or cancelled.'**
  String get noPaymentNeeded;

  /// No description provided for @openCheckoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the Chapa checkout page.'**
  String get openCheckoutFailed;

  /// No description provided for @completeInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Complete the payment in the checkout page, then return here and tap Check payment.'**
  String get completeInBrowser;

  /// No description provided for @annexBNote.
  ///
  /// In en, this message translates to:
  /// **'A licence action may apply. Contact the Traffic Police office for details.'**
  String get annexBNote;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// No description provided for @tabLookup.
  ///
  /// In en, this message translates to:
  /// **'Look up'**
  String get tabLookup;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'My penalties'**
  String get tabHistory;

  /// No description provided for @tabMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get tabMessages;

  /// No description provided for @tabAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get tabAccount;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'My penalties'**
  String get historyTitle;

  /// No description provided for @paymentHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No penalties yet.'**
  String get paymentHistoryEmpty;

  /// No description provided for @messagesTitle.
  ///
  /// In en, this message translates to:
  /// **'SMS messages'**
  String get messagesTitle;

  /// No description provided for @messagesHint.
  ///
  /// In en, this message translates to:
  /// **'In simulation mode, SMS messages sent to your phone number appear here.'**
  String get messagesHint;

  /// No description provided for @noMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet.'**
  String get noMessages;

  /// No description provided for @simulatedSmsBadge.
  ///
  /// In en, this message translates to:
  /// **'Simulated SMS'**
  String get simulatedSmsBadge;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @accountLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get accountLanguage;

  /// No description provided for @accountSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as'**
  String get accountSignedInAs;

  /// No description provided for @accountGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in for history'**
  String get accountGuestTitle;

  /// No description provided for @accountGuestBody.
  ///
  /// In en, this message translates to:
  /// **'Create a free account with your phone number to see your penalty history and SMS messages. You can always pay by reference number without signing in.'**
  String get accountGuestBody;

  /// No description provided for @errorNotAuthorized.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do this.'**
  String get errorNotAuthorized;

  /// No description provided for @errorPenaltyNotFound.
  ///
  /// In en, this message translates to:
  /// **'Penalty not found.'**
  String get errorPenaltyNotFound;

  /// No description provided for @errorPenaltyNotPayable.
  ///
  /// In en, this message translates to:
  /// **'This penalty is not open for payment.'**
  String get errorPenaltyNotPayable;

  /// No description provided for @errorPenaltyCancelled.
  ///
  /// In en, this message translates to:
  /// **'This penalty is cancelled.'**
  String get errorPenaltyCancelled;

  /// No description provided for @errorInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Ethiopian mobile number.'**
  String get errorInvalidPhone;

  /// No description provided for @errorAmountOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'The amount is outside the allowed range for this category.'**
  String get errorAmountOutOfRange;

  /// No description provided for @errorChapaInit.
  ///
  /// In en, this message translates to:
  /// **'Could not start the Chapa payment.'**
  String get errorChapaInit;

  /// No description provided for @errorChapaVerify.
  ///
  /// In en, this message translates to:
  /// **'Could not verify the Chapa payment.'**
  String get errorChapaVerify;

  /// No description provided for @errorPaymentMismatch.
  ///
  /// In en, this message translates to:
  /// **'The payment does not match the penalty.'**
  String get errorPaymentMismatch;

  /// No description provided for @errorSmsFailed.
  ///
  /// In en, this message translates to:
  /// **'The SMS could not be sent.'**
  String get errorSmsFailed;

  /// No description provided for @errorPhoneTaken.
  ///
  /// In en, this message translates to:
  /// **'This phone number is already registered. Try signing in.'**
  String get errorPhoneTaken;

  /// No description provided for @errorPasswordMin.
  ///
  /// In en, this message translates to:
  /// **'Password must have at least 8 characters.'**
  String get errorPasswordMin;

  /// No description provided for @errorFullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required.'**
  String get errorFullNameRequired;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check the internet and try again.'**
  String get errorNetwork;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorUnknown;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
