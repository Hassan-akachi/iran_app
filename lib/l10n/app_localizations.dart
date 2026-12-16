import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
    Locale('ar'),
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Ìran'**
  String get appName;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @wakingServer.
  ///
  /// In en, this message translates to:
  /// **'Waking up the server…'**
  String get wakingServer;

  /// No description provided for @wakingServerLong.
  ///
  /// In en, this message translates to:
  /// **'Waking up the server… this can take up to a minute.'**
  String get wakingServerLong;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Your family’s lineage, memories and history'**
  String get tagline;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @yourNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Tolulope Ogunleye'**
  String get yourNameHint;

  /// No description provided for @enterYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterYourName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get enterValidEmail;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @atLeast8.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get atLeast8;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPassword;

  /// No description provided for @acceptTermsError.
  ///
  /// In en, this message translates to:
  /// **'Please accept the Terms of Use and Privacy Policy to create an account.'**
  String get acceptTermsError;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @createAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAnAccount;

  /// No description provided for @useDemo.
  ///
  /// In en, this message translates to:
  /// **'Use the demo family'**
  String get useDemo;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get termsOfUse;

  /// No description provided for @agreePrefix.
  ///
  /// In en, this message translates to:
  /// **'I’m 18 or older (or have a parent’s or guardian’s permission) and I agree to the '**
  String get agreePrefix;

  /// No description provided for @agreeAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get agreeAnd;

  /// No description provided for @ourTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Our Terms and Privacy Policy'**
  String get ourTermsTitle;

  /// No description provided for @ourTermsBody.
  ///
  /// In en, this message translates to:
  /// **'Before you continue, please read and accept them. In short: your family’s information is private to your family, health records follow the privacy you choose, we never sell your data, and you can ask us to correct or delete it at any time.'**
  String get ourTermsBody;

  /// No description provided for @healthConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Storing health information'**
  String get healthConsentTitle;

  /// No description provided for @healthConsentBody.
  ///
  /// In en, this message translates to:
  /// **'Health information is sensitive. To add it, we need your permission to store it.\n\n• You choose who sees each record: only you, close family, or the whole family.\n• It is never sold or used for advertising, and never included in exports.\n• Ìran is not medical advice.\n• You can withdraw this permission any time in Settings.'**
  String get healthConsentBody;

  /// No description provided for @readPrivacySection5.
  ///
  /// In en, this message translates to:
  /// **'Read the Privacy Policy (section 5)'**
  String get readPrivacySection5;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @iAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree'**
  String get iAgree;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @followPhone.
  ///
  /// In en, this message translates to:
  /// **'Same as my phone'**
  String get followPhone;

  /// No description provided for @relationshipWords.
  ///
  /// In en, this message translates to:
  /// **'Relationship words'**
  String get relationshipWords;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @remindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Birthdays, anniversaries and events'**
  String get remindersSubtitle;

  /// No description provided for @helpFaqs.
  ///
  /// In en, this message translates to:
  /// **'Help & FAQs'**
  String get helpFaqs;

  /// No description provided for @helpFaqsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adding relatives, joining a family, claiming your profile…'**
  String get helpFaqsSubtitle;

  /// No description provided for @replayTour.
  ///
  /// In en, this message translates to:
  /// **'Replay the app tour'**
  String get replayTour;

  /// No description provided for @replayTourSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The guided tour plays next time you open a family'**
  String get replayTourSubtitle;

  /// No description provided for @replayTourDone.
  ///
  /// In en, this message translates to:
  /// **'Done. Open any family to see the tour again.'**
  String get replayTourDone;

  /// No description provided for @privacyLegal.
  ///
  /// In en, this message translates to:
  /// **'Privacy & legal'**
  String get privacyLegal;

  /// No description provided for @allowHealth.
  ///
  /// In en, this message translates to:
  /// **'Allow storing my health information'**
  String get allowHealth;

  /// No description provided for @allowHealthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Needed to add health records. Turning it off keeps existing records until you delete them, but no new ones can be added.'**
  String get allowHealthSubtitle;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @server.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get server;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @deleteMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteMyAccount;

  /// No description provided for @englishOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Health history, GEDCOM import and export, print options, help articles and the legal documents are in English for now.'**
  String get englishOnlyNote;

  /// No description provided for @remindersMaster.
  ///
  /// In en, this message translates to:
  /// **'Birthday, anniversary and event reminders'**
  String get remindersMaster;

  /// No description provided for @remindAhead.
  ///
  /// In en, this message translates to:
  /// **'Remind me ahead'**
  String get remindAhead;

  /// No description provided for @remindAheadSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You always get one on the day too'**
  String get remindAheadSubtitle;

  /// No description provided for @daysBefore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Only on the day} =1{1 day before} other{{count} days before}}'**
  String daysBefore(int count);

  /// No description provided for @remindAt.
  ///
  /// In en, this message translates to:
  /// **'At'**
  String get remindAt;

  /// No description provided for @timeZone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get timeZone;

  /// No description provided for @usePhoneZone.
  ///
  /// In en, this message translates to:
  /// **'Use this phone’s: {zone}'**
  String usePhoneZone(String zone);

  /// No description provided for @matchesPhone.
  ///
  /// In en, this message translates to:
  /// **'Matches this phone'**
  String get matchesPhone;

  /// No description provided for @emailHeading.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailHeading;

  /// No description provided for @emailReminders.
  ///
  /// In en, this message translates to:
  /// **'Email me reminders too'**
  String get emailReminders;

  /// No description provided for @emailRemindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The same reminders, also sent to your email address'**
  String get emailRemindersSubtitle;

  /// No description provided for @weeklyDigest.
  ///
  /// In en, this message translates to:
  /// **'Weekly family digest'**
  String get weeklyDigest;

  /// No description provided for @weeklyDigestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sunday evening: what’s coming up, new memories and new relatives'**
  String get weeklyDigestSubtitle;

  /// No description provided for @sendTest.
  ///
  /// In en, this message translates to:
  /// **'Send me a test notification'**
  String get sendTest;

  /// No description provided for @remindersWhere.
  ///
  /// In en, this message translates to:
  /// **'Reminders go to every phone you’re logged in on, and to your inbox.'**
  String get remindersWhere;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted. Ó dàbọ̀.'**
  String get accountDeleted;

  /// No description provided for @cantBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This can’t be undone.'**
  String get cantBeUndone;

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get deleted;

  /// No description provided for @kept.
  ///
  /// In en, this message translates to:
  /// **'Kept'**
  String get kept;

  /// No description provided for @delAccountData.
  ///
  /// In en, this message translates to:
  /// **'Your account, sign-in, devices, notifications and settings.'**
  String get delAccountData;

  /// No description provided for @delYourContent.
  ///
  /// In en, this message translates to:
  /// **'Memories, events and health records you added, with their photos, videos and voice notes.'**
  String get delYourContent;

  /// No description provided for @delYourHealth.
  ///
  /// In en, this message translates to:
  /// **'Health records on your own profile, whoever added them.'**
  String get delYourHealth;

  /// No description provided for @delSoleFamilies.
  ///
  /// In en, this message translates to:
  /// **'Any family where you are the only member, with everything in it.'**
  String get delSoleFamilies;

  /// No description provided for @keptProfile.
  ///
  /// In en, this message translates to:
  /// **'Your profile on each family tree, no longer linked to you. Relatives built the tree together; a family admin can edit or remove it.'**
  String get keptProfile;

  /// No description provided for @keptFamilies.
  ///
  /// In en, this message translates to:
  /// **'Families with other members carry on. If you are the Owner, the longest-serving admin (or member) becomes Owner.'**
  String get keptFamilies;

  /// No description provided for @readPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Read the Privacy Policy'**
  String get readPrivacy;

  /// No description provided for @yourPassword.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get yourPassword;

  /// No description provided for @typeToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Type {word} to confirm'**
  String typeToConfirm(String word);

  /// No description provided for @deleteForGood.
  ///
  /// In en, this message translates to:
  /// **'Delete my account for good'**
  String get deleteForGood;

  /// No description provided for @exportFirst.
  ///
  /// In en, this message translates to:
  /// **'Rather keep your memories? Export your family tree first from the family’s ⓘ menu → GEDCOM.'**
  String get exportFirst;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Settings & help'**
  String get settingsHelp;

  /// No description provided for @family.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get family;

  /// No description provided for @yourFamilies.
  ///
  /// In en, this message translates to:
  /// **'Your families'**
  String get yourFamilies;

  /// No description provided for @atAGlance.
  ///
  /// In en, this message translates to:
  /// **'At a glance'**
  String get atAGlance;

  /// No description provided for @startNewTree.
  ///
  /// In en, this message translates to:
  /// **'Start a new family tree'**
  String get startNewTree;

  /// No description provided for @joinWithCode.
  ///
  /// In en, this message translates to:
  /// **'Join with an invite code'**
  String get joinWithCode;

  /// No description provided for @inviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCode;

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @inviteStatus.
  ///
  /// In en, this message translates to:
  /// **'This invite is {status}.'**
  String inviteStatus(String status);

  /// No description provided for @inviteExpired.
  ///
  /// In en, this message translates to:
  /// **'expired'**
  String get inviteExpired;

  /// No description provided for @inviteUsedUp.
  ///
  /// In en, this message translates to:
  /// **'used up'**
  String get inviteUsedUp;

  /// No description provided for @inviteRevoked.
  ///
  /// In en, this message translates to:
  /// **'revoked'**
  String get inviteRevoked;

  /// No description provided for @joinFamilyQ.
  ///
  /// In en, this message translates to:
  /// **'Join {family}?'**
  String joinFamilyQ(String family);

  /// No description provided for @joinAs.
  ///
  /// In en, this message translates to:
  /// **'You’ll join as {role}.'**
  String joinAs(String role);

  /// No description provided for @joinAsLinked.
  ///
  /// In en, this message translates to:
  /// **'You’ll join as {role}, linked to {person} on the tree.'**
  String joinAsLinked(String role, String person);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @welcomeLinked.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the {family}! You’re already linked to your profile on the tree.'**
  String welcomeLinked(String family);

  /// No description provided for @welcomeClaim.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the {family}! Find yourself on the tree, tap your card and choose “This is me”.'**
  String welcomeClaim(String family);

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleEditor.
  ///
  /// In en, this message translates to:
  /// **'Editor'**
  String get roleEditor;

  /// No description provided for @roleContributor.
  ///
  /// In en, this message translates to:
  /// **'Contributor'**
  String get roleContributor;

  /// No description provided for @roleViewer.
  ///
  /// In en, this message translates to:
  /// **'Viewer'**
  String get roleViewer;

  /// No description provided for @welcomeToIran.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Ìran'**
  String get welcomeToIran;

  /// No description provided for @welcomeName.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}!'**
  String welcomeName(String name);

  /// No description provided for @familyAlreadyOn.
  ///
  /// In en, this message translates to:
  /// **'Is your family already on Ìran?'**
  String get familyAlreadyOn;

  /// No description provided for @step1Title.
  ///
  /// In en, this message translates to:
  /// **'Get an invite code'**
  String get step1Title;

  /// No description provided for @step1Body.
  ///
  /// In en, this message translates to:
  /// **'Ask a relative who manages your family on Ìran to send you a code, like K7MQ-4XPA.'**
  String get step1Body;

  /// No description provided for @step2Title.
  ///
  /// In en, this message translates to:
  /// **'Join the family'**
  String get step2Title;

  /// No description provided for @step2Body.
  ///
  /// In en, this message translates to:
  /// **'Tap “Join with a code” below and enter it.'**
  String get step2Body;

  /// No description provided for @step3Title.
  ///
  /// In en, this message translates to:
  /// **'Claim your profile'**
  String get step3Title;

  /// No description provided for @step3Body.
  ///
  /// In en, this message translates to:
  /// **'Relatives may have added you already. Tap your card on the tree and choose “This is me”.'**
  String get step3Body;

  /// No description provided for @joinWithCodeShort.
  ///
  /// In en, this message translates to:
  /// **'Join with a code'**
  String get joinWithCodeShort;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @thenInvite.
  ///
  /// In en, this message translates to:
  /// **'Then invite relatives from the family’s ⓘ menu.'**
  String get thenInvite;

  /// No description provided for @stepJoinOrStart.
  ///
  /// In en, this message translates to:
  /// **'Join or start a family'**
  String get stepJoinOrStart;

  /// No description provided for @stepClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim your profile with “This is me”'**
  String get stepClaim;

  /// No description provided for @stepWords.
  ///
  /// In en, this message translates to:
  /// **'Choose your relationship words'**
  String get stepWords;

  /// No description provided for @comingUp.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get comingUp;

  /// No description provided for @next30.
  ///
  /// In en, this message translates to:
  /// **'next 30 days'**
  String get next30;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @nothingSoon.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the next 30 days. Birthdays show here once relatives have birth dates.'**
  String get nothingSoon;

  /// No description provided for @gettingStarted.
  ///
  /// In en, this message translates to:
  /// **'Getting started'**
  String get gettingStarted;

  /// No description provided for @xOfY.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String xOfY(int done, int total);

  /// No description provided for @gettingStartedHint.
  ///
  /// In en, this message translates to:
  /// **'Settings has relationship words; tap your card on a tree for “This is me”.'**
  String get gettingStartedHint;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @inDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{In 1 day} other{In {count} days}}'**
  String inDays(int count);

  /// No description provided for @yourRole.
  ///
  /// In en, this message translates to:
  /// **'Your role: {role}'**
  String yourRole(String role);

  /// No description provided for @inviteRelative.
  ///
  /// In en, this message translates to:
  /// **'Invite a relative'**
  String get inviteRelative;

  /// No description provided for @editFamilyDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit family details'**
  String get editFamilyDetails;

  /// No description provided for @familyDues.
  ///
  /// In en, this message translates to:
  /// **'Family dues'**
  String get familyDues;

  /// No description provided for @familyBookMenu.
  ///
  /// In en, this message translates to:
  /// **'Family book (printable PDF)'**
  String get familyBookMenu;

  /// No description provided for @relationshipWordsMenu.
  ///
  /// In en, this message translates to:
  /// **'Relationship words (Yorùbá, Igbo, Hausa…)'**
  String get relationshipWordsMenu;

  /// No description provided for @gedcomMenu.
  ///
  /// In en, this message translates to:
  /// **'Import & export (GEDCOM)'**
  String get gedcomMenu;

  /// No description provided for @familyDetails.
  ///
  /// In en, this message translates to:
  /// **'Family details'**
  String get familyDetails;

  /// No description provided for @navTree.
  ///
  /// In en, this message translates to:
  /// **'Tree'**
  String get navTree;

  /// No description provided for @navMemories.
  ///
  /// In en, this message translates to:
  /// **'Memories'**
  String get navMemories;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get navMap;

  /// No description provided for @tourTreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your family tree'**
  String get tourTreeTitle;

  /// No description provided for @tourTreeBody.
  ///
  /// In en, this message translates to:
  /// **'Pinch or scroll to zoom, and drag to move around. Parents sit above their children; ochre lines join couples.'**
  String get tourTreeBody;

  /// No description provided for @tourYouTitle.
  ///
  /// In en, this message translates to:
  /// **'This is you'**
  String get tourYouTitle;

  /// No description provided for @tourAnyoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap anyone'**
  String get tourAnyoneTitle;

  /// No description provided for @tourYouBody.
  ///
  /// In en, this message translates to:
  /// **'Tap any card for that person’s details, photos, memories and health history. Ìran also tells you how you’re related.'**
  String get tourYouBody;

  /// No description provided for @tourAnyoneBody.
  ///
  /// In en, this message translates to:
  /// **'Tap a card to see their details. If you’re already on the tree, tap your own card and choose “This is me” to link your account.'**
  String get tourAnyoneBody;

  /// No description provided for @tourSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Find anyone'**
  String get tourSearchTitle;

  /// No description provided for @tourSearchBody.
  ///
  /// In en, this message translates to:
  /// **'Search by name, maiden name or hometown (tone marks optional), and filter by generation, living or deceased, or your direct line.'**
  String get tourSearchBody;

  /// No description provided for @tourControlsTitle.
  ///
  /// In en, this message translates to:
  /// **'Zoom, fit and print'**
  String get tourControlsTitle;

  /// No description provided for @tourControlsBody.
  ///
  /// In en, this message translates to:
  /// **'Fit the whole tree on screen, print it or save it as a PDF, and jump back to yourself.'**
  String get tourControlsBody;

  /// No description provided for @tourNavTitle.
  ///
  /// In en, this message translates to:
  /// **'Memories, calendar and map'**
  String get tourNavTitle;

  /// No description provided for @tourNavBody.
  ///
  /// In en, this message translates to:
  /// **'Old photos, videos and voice notes live in Memories. Birthdays and family events are in the Calendar. The Map shows how the family spread from its roots.'**
  String get tourNavBody;

  /// No description provided for @tourInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Family details'**
  String get tourInfoTitle;

  /// No description provided for @tourInfoBody.
  ///
  /// In en, this message translates to:
  /// **'The family’s story, inviting relatives, and importing or exporting the tree. Help & FAQs are in Settings whenever you need them.'**
  String get tourInfoBody;

  /// No description provided for @tourCount.
  ///
  /// In en, this message translates to:
  /// **'{index} OF {total}'**
  String tourCount(int index, int total);

  /// No description provided for @closeTour.
  ///
  /// In en, this message translates to:
  /// **'Close the tour'**
  String get closeTour;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @letsGo.
  ///
  /// In en, this message translates to:
  /// **'Let’s go'**
  String get letsGo;

  /// No description provided for @startYourTree.
  ///
  /// In en, this message translates to:
  /// **'Start your tree'**
  String get startYourTree;

  /// No description provided for @startYourTreeBody.
  ///
  /// In en, this message translates to:
  /// **'Add anyone: yourself, a grandparent, or an ancestor who never had a phone. Relatives can claim their own profile when they join.'**
  String get startYourTreeBody;

  /// No description provided for @addFirstPerson.
  ///
  /// In en, this message translates to:
  /// **'Add the first person'**
  String get addFirstPerson;

  /// No description provided for @askEditor.
  ///
  /// In en, this message translates to:
  /// **'Ask an editor to add people.'**
  String get askEditor;

  /// No description provided for @areYou.
  ///
  /// In en, this message translates to:
  /// **'Are you {name}?'**
  String areYou(String name);

  /// No description provided for @claimBody.
  ///
  /// In en, this message translates to:
  /// **'Your account will be linked to this profile. Your card will show “You”, and the app can tell you how you’re related to everyone. Each profile can be claimed by one account.'**
  String get claimBody;

  /// No description provided for @yesThisIsMe.
  ///
  /// In en, this message translates to:
  /// **'Yes, this is me'**
  String get yesThisIsMe;

  /// No description provided for @linkedAs.
  ///
  /// In en, this message translates to:
  /// **'Linked! You are {name} on this tree.'**
  String linkedAs(String name);

  /// No description provided for @zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;

  /// No description provided for @zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// No description provided for @fitTree.
  ///
  /// In en, this message translates to:
  /// **'Fit tree'**
  String get fitTree;

  /// No description provided for @printPdf.
  ///
  /// In en, this message translates to:
  /// **'Print or save as PDF'**
  String get printPdf;

  /// No description provided for @me.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get me;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, maiden name, hometown…'**
  String get searchHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search and filters'**
  String get clearSearch;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @noOneMatchesHint.
  ///
  /// In en, this message translates to:
  /// **'No one matches. Try a first name, maiden name or hometown.'**
  String get noOneMatchesHint;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noMatches;

  /// No description provided for @matchCursor.
  ///
  /// In en, this message translates to:
  /// **'{index} of {count, plural, =1{1 match} other{{count} matches}}'**
  String matchCursor(int index, int count);

  /// No description provided for @xOfPeople.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total} people'**
  String xOfPeople(int shown, int total);

  /// No description provided for @previousMatch.
  ///
  /// In en, this message translates to:
  /// **'Previous match'**
  String get previousMatch;

  /// No description provided for @nextMatch.
  ///
  /// In en, this message translates to:
  /// **'Next match'**
  String get nextMatch;

  /// No description provided for @filterTree.
  ///
  /// In en, this message translates to:
  /// **'Filter the tree'**
  String get filterTree;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @everyone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get everyone;

  /// No description provided for @living.
  ///
  /// In en, this message translates to:
  /// **'Living'**
  String get living;

  /// No description provided for @deceased.
  ///
  /// In en, this message translates to:
  /// **'Deceased'**
  String get deceased;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @generation.
  ///
  /// In en, this message translates to:
  /// **'Generation'**
  String get generation;

  /// No description provided for @genEldest.
  ///
  /// In en, this message translates to:
  /// **'1st (eldest)'**
  String get genEldest;

  /// No description provided for @genN.
  ///
  /// In en, this message translates to:
  /// **'{n}th'**
  String genN(int n);

  /// No description provided for @myLineOnly.
  ///
  /// In en, this message translates to:
  /// **'Only my direct line'**
  String get myLineOnly;

  /// No description provided for @myLineOnlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'You, your parents, grandparents… and your children, grandchildren…'**
  String get myLineOnlySubtitle;

  /// No description provided for @noOneMatches.
  ///
  /// In en, this message translates to:
  /// **'No one matches'**
  String get noOneMatches;

  /// No description provided for @showPeople.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 person} other{Show {count} people}}'**
  String showPeople(int count);

  /// No description provided for @lifeBorn.
  ///
  /// In en, this message translates to:
  /// **'{name} was born'**
  String lifeBorn(String name);

  /// No description provided for @lifeMarried.
  ///
  /// In en, this message translates to:
  /// **'Married {name}'**
  String lifeMarried(String name);

  /// No description provided for @lifeChildBorn.
  ///
  /// In en, this message translates to:
  /// **'{gender, select, MALE{Son} FEMALE{Daughter} other{Child}} {name} was born'**
  String lifeChildBorn(String gender, String name);

  /// No description provided for @lifeGrandchildBorn.
  ///
  /// In en, this message translates to:
  /// **'{gender, select, MALE{Grandson} FEMALE{Granddaughter} other{Grandchild}} {name} was born'**
  String lifeGrandchildBorn(String gender, String name);

  /// No description provided for @lifeLostParent.
  ///
  /// In en, this message translates to:
  /// **'{gender, select, MALE{Father} FEMALE{Mother} other{Parent}} {name} passed away'**
  String lifeLostParent(String gender, String name);

  /// No description provided for @lifeLostSpouse.
  ///
  /// In en, this message translates to:
  /// **'{gender, select, MALE{Husband} FEMALE{Wife} other{Spouse}} {name} passed away'**
  String lifeLostSpouse(String gender, String name);

  /// No description provided for @lifeLostChild.
  ///
  /// In en, this message translates to:
  /// **'{gender, select, MALE{Son} FEMALE{Daughter} other{Child}} {name} passed away'**
  String lifeLostChild(String gender, String name);

  /// No description provided for @lifeDied.
  ///
  /// In en, this message translates to:
  /// **'{name} passed away'**
  String lifeDied(String name);

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @tabLife.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get tabLife;

  /// No description provided for @personsLife.
  ///
  /// In en, this message translates to:
  /// **'{name}’s life'**
  String personsLife(String name);

  /// No description provided for @lifeBuiltFrom.
  ///
  /// In en, this message translates to:
  /// **'Built from the family tree and the memories relatives have shared.'**
  String get lifeBuiltFrom;

  /// No description provided for @loadingMemories.
  ///
  /// In en, this message translates to:
  /// **'Loading memories…'**
  String get loadingMemories;

  /// No description provided for @lifeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet. Add a birth date, relatives or a memory to start their story.'**
  String get lifeEmpty;

  /// No description provided for @recent50.
  ///
  /// In en, this message translates to:
  /// **'Showing the 50 most recent memories. See Memories for the rest.'**
  String get recent50;

  /// No description provided for @voiceNote.
  ///
  /// In en, this message translates to:
  /// **'Voice note'**
  String get voiceNote;

  /// No description provided for @sharedBy.
  ///
  /// In en, this message translates to:
  /// **'Shared by {name}'**
  String sharedBy(String name);

  /// No description provided for @calledName.
  ///
  /// In en, this message translates to:
  /// **'Called “{name}”'**
  String calledName(String name);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @thisIsMe.
  ///
  /// In en, this message translates to:
  /// **'This is me'**
  String get thisIsMe;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @inviteToClaim.
  ///
  /// In en, this message translates to:
  /// **'Invite to claim'**
  String get inviteToClaim;

  /// No description provided for @addRelativeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add a relative'**
  String get addRelativeTooltip;

  /// No description provided for @addRelative.
  ///
  /// In en, this message translates to:
  /// **'Add relative'**
  String get addRelative;

  /// No description provided for @addParent.
  ///
  /// In en, this message translates to:
  /// **'Add parent'**
  String get addParent;

  /// No description provided for @addChild.
  ///
  /// In en, this message translates to:
  /// **'Add child'**
  String get addChild;

  /// No description provided for @addSpouse.
  ///
  /// In en, this message translates to:
  /// **'Add spouse'**
  String get addSpouse;

  /// No description provided for @addSibling.
  ///
  /// In en, this message translates to:
  /// **'Add sibling'**
  String get addSibling;

  /// No description provided for @fullPage.
  ///
  /// In en, this message translates to:
  /// **'Full page & life timeline'**
  String get fullPage;

  /// No description provided for @healthHistory.
  ///
  /// In en, this message translates to:
  /// **'Health history'**
  String get healthHistory;

  /// No description provided for @healthMine.
  ///
  /// In en, this message translates to:
  /// **'Genotype, conditions, allergies. You choose who sees each one'**
  String get healthMine;

  /// No description provided for @healthTheirs.
  ///
  /// In en, this message translates to:
  /// **'What {name}’s family has shared with you'**
  String healthTheirs(String name);

  /// No description provided for @oriki.
  ///
  /// In en, this message translates to:
  /// **'Oríkì'**
  String get oriki;

  /// No description provided for @lifeStory.
  ///
  /// In en, this message translates to:
  /// **'Life story'**
  String get lifeStory;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @tapToCall.
  ///
  /// In en, this message translates to:
  /// **'Tap to call'**
  String get tapToCall;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in maps'**
  String get openInMaps;

  /// No description provided for @memories.
  ///
  /// In en, this message translates to:
  /// **'Memories'**
  String get memories;

  /// No description provided for @youChip.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youChip;

  /// No description provided for @rememberedChip.
  ///
  /// In en, this message translates to:
  /// **'Remembered'**
  String get rememberedChip;

  /// No description provided for @dateUnknown.
  ///
  /// In en, this message translates to:
  /// **'Date unknown'**
  String get dateUnknown;

  /// No description provided for @factBorn.
  ///
  /// In en, this message translates to:
  /// **'Born'**
  String get factBorn;

  /// No description provided for @factDied.
  ///
  /// In en, this message translates to:
  /// **'Died'**
  String get factDied;

  /// No description provided for @factPlaceOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Place of birth'**
  String get factPlaceOfBirth;

  /// No description provided for @factHometown.
  ///
  /// In en, this message translates to:
  /// **'Hometown'**
  String get factHometown;

  /// No description provided for @factLivesIn.
  ///
  /// In en, this message translates to:
  /// **'Lives in'**
  String get factLivesIn;

  /// No description provided for @factLastLivedIn.
  ///
  /// In en, this message translates to:
  /// **'Last lived in'**
  String get factLastLivedIn;

  /// No description provided for @factOccupation.
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get factOccupation;

  /// No description provided for @factEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get factEducation;

  /// No description provided for @noMemoriesYet.
  ///
  /// In en, this message translates to:
  /// **'No memories yet.'**
  String get noMemoriesYet;

  /// No description provided for @addMemory.
  ///
  /// In en, this message translates to:
  /// **'Add memory'**
  String get addMemory;

  /// No description provided for @generations.
  ///
  /// In en, this message translates to:
  /// **'Generations'**
  String get generations;

  /// No description provided for @wholeFamily.
  ///
  /// In en, this message translates to:
  /// **'Whole family'**
  String get wholeFamily;

  /// No description provided for @personal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get personal;

  /// No description provided for @noMemoriesHere.
  ///
  /// In en, this message translates to:
  /// **'No memories here yet.'**
  String get noMemoriesHere;

  /// No description provided for @genShort.
  ///
  /// In en, this message translates to:
  /// **'Gen {n}'**
  String genShort(int n);

  /// No description provided for @playVideo.
  ///
  /// In en, this message translates to:
  /// **'Play video'**
  String get playVideo;

  /// No description provided for @voiceNoteN.
  ///
  /// In en, this message translates to:
  /// **'Voice note {n}'**
  String voiceNoteN(int n);

  /// No description provided for @addedBy.
  ///
  /// In en, this message translates to:
  /// **'Added by {name}'**
  String addedBy(String name);

  /// No description provided for @chooseVideo.
  ///
  /// In en, this message translates to:
  /// **'Choose a video'**
  String get chooseVideo;

  /// No description provided for @recordVideo.
  ///
  /// In en, this message translates to:
  /// **'Record a video (up to 3 minutes)'**
  String get recordVideo;

  /// No description provided for @voice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get voice;

  /// No description provided for @uploadingItem.
  ///
  /// In en, this message translates to:
  /// **'Uploading {what} {index} of {total}…'**
  String uploadingItem(String what, int index, int total);

  /// No description provided for @uploadingVideoPct.
  ///
  /// In en, this message translates to:
  /// **'Uploading video {index} of {total}… {percent}%'**
  String uploadingVideoPct(int index, int total, int percent);

  /// No description provided for @kindPhoto.
  ///
  /// In en, this message translates to:
  /// **'photo'**
  String get kindPhoto;

  /// No description provided for @kindVideo.
  ///
  /// In en, this message translates to:
  /// **'video'**
  String get kindVideo;

  /// No description provided for @kindVoiceNote.
  ///
  /// In en, this message translates to:
  /// **'voice note'**
  String get kindVoiceNote;

  /// No description provided for @tagSomeone.
  ///
  /// In en, this message translates to:
  /// **'Tag at least one person for a personal memory.'**
  String get tagSomeone;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @people.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get people;

  /// No description provided for @generationN.
  ///
  /// In en, this message translates to:
  /// **'Generation {n}'**
  String generationN(int n);

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @giveTitle.
  ///
  /// In en, this message translates to:
  /// **'Give it a title'**
  String get giveTitle;

  /// No description provided for @theStory.
  ///
  /// In en, this message translates to:
  /// **'The story'**
  String get theStory;

  /// No description provided for @place.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get place;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @mediaHeading.
  ///
  /// In en, this message translates to:
  /// **'Photos, videos and voice notes'**
  String get mediaHeading;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// No description provided for @uploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get uploaded;

  /// No description provided for @mediaHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a photo to change it, or a voice note to listen. Everything uploads when you tap Save.'**
  String get mediaHint;

  /// No description provided for @whoAbout.
  ///
  /// In en, this message translates to:
  /// **'Who is this memory about?'**
  String get whoAbout;

  /// No description provided for @whoIn.
  ///
  /// In en, this message translates to:
  /// **'Who is in it? (optional)'**
  String get whoIn;

  /// No description provided for @addEvent.
  ///
  /// In en, this message translates to:
  /// **'Add event'**
  String get addEvent;

  /// No description provided for @calendarEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Add birth dates and wedding dates on the tree, and they appear here automatically.'**
  String get calendarEmpty;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String daysAgo(int count);

  /// No description provided for @nextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @inWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{In 1 week} other{In {count} weeks}}'**
  String inWeeks(int count);

  /// No description provided for @mapTitle.
  ///
  /// In en, this message translates to:
  /// **'Your family on the map'**
  String get mapTitle;

  /// No description provided for @mapLocating.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Locating 1 place ({names}). Check back in a minute.} other{Locating {count} places ({names}). Check back in a minute.}}'**
  String mapLocating(int count, String names);

  /// No description provided for @mapEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add a hometown, place of birth and “Lives in” town to people’s profiles, and Ìran will draw how your family spread, from your roots to wherever everyone is now.'**
  String get mapEmpty;

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkAgain;

  /// No description provided for @howSpread.
  ///
  /// In en, this message translates to:
  /// **'How the {family} spread'**
  String howSpread(String family);

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @playGenerations.
  ///
  /// In en, this message translates to:
  /// **'Play the generations'**
  String get playGenerations;

  /// No description provided for @allGenerations.
  ///
  /// In en, this message translates to:
  /// **'All generations'**
  String get allGenerations;

  /// No description provided for @upToGeneration.
  ///
  /// In en, this message translates to:
  /// **'Up to generation {n}'**
  String upToGeneration(int n);

  /// No description provided for @familyRoots.
  ///
  /// In en, this message translates to:
  /// **'Family roots'**
  String get familyRoots;

  /// No description provided for @bornHere.
  ///
  /// In en, this message translates to:
  /// **'Born here'**
  String get bornHere;

  /// No description provided for @livesHere.
  ///
  /// In en, this message translates to:
  /// **'Lives here'**
  String get livesHere;

  /// No description provided for @lastLivedHere.
  ///
  /// In en, this message translates to:
  /// **'Last lived here'**
  String get lastLivedHere;

  /// No description provided for @moves.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get moves;

  /// No description provided for @noMoves.
  ///
  /// In en, this message translates to:
  /// **'No moves yet: everyone shown lives where the family is from.'**
  String get noMoves;

  /// No description provided for @nPeople.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String nPeople(int count);

  /// No description provided for @stillLocating.
  ///
  /// In en, this message translates to:
  /// **'Still locating: {names}. Pull back in a minute.'**
  String stillLocating(String names);

  /// No description provided for @couldntFind.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t find: {names}. Check the spelling, or add the state or country.'**
  String couldntFind(String names);

  /// No description provided for @tributeTo.
  ///
  /// In en, this message translates to:
  /// **'A tribute to {name}'**
  String tributeTo(String name);

  /// No description provided for @tributeHint.
  ///
  /// In en, this message translates to:
  /// **'A memory, a prayer, what they taught you…'**
  String get tributeHint;

  /// No description provided for @post.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get post;

  /// No description provided for @rememberingName.
  ///
  /// In en, this message translates to:
  /// **'Remembering {name}'**
  String rememberingName(String name);

  /// No description provided for @couldntLoadTributes.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load tributes: {error}'**
  String couldntLoadTributes(String error);

  /// No description provided for @firstCandle.
  ///
  /// In en, this message translates to:
  /// **'Be the first to light a candle for {name}.'**
  String firstCandle(String name);

  /// No description provided for @candlesLit.
  ///
  /// In en, this message translates to:
  /// **'{candles, plural, =1{1 candle} other{{candles} candles}} lit by {lighters, plural, =1{1 relative} other{{lighters} relatives}}'**
  String candlesLit(int candles, int lighters);

  /// No description provided for @litToday.
  ///
  /// In en, this message translates to:
  /// **'You lit one today'**
  String get litToday;

  /// No description provided for @lightCandle.
  ///
  /// In en, this message translates to:
  /// **'Light a candle'**
  String get lightCandle;

  /// No description provided for @writeTribute.
  ///
  /// In en, this message translates to:
  /// **'Write a tribute'**
  String get writeTribute;

  /// No description provided for @removeTribute.
  ///
  /// In en, this message translates to:
  /// **'Remove tribute'**
  String get removeTribute;

  /// No description provided for @showAllTributes.
  ///
  /// In en, this message translates to:
  /// **'Show all {count} tributes'**
  String showAllTributes(int count);

  /// No description provided for @newDues.
  ///
  /// In en, this message translates to:
  /// **'New dues'**
  String get newDues;

  /// No description provided for @duesEmptyAdmin.
  ///
  /// In en, this message translates to:
  /// **'No dues yet. Start one for a reunion, a burial, school fees support or a family project: choose who’s expected to pay and record payments as they come in.'**
  String get duesEmptyAdmin;

  /// No description provided for @duesEmptyMember.
  ///
  /// In en, this message translates to:
  /// **'No dues yet. When a family admin starts one, you’ll see it here with your own status.'**
  String get duesEmptyMember;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @amountEach.
  ///
  /// In en, this message translates to:
  /// **'{amount} each'**
  String amountEach(String amount);

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'due {date}'**
  String dueOn(String date);

  /// No description provided for @collectedOf.
  ///
  /// In en, this message translates to:
  /// **'{collected} of {expected} · {paid} of {payers} paid'**
  String collectedOf(String collected, String expected, int paid, int payers);

  /// No description provided for @youPaid.
  ///
  /// In en, this message translates to:
  /// **'You’ve paid'**
  String get youPaid;

  /// No description provided for @paidStatus.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paidStatus;

  /// No description provided for @youPartPaid.
  ///
  /// In en, this message translates to:
  /// **'You’ve part-paid'**
  String get youPartPaid;

  /// No description provided for @partPaid.
  ///
  /// In en, this message translates to:
  /// **'Part paid'**
  String get partPaid;

  /// No description provided for @youOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get youOwe;

  /// No description provided for @notPaid.
  ///
  /// In en, this message translates to:
  /// **'Not paid'**
  String get notPaid;

  /// No description provided for @deleteDuesQ.
  ///
  /// In en, this message translates to:
  /// **'Delete these dues?'**
  String get deleteDuesQ;

  /// No description provided for @deleteDuesBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the dues and every payment recorded for them.'**
  String get deleteDuesBody;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @paymentFrom.
  ///
  /// In en, this message translates to:
  /// **'Payment from {name}'**
  String paymentFrom(String name);

  /// No description provided for @amountIn.
  ///
  /// In en, this message translates to:
  /// **'Amount ({currency})'**
  String amountIn(String currency);

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @pos.
  ///
  /// In en, this message translates to:
  /// **'POS'**
  String get pos;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @paidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid on {date}'**
  String paidOn(String date);

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. bank reference'**
  String get noteHint;

  /// No description provided for @amountError.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount like 20000 or 20,000.50'**
  String get amountError;

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get recordPayment;

  /// No description provided for @reopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get reopen;

  /// No description provided for @closeDues.
  ///
  /// In en, this message translates to:
  /// **'Close (no more payments)'**
  String get closeDues;

  /// No description provided for @adminsOnlySee.
  ///
  /// In en, this message translates to:
  /// **'Only the family’s admins see everyone’s payments. You see your own.'**
  String get adminsOnlySee;

  /// No description provided for @paidAmount.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount}'**
  String paidAmount(String amount);

  /// No description provided for @paidToGo.
  ///
  /// In en, this message translates to:
  /// **'{paid} paid · {left} to go'**
  String paidToGo(String paid, String left);

  /// No description provided for @deletePayment.
  ///
  /// In en, this message translates to:
  /// **'Delete payment'**
  String get deletePayment;

  /// No description provided for @noPaymentsYet.
  ///
  /// In en, this message translates to:
  /// **'No payments yet'**
  String get noPaymentsYet;

  /// No description provided for @recordedBy.
  ///
  /// In en, this message translates to:
  /// **'recorded by {name}'**
  String recordedBy(String name);

  /// No description provided for @youSuffix.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String youSuffix(String name);

  /// No description provided for @choosePayer.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one person to pay'**
  String get choosePayer;

  /// No description provided for @editDues.
  ///
  /// In en, this message translates to:
  /// **'Edit dues'**
  String get editDues;

  /// No description provided for @whatFor.
  ///
  /// In en, this message translates to:
  /// **'What is it for? *'**
  String get whatFor;

  /// No description provided for @whatForHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. December reunion levy'**
  String get whatForHint;

  /// No description provided for @giveName.
  ///
  /// In en, this message translates to:
  /// **'Give it a name'**
  String get giveName;

  /// No description provided for @detailsOptional.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get detailsOptional;

  /// No description provided for @detailsHint.
  ///
  /// In en, this message translates to:
  /// **'Account to pay into, what it covers…'**
  String get detailsHint;

  /// No description provided for @amountEachLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount each *'**
  String get amountEachLabel;

  /// No description provided for @amountShortError.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount like 20,000'**
  String get amountShortError;

  /// No description provided for @noDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get noDueDate;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueDate(String date);

  /// No description provided for @everyoneSees.
  ///
  /// In en, this message translates to:
  /// **'Everyone can see who has paid'**
  String get everyoneSees;

  /// No description provided for @everyoneSeesOff.
  ///
  /// In en, this message translates to:
  /// **'Off: members only see their own status and the totals'**
  String get everyoneSeesOff;

  /// No description provided for @whoPays.
  ///
  /// In en, this message translates to:
  /// **'Who pays ({count})'**
  String whoPays(int count);

  /// No description provided for @livingAdults.
  ///
  /// In en, this message translates to:
  /// **'Living adults'**
  String get livingAdults;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @deceasedOne.
  ///
  /// In en, this message translates to:
  /// **'Deceased'**
  String get deceasedOne;

  /// No description provided for @startCollecting.
  ///
  /// In en, this message translates to:
  /// **'Start collecting'**
  String get startCollecting;

  /// No description provided for @duesNoMoney.
  ///
  /// In en, this message translates to:
  /// **'Ìran keeps the record; money is paid the usual way (transfer, cash). Admins record each payment as it comes in.'**
  String get duesNoMoney;

  /// No description provided for @chooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseGallery;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @addParentsFirst.
  ///
  /// In en, this message translates to:
  /// **'Add {name}’s parents first, so the sibling can be linked to them.'**
  String addParentsFirst(String name);

  /// No description provided for @editName.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editName(String name);

  /// No description provided for @newParentOf.
  ///
  /// In en, this message translates to:
  /// **'New parent of {name}'**
  String newParentOf(String name);

  /// No description provided for @newChildOf.
  ///
  /// In en, this message translates to:
  /// **'New child of {name}'**
  String newChildOf(String name);

  /// No description provided for @newSpouseOf.
  ///
  /// In en, this message translates to:
  /// **'New spouse of {name}'**
  String newSpouseOf(String name);

  /// No description provided for @newSiblingOf.
  ///
  /// In en, this message translates to:
  /// **'New sibling of {name}'**
  String newSiblingOf(String name);

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @uploadingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo…'**
  String get uploadingPhoto;

  /// No description provided for @photoPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview. The photo is saved when you tap Save.'**
  String get photoPreview;

  /// No description provided for @alsoChildOf.
  ///
  /// In en, this message translates to:
  /// **'Also a child of {name}'**
  String alsoChildOf(String name);

  /// No description provided for @sectionName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sectionName;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstName;

  /// No description provided for @middleName.
  ///
  /// In en, this message translates to:
  /// **'Middle name'**
  String get middleName;

  /// No description provided for @surname.
  ///
  /// In en, this message translates to:
  /// **'Surname'**
  String get surname;

  /// No description provided for @maidenName.
  ///
  /// In en, this message translates to:
  /// **'Maiden name'**
  String get maidenName;

  /// No description provided for @maidenNameHint.
  ///
  /// In en, this message translates to:
  /// **'Surname before marriage'**
  String get maidenNameHint;

  /// No description provided for @familyCallsThem.
  ///
  /// In en, this message translates to:
  /// **'What the family calls them'**
  String get familyCallsThem;

  /// No description provided for @familyCallsThemHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Pa Adewale, Mama Abike'**
  String get familyCallsThemHint;

  /// No description provided for @nameMeaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning of the name'**
  String get nameMeaning;

  /// No description provided for @nameMeaningHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. The crown has come home'**
  String get nameMeaningHint;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @sectionLife.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get sectionLife;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get dateOfBirth;

  /// No description provided for @livingSwitch.
  ///
  /// In en, this message translates to:
  /// **'Living'**
  String get livingSwitch;

  /// No description provided for @dateOfDeath.
  ///
  /// In en, this message translates to:
  /// **'Date of death (if known)'**
  String get dateOfDeath;

  /// No description provided for @hometownField.
  ///
  /// In en, this message translates to:
  /// **'Hometown (where the family is from)'**
  String get hometownField;

  /// No description provided for @hometownHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ogbomoso'**
  String get hometownHint;

  /// No description provided for @livesInField.
  ///
  /// In en, this message translates to:
  /// **'Lives in (town or city)'**
  String get livesInField;

  /// No description provided for @lastLivedInField.
  ///
  /// In en, this message translates to:
  /// **'Last lived in (town or city)'**
  String get lastLivedInField;

  /// No description provided for @educationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. B.Sc. Civil Engineering, University of Ibadan'**
  String get educationHint;

  /// No description provided for @orikiField.
  ///
  /// In en, this message translates to:
  /// **'Oríkì (praise poetry)'**
  String get orikiField;

  /// No description provided for @orikiHint.
  ///
  /// In en, this message translates to:
  /// **'The lines the family recites for them or their lineage, one per line'**
  String get orikiHint;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @phoneError.
  ///
  /// In en, this message translates to:
  /// **'Use digits, with the country code, e.g. +234…'**
  String get phoneError;

  /// No description provided for @currentAddress.
  ///
  /// In en, this message translates to:
  /// **'Current address'**
  String get currentAddress;

  /// No description provided for @socialMedia.
  ///
  /// In en, this message translates to:
  /// **'Social media'**
  String get socialMedia;

  /// No description provided for @addSocial.
  ///
  /// In en, this message translates to:
  /// **'Add a social profile'**
  String get addSocial;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @inviteName.
  ///
  /// In en, this message translates to:
  /// **'Invite {name}'**
  String inviteName(String name);

  /// No description provided for @whatCanTheyDo.
  ///
  /// In en, this message translates to:
  /// **'What can they do?'**
  String get whatCanTheyDo;

  /// No description provided for @helpViewer.
  ///
  /// In en, this message translates to:
  /// **'Can see the tree, memories and calendar'**
  String get helpViewer;

  /// No description provided for @helpContributor.
  ///
  /// In en, this message translates to:
  /// **'Can also add memories and events'**
  String get helpContributor;

  /// No description provided for @helpEditor.
  ///
  /// In en, this message translates to:
  /// **'Can also add and edit people'**
  String get helpEditor;

  /// No description provided for @helpAdmin.
  ///
  /// In en, this message translates to:
  /// **'Can also invite and manage members'**
  String get helpAdmin;

  /// No description provided for @alreadyOnTree.
  ///
  /// In en, this message translates to:
  /// **'Are they already on the tree?'**
  String get alreadyOnTree;

  /// No description provided for @linkingHelp.
  ///
  /// In en, this message translates to:
  /// **'Linking means they join already connected to their profile'**
  String get linkingHelp;

  /// No description provided for @noNotSure.
  ///
  /// In en, this message translates to:
  /// **'No / not sure'**
  String get noNotSure;

  /// No description provided for @yesTheyAre.
  ///
  /// In en, this message translates to:
  /// **'Yes, they are {name}'**
  String yesTheyAre(String name);

  /// No description provided for @createInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Create invite code'**
  String get createInviteCode;

  /// No description provided for @shareThisCode.
  ///
  /// In en, this message translates to:
  /// **'Share this code'**
  String get shareThisCode;

  /// No description provided for @worksOnceExpires.
  ///
  /// In en, this message translates to:
  /// **'Works once · expires {date}'**
  String worksOnceExpires(String date);

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get copyCode;

  /// No description provided for @copyMessage.
  ///
  /// In en, this message translates to:
  /// **'Copy message'**
  String get copyMessage;

  /// No description provided for @pasteIt.
  ///
  /// In en, this message translates to:
  /// **'Paste it into WhatsApp, SMS or email.'**
  String get pasteIt;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get codeCopied;

  /// No description provided for @messageCopied.
  ///
  /// In en, this message translates to:
  /// **'Message copied'**
  String get messageCopied;

  /// No description provided for @inviteMessage.
  ///
  /// In en, this message translates to:
  /// **'Join the {family} on Ìran, our family tree app. Install Ìran, create an account, tap “+ Family” → “Join with an invite code” and enter: {code}'**
  String inviteMessage(String family, String code);

  /// No description provided for @inviteMessageLinked.
  ///
  /// In en, this message translates to:
  /// **'Join the {family} on Ìran, our family tree app (your profile, {person}, is already on the tree). Install Ìran, create an account, tap “+ Family” → “Join with an invite code” and enter: {code}'**
  String inviteMessageLinked(String family, String person, String code);

  /// No description provided for @newFamily.
  ///
  /// In en, this message translates to:
  /// **'New family'**
  String get newFamily;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @addLogo.
  ///
  /// In en, this message translates to:
  /// **'Add family logo or crest'**
  String get addLogo;

  /// No description provided for @changeLogo.
  ///
  /// In en, this message translates to:
  /// **'Change logo'**
  String get changeLogo;

  /// No description provided for @removeLogo.
  ///
  /// In en, this message translates to:
  /// **'Remove logo'**
  String get removeLogo;

  /// No description provided for @logoLater.
  ///
  /// In en, this message translates to:
  /// **'You can add a logo after creating the family.'**
  String get logoLater;

  /// No description provided for @uploadingLogo.
  ///
  /// In en, this message translates to:
  /// **'Uploading logo…'**
  String get uploadingLogo;

  /// No description provided for @logoPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview. The logo is saved when you tap Save.'**
  String get logoPreview;

  /// No description provided for @familyName.
  ///
  /// In en, this message translates to:
  /// **'Family name *'**
  String get familyName;

  /// No description provided for @familyNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ogunleye family'**
  String get familyNameHint;

  /// No description provided for @giveFamilyName.
  ///
  /// In en, this message translates to:
  /// **'Give the family a name'**
  String get giveFamilyName;

  /// No description provided for @origin.
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get origin;

  /// No description provided for @originHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ogbomoso, Oyo State'**
  String get originHint;

  /// No description provided for @motto.
  ///
  /// In en, this message translates to:
  /// **'Family motto or oríkì line'**
  String get motto;

  /// No description provided for @aboutFamily.
  ///
  /// In en, this message translates to:
  /// **'About the family'**
  String get aboutFamily;

  /// No description provided for @aboutFamilyHint.
  ///
  /// In en, this message translates to:
  /// **'A clan, a lineage, or one household: who you are and where you come from'**
  String get aboutFamilyHint;

  /// No description provided for @reminderSettings.
  ///
  /// In en, this message translates to:
  /// **'Reminder settings'**
  String get reminderSettings;

  /// No description provided for @inboxEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet. Birthday, anniversary and event reminders will appear here.'**
  String get inboxEmpty;

  /// No description provided for @couldntRecord.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t start recording: {error}'**
  String couldntRecord(String error);

  /// No description provided for @nothingRecorded.
  ///
  /// In en, this message translates to:
  /// **'Nothing was recorded. Try again.'**
  String get nothingRecorded;

  /// No description provided for @recordHelp.
  ///
  /// In en, this message translates to:
  /// **'Record a story, a greeting or a song, up to 5 minutes. Hold the phone close to the speaker.'**
  String get recordHelp;

  /// No description provided for @recordingLeft.
  ///
  /// In en, this message translates to:
  /// **'Recording… {time} left'**
  String recordingLeft(String time);

  /// No description provided for @startRecording.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get startRecording;

  /// No description provided for @recordAgain.
  ///
  /// In en, this message translates to:
  /// **'Record again'**
  String get recordAgain;

  /// No description provided for @useIt.
  ///
  /// In en, this message translates to:
  /// **'Use it'**
  String get useIt;

  /// No description provided for @savedForFamily.
  ///
  /// In en, this message translates to:
  /// **'Saved for the whole family'**
  String get savedForFamily;

  /// No description provided for @saveOrUndo.
  ///
  /// In en, this message translates to:
  /// **'Save or undo your changes first'**
  String get saveOrUndo;

  /// No description provided for @wordsIntroEdit.
  ///
  /// In en, this message translates to:
  /// **'These are Ìran’s starting words. If your family says it differently, change it here: everyone in the {family} family will see your words. Clear a box to go back to the default.'**
  String wordsIntroEdit(String family);

  /// No description provided for @wordsIntroView.
  ///
  /// In en, this message translates to:
  /// **'The words the {family} family uses. Admins can change them.'**
  String wordsIntroView(String family);

  /// No description provided for @wordsDraft.
  ///
  /// In en, this message translates to:
  /// **'The Yorùbá, Igbo, Hausa and Arabic defaults are a first draft. Please correct anything that doesn’t sound right.'**
  String get wordsDraft;

  /// No description provided for @defaultTerm.
  ///
  /// In en, this message translates to:
  /// **'Default: {term}'**
  String defaultTerm(String term);

  /// No description provided for @kinshipSheetIntro.
  ///
  /// In en, this message translates to:
  /// **'How Ìran names your relatives. Yorùbá, Hausa and Arabic go further than English: elder or younger, and father’s or mother’s side.'**
  String get kinshipSheetIntro;

  /// No description provided for @evReunion.
  ///
  /// In en, this message translates to:
  /// **'Reunion'**
  String get evReunion;

  /// No description provided for @evWedding.
  ///
  /// In en, this message translates to:
  /// **'Wedding'**
  String get evWedding;

  /// No description provided for @evNaming.
  ///
  /// In en, this message translates to:
  /// **'Naming ceremony'**
  String get evNaming;

  /// No description provided for @evFuneral.
  ///
  /// In en, this message translates to:
  /// **'Funeral / remembrance'**
  String get evFuneral;

  /// No description provided for @evBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday party'**
  String get evBirthday;

  /// No description provided for @evMeeting.
  ///
  /// In en, this message translates to:
  /// **'Family meeting'**
  String get evMeeting;

  /// No description provided for @deleteEventQ.
  ///
  /// In en, this message translates to:
  /// **'Delete this event?'**
  String get deleteEventQ;

  /// No description provided for @deleteEventBody.
  ///
  /// In en, this message translates to:
  /// **'“{title}” and everyone’s RSVPs will be removed.'**
  String deleteEventBody(String title);

  /// No description provided for @event.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get event;

  /// No description provided for @localTime.
  ///
  /// In en, this message translates to:
  /// **'Shown in your local time'**
  String get localTime;

  /// No description provided for @areYouComing.
  ///
  /// In en, this message translates to:
  /// **'Are you coming?'**
  String get areYouComing;

  /// No description provided for @going.
  ///
  /// In en, this message translates to:
  /// **'Going'**
  String get going;

  /// No description provided for @maybe.
  ///
  /// In en, this message translates to:
  /// **'Maybe'**
  String get maybe;

  /// No description provided for @cantGo.
  ///
  /// In en, this message translates to:
  /// **'Can’t go'**
  String get cantGo;

  /// No description provided for @bringingOthers.
  ///
  /// In en, this message translates to:
  /// **'Bringing others (spouse, children…)'**
  String get bringingOthers;

  /// No description provided for @fewer.
  ///
  /// In en, this message translates to:
  /// **'Fewer'**
  String get fewer;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @rsvpCounts.
  ///
  /// In en, this message translates to:
  /// **'{going} going · {maybe} maybe · {no} can’t go'**
  String rsvpCounts(int going, int maybe, int no);

  /// No description provided for @newEvent.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get newEvent;

  /// No description provided for @editEvent.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get editEvent;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title *'**
  String get titleRequired;

  /// No description provided for @eventTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. End-of-year reunion'**
  String get eventTitleHint;

  /// No description provided for @giveEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Give the event a title'**
  String get giveEventTitle;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @allDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get allDay;

  /// No description provided for @starts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get starts;

  /// No description provided for @endsOptional.
  ///
  /// In en, this message translates to:
  /// **'Ends (optional)'**
  String get endsOptional;

  /// No description provided for @timesNote.
  ///
  /// In en, this message translates to:
  /// **'Times are in your time zone; relatives abroad see them in theirs.'**
  String get timesNote;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @locationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Family house, Ogbomoso'**
  String get locationHint;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. Showing what you saw last.'**
  String get offlineBanner;

  /// No description provided for @dataSection.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get dataSection;

  /// No description provided for @dataSaver.
  ///
  /// In en, this message translates to:
  /// **'Data saver'**
  String get dataSaver;

  /// No description provided for @dataSaverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Smaller photos, for prepaid data and slow networks'**
  String get dataSaverSubtitle;

  /// No description provided for @calEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get calEvents;

  /// No description provided for @calBirthdays.
  ///
  /// In en, this message translates to:
  /// **'Birthdays'**
  String get calBirthdays;

  /// No description provided for @calAnniversaries.
  ///
  /// In en, this message translates to:
  /// **'Anniversaries'**
  String get calAnniversaries;

  /// No description provided for @calRemembrance.
  ///
  /// In en, this message translates to:
  /// **'Remembrance'**
  String get calRemembrance;

  /// No description provided for @nGoing.
  ///
  /// In en, this message translates to:
  /// **'{count} going'**
  String nGoing(int count);

  /// No description provided for @relGroupParents.
  ///
  /// In en, this message translates to:
  /// **'Parents'**
  String get relGroupParents;

  /// No description provided for @relGroupSpouses.
  ///
  /// In en, this message translates to:
  /// **'Spouses'**
  String get relGroupSpouses;

  /// No description provided for @relGroupChildren.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get relGroupChildren;

  /// No description provided for @relGroupSiblings.
  ///
  /// In en, this message translates to:
  /// **'Siblings'**
  String get relGroupSiblings;

  /// No description provided for @tagAdoptive.
  ///
  /// In en, this message translates to:
  /// **'adoptive'**
  String get tagAdoptive;

  /// No description provided for @tagAdopted.
  ///
  /// In en, this message translates to:
  /// **'adopted'**
  String get tagAdopted;

  /// No description provided for @tagFoster.
  ///
  /// In en, this message translates to:
  /// **'foster'**
  String get tagFoster;

  /// No description provided for @tagHalf.
  ///
  /// In en, this message translates to:
  /// **'half'**
  String get tagHalf;

  /// No description provided for @marriageNumber.
  ///
  /// In en, this message translates to:
  /// **'marriage {n}'**
  String marriageNumber(int n);

  /// No description provided for @marriedYear.
  ///
  /// In en, this message translates to:
  /// **'m. {year}'**
  String marriedYear(String year);

  /// No description provided for @marriageEnded.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, DIVORCED{divorced} SEPARATED{separated} WIDOWED{widowed} other{ended}}'**
  String marriageEnded(String reason);

  /// No description provided for @linkDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'{a} and {b}'**
  String linkDetailsTitle(String a, String b);

  /// No description provided for @marriageDetails.
  ///
  /// In en, this message translates to:
  /// **'Marriage details'**
  String get marriageDetails;

  /// No description provided for @parentLinkDetails.
  ///
  /// In en, this message translates to:
  /// **'How {parent} is {child}’s parent'**
  String parentLinkDetails(String parent, String child);

  /// No description provided for @weddingDate.
  ///
  /// In en, this message translates to:
  /// **'Wedding date'**
  String get weddingDate;

  /// No description provided for @marriageEndedSwitch.
  ///
  /// In en, this message translates to:
  /// **'This marriage has ended'**
  String get marriageEndedSwitch;

  /// No description provided for @endReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'How it ended'**
  String get endReasonLabel;

  /// No description provided for @endDateLabel.
  ///
  /// In en, this message translates to:
  /// **'When it ended'**
  String get endDateLabel;

  /// No description provided for @reasonDivorced.
  ///
  /// In en, this message translates to:
  /// **'Divorced'**
  String get reasonDivorced;

  /// No description provided for @reasonSeparated.
  ///
  /// In en, this message translates to:
  /// **'Separated'**
  String get reasonSeparated;

  /// No description provided for @reasonWidowed.
  ///
  /// In en, this message translates to:
  /// **'A partner died'**
  String get reasonWidowed;

  /// No description provided for @parentKindLabel.
  ///
  /// In en, this message translates to:
  /// **'Kind of parent'**
  String get parentKindLabel;

  /// No description provided for @kindBirth.
  ///
  /// In en, this message translates to:
  /// **'Birth parent'**
  String get kindBirth;

  /// No description provided for @kindAdoptive.
  ///
  /// In en, this message translates to:
  /// **'Adoptive parent'**
  String get kindAdoptive;

  /// No description provided for @kindFoster.
  ///
  /// In en, this message translates to:
  /// **'Foster parent or guardian'**
  String get kindFoster;

  /// No description provided for @adoptionDate.
  ///
  /// In en, this message translates to:
  /// **'Date adopted or taken in'**
  String get adoptionDate;

  /// No description provided for @healthBirthOnly.
  ///
  /// In en, this message translates to:
  /// **'Inherited health patterns only follow birth parents.'**
  String get healthBirthOnly;

  /// No description provided for @removeLink.
  ///
  /// In en, this message translates to:
  /// **'Remove this link'**
  String get removeLink;

  /// No description provided for @removeLinkConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove the link between {a} and {b}? Both profiles stay on the tree.'**
  String removeLinkConfirm(String a, String b);

  /// No description provided for @otherParentLabel.
  ///
  /// In en, this message translates to:
  /// **'Other parent'**
  String get otherParentLabel;

  /// No description provided for @noOtherParent.
  ///
  /// In en, this message translates to:
  /// **'Not on the tree / unknown'**
  String get noOtherParent;

  /// No description provided for @newChildKindLabel.
  ///
  /// In en, this message translates to:
  /// **'This child is'**
  String get newChildKindLabel;

  /// No description provided for @childBornToThem.
  ///
  /// In en, this message translates to:
  /// **'Born to them'**
  String get childBornToThem;

  /// No description provided for @childAdopted.
  ///
  /// In en, this message translates to:
  /// **'Adopted'**
  String get childAdopted;

  /// No description provided for @childFostered.
  ///
  /// In en, this message translates to:
  /// **'Fostered or raised'**
  String get childFostered;

  /// No description provided for @weddingDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Wedding date (optional)'**
  String get weddingDateOptional;

  /// No description provided for @lifeDivorced.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, SEPARATED{Separated from} other{Divorced from}} {name}'**
  String lifeDivorced(String reason, String name);

  /// No description provided for @lifeAdopted.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, FOSTER{Took in} other{Adopted}} {name}'**
  String lifeAdopted(String kind, String name);

  /// No description provided for @lifeLostFormerSpouse.
  ///
  /// In en, this message translates to:
  /// **'{gender, select, MALE{Former husband} FEMALE{Former wife} other{Former spouse}} {name} passed away'**
  String lifeLostFormerSpouse(String gender, String name);

  /// No description provided for @legendDivorced.
  ///
  /// In en, this message translates to:
  /// **'Divorced or separated'**
  String get legendDivorced;

  /// No description provided for @legendRaised.
  ///
  /// In en, this message translates to:
  /// **'Adopted or fostered'**
  String get legendRaised;

  /// No description provided for @whoCanSee.
  ///
  /// In en, this message translates to:
  /// **'Who can see this?'**
  String get whoCanSee;

  /// No description provided for @audienceFamily.
  ///
  /// In en, this message translates to:
  /// **'Entire family'**
  String get audienceFamily;

  /// No description provided for @audienceNuclear.
  ///
  /// In en, this message translates to:
  /// **'Nuclear family'**
  String get audienceNuclear;

  /// No description provided for @audienceExtended.
  ///
  /// In en, this message translates to:
  /// **'Extended family'**
  String get audienceExtended;

  /// No description provided for @audiencePeople.
  ///
  /// In en, this message translates to:
  /// **'Specific people'**
  String get audiencePeople;

  /// No description provided for @audienceFamilyHint.
  ///
  /// In en, this message translates to:
  /// **'Every member of the family can see it.'**
  String get audienceFamilyHint;

  /// No description provided for @audienceNuclearHint.
  ///
  /// In en, this message translates to:
  /// **'One household: the person, their current husband or wife (or wives) and their children.'**
  String get audienceNuclearHint;

  /// No description provided for @audienceExtendedHint.
  ///
  /// In en, this message translates to:
  /// **'The person, their parents, children, brothers and sisters, and current husband or wife (or wives).'**
  String get audienceExtendedHint;

  /// No description provided for @audiencePeopleHint.
  ///
  /// In en, this message translates to:
  /// **'Only the people you choose. You can always see what you added.'**
  String get audiencePeopleHint;

  /// No description provided for @whoseHousehold.
  ///
  /// In en, this message translates to:
  /// **'Whose household?'**
  String get whoseHousehold;

  /// No description provided for @meName.
  ///
  /// In en, this message translates to:
  /// **'Me ({name})'**
  String meName(String name);

  /// No description provided for @audienceWillSee.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person will see this} other{{count} people will see this}}'**
  String audienceWillSee(int count);

  /// No description provided for @noAccountYet.
  ///
  /// In en, this message translates to:
  /// **'no account yet'**
  String get noAccountYet;

  /// No description provided for @tagsAreNotAccess.
  ///
  /// In en, this message translates to:
  /// **'Tagging someone says who the memory is about. It doesn\'t share it with them.'**
  String get tagsAreNotAccess;

  /// No description provided for @chooseViewers.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one person who can see this memory.'**
  String get chooseViewers;

  /// No description provided for @claimProfileFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose whose household this is: you haven\'t said which person on the tree is you yet.'**
  String get claimProfileFirst;

  /// No description provided for @changeWhoCanSee.
  ///
  /// In en, this message translates to:
  /// **'Who can see this'**
  String get changeWhoCanSee;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Your family’s lineage, memories and history'**
  String get appTagline;

  /// No description provided for @navFamilyTree.
  ///
  /// In en, this message translates to:
  /// **'Family tree'**
  String get navFamilyTree;

  /// No description provided for @navMigrationMap.
  ///
  /// In en, this message translates to:
  /// **'Migration map'**
  String get navMigrationMap;

  /// No description provided for @navFamilyBook.
  ///
  /// In en, this message translates to:
  /// **'Family book'**
  String get navFamilyBook;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @backToFamilies.
  ///
  /// In en, this message translates to:
  /// **'Back to your families'**
  String get backToFamilies;

  /// No description provided for @youBadge.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youBadge;

  /// No description provided for @familyTreeTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} family tree'**
  String familyTreeTitle(String name);

  /// No description provided for @treeGenerationCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 generation} other{{count} generations}}'**
  String treeGenerationCount(int count);

  /// No description provided for @treePeopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String treePeopleCount(int count);

  /// No description provided for @legendTitle.
  ///
  /// In en, this message translates to:
  /// **'Marriage lines'**
  String get legendTitle;

  /// No description provided for @legend1st.
  ///
  /// In en, this message translates to:
  /// **'1st marriage'**
  String get legend1st;

  /// No description provided for @legend2nd.
  ///
  /// In en, this message translates to:
  /// **'2nd marriage'**
  String get legend2nd;

  /// No description provided for @legend3rd.
  ///
  /// In en, this message translates to:
  /// **'3rd marriage'**
  String get legend3rd;

  /// No description provided for @legend4th.
  ///
  /// In en, this message translates to:
  /// **'4th marriage'**
  String get legend4th;

  /// No description provided for @legendNth.
  ///
  /// In en, this message translates to:
  /// **'Marriage {n}'**
  String legendNth(int n);

  /// No description provided for @legendOnly.
  ///
  /// In en, this message translates to:
  /// **'Only marriage'**
  String get legendOnly;

  /// No description provided for @legendPassedOn.
  ///
  /// In en, this message translates to:
  /// **'Passed on'**
  String get legendPassedOn;

  /// No description provided for @legendShow.
  ///
  /// In en, this message translates to:
  /// **'Marriage lines'**
  String get legendShow;

  /// No description provided for @scopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Who’s on the tree?'**
  String get scopeTitle;

  /// No description provided for @scopeButton.
  ///
  /// In en, this message translates to:
  /// **'Who’s on the tree'**
  String get scopeButton;

  /// No description provided for @scopeEveryone.
  ///
  /// In en, this message translates to:
  /// **'Whole family'**
  String get scopeEveryone;

  /// No description provided for @scopeNuclear.
  ///
  /// In en, this message translates to:
  /// **'Nuclear family'**
  String get scopeNuclear;

  /// No description provided for @scopeExtended.
  ///
  /// In en, this message translates to:
  /// **'Extended family'**
  String get scopeExtended;

  /// No description provided for @scopeConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get scopeConnection;

  /// No description provided for @scopeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom selection'**
  String get scopeCustom;

  /// No description provided for @scopeEveryoneHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone on the family tree.'**
  String get scopeEveryoneHint;

  /// No description provided for @scopeNuclearHint.
  ///
  /// In en, this message translates to:
  /// **'One household: a person, their current husband or wife (or wives) and their children.'**
  String get scopeNuclearHint;

  /// No description provided for @scopeExtendedHint.
  ///
  /// In en, this message translates to:
  /// **'The household, plus their parents, brothers and sisters.'**
  String get scopeExtendedHint;

  /// No description provided for @scopeConnectionHint.
  ///
  /// In en, this message translates to:
  /// **'Pick two or more people: only the relatives that link them are shown.'**
  String get scopeConnectionHint;

  /// No description provided for @scopeCustomHint.
  ///
  /// In en, this message translates to:
  /// **'Pick people, whole generations or a branch: only those appear.'**
  String get scopeCustomHint;

  /// No description provided for @scopePeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get scopePeople;

  /// No description provided for @scopeGenerations.
  ///
  /// In en, this message translates to:
  /// **'Generations'**
  String get scopeGenerations;

  /// No description provided for @scopeGenerationN.
  ///
  /// In en, this message translates to:
  /// **'Generation {n}'**
  String scopeGenerationN(int n);

  /// No description provided for @scopeBranch.
  ///
  /// In en, this message translates to:
  /// **'A branch'**
  String get scopeBranch;

  /// No description provided for @scopeBranchHint.
  ///
  /// In en, this message translates to:
  /// **'A person, everyone descended from them, and the partners who married in'**
  String get scopeBranchHint;

  /// No description provided for @scopeNoBranch.
  ///
  /// In en, this message translates to:
  /// **'No branch'**
  String get scopeNoBranch;

  /// No description provided for @scopeSearchPeople.
  ///
  /// In en, this message translates to:
  /// **'Search people'**
  String get scopeSearchPeople;

  /// No description provided for @scopeShowing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person on the tree} other{{count} people on the tree}}'**
  String scopeShowing(int count);

  /// No description provided for @scopeShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get scopeShow;

  /// No description provided for @scopeShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show the whole family'**
  String get scopeShowAll;

  /// No description provided for @scopeHouseholdOf.
  ///
  /// In en, this message translates to:
  /// **'{name}’s household'**
  String scopeHouseholdOf(String name);

  /// No description provided for @scopeExtendedOf.
  ///
  /// In en, this message translates to:
  /// **'{name}’s extended family'**
  String scopeExtendedOf(String name);

  /// No description provided for @scopeConnectionOf.
  ///
  /// In en, this message translates to:
  /// **'How {names} are related'**
  String scopeConnectionOf(String names);

  /// No description provided for @scopePickTwo.
  ///
  /// In en, this message translates to:
  /// **'Pick at least two people.'**
  String get scopePickTwo;

  /// No description provided for @scopePickSomething.
  ///
  /// In en, this message translates to:
  /// **'Pick people, a generation or a branch.'**
  String get scopePickSomething;

  /// No description provided for @scopeKinship.
  ///
  /// In en, this message translates to:
  /// **'{from} is {to}’s {word}'**
  String scopeKinship(String from, String to, String word);

  /// No description provided for @printWho.
  ///
  /// In en, this message translates to:
  /// **'Who’s on the poster?'**
  String get printWho;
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
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
