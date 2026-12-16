// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Ìran';

  @override
  String get tryAgain => 'Try again';

  @override
  String get wakingServer => 'Waking up the server…';

  @override
  String get wakingServerLong =>
      'Waking up the server… this can take up to a minute.';

  @override
  String get tagline => 'Your family’s lineage, memories and history';

  @override
  String get yourName => 'Your name';

  @override
  String get yourNameHint => 'e.g. Tolulope Ogunleye';

  @override
  String get enterYourName => 'Enter your name';

  @override
  String get email => 'Email';

  @override
  String get enterValidEmail => 'Enter a valid email';

  @override
  String get password => 'Password';

  @override
  String get atLeast8 => 'At least 8 characters';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get showPassword => 'Show password';

  @override
  String get enterPassword => 'Enter your password';

  @override
  String get acceptTermsError =>
      'Please accept the Terms of Use and Privacy Policy to create an account.';

  @override
  String get createAccount => 'Create account';

  @override
  String get logIn => 'Log in';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get createAnAccount => 'Create an account';

  @override
  String get useDemo => 'Use the demo family';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfUse => 'Terms of Use';

  @override
  String get agreePrefix =>
      'I’m 18 or older (or have a parent’s or guardian’s permission) and I agree to the ';

  @override
  String get agreeAnd => ' and ';

  @override
  String get ourTermsTitle => 'Our Terms and Privacy Policy';

  @override
  String get ourTermsBody =>
      'Before you continue, please read and accept them. In short: your family’s information is private to your family, health records follow the privacy you choose, we never sell your data, and you can ask us to correct or delete it at any time.';

  @override
  String get healthConsentTitle => 'Storing health information';

  @override
  String get healthConsentBody =>
      'Health information is sensitive. To add it, we need your permission to store it.\n\n• You choose who sees each record: only you, close family, or the whole family.\n• It is never sold or used for advertising, and never included in exports.\n• Ìran is not medical advice.\n• You can withdraw this permission any time in Settings.';

  @override
  String get readPrivacySection5 => 'Read the Privacy Policy (section 5)';

  @override
  String get notNow => 'Not now';

  @override
  String get iAgree => 'I agree';

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get appLanguage => 'App language';

  @override
  String get followPhone => 'Same as my phone';

  @override
  String get relationshipWords => 'Relationship words';

  @override
  String get notifications => 'Notifications';

  @override
  String get reminders => 'Reminders';

  @override
  String get remindersSubtitle => 'Birthdays, anniversaries and events';

  @override
  String get helpFaqs => 'Help & FAQs';

  @override
  String get helpFaqsSubtitle =>
      'Adding relatives, joining a family, claiming your profile…';

  @override
  String get replayTour => 'Replay the app tour';

  @override
  String get replayTourSubtitle =>
      'The guided tour plays next time you open a family';

  @override
  String get replayTourDone => 'Done. Open any family to see the tour again.';

  @override
  String get privacyLegal => 'Privacy & legal';

  @override
  String get allowHealth => 'Allow storing my health information';

  @override
  String get allowHealthSubtitle =>
      'Needed to add health records. Turning it off keeps existing records until you delete them, but no new ones can be added.';

  @override
  String get about => 'About';

  @override
  String get server => 'Server';

  @override
  String get logOut => 'Log out';

  @override
  String get deleteMyAccount => 'Delete my account';

  @override
  String get englishOnlyNote =>
      'Health history, GEDCOM import and export, print options, help articles and the legal documents are in English for now.';

  @override
  String get remindersMaster => 'Birthday, anniversary and event reminders';

  @override
  String get remindAhead => 'Remind me ahead';

  @override
  String get remindAheadSubtitle => 'You always get one on the day too';

  @override
  String daysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days before',
      one: '1 day before',
      zero: 'Only on the day',
    );
    return '$_temp0';
  }

  @override
  String get remindAt => 'At';

  @override
  String get timeZone => 'Time zone';

  @override
  String usePhoneZone(String zone) {
    return 'Use this phone’s: $zone';
  }

  @override
  String get matchesPhone => 'Matches this phone';

  @override
  String get emailHeading => 'Email';

  @override
  String get emailReminders => 'Email me reminders too';

  @override
  String get emailRemindersSubtitle =>
      'The same reminders, also sent to your email address';

  @override
  String get weeklyDigest => 'Weekly family digest';

  @override
  String get weeklyDigestSubtitle =>
      'Sunday evening: what’s coming up, new memories and new relatives';

  @override
  String get sendTest => 'Send me a test notification';

  @override
  String get remindersWhere =>
      'Reminders go to every phone you’re logged in on, and to your inbox.';

  @override
  String get accountDeleted => 'Your account has been deleted. Ó dàbọ̀.';

  @override
  String get cantBeUndone => 'This can’t be undone.';

  @override
  String get deleted => 'Deleted';

  @override
  String get kept => 'Kept';

  @override
  String get delAccountData =>
      'Your account, sign-in, devices, notifications and settings.';

  @override
  String get delYourContent =>
      'Memories, events and health records you added, with their photos, videos and voice notes.';

  @override
  String get delYourHealth =>
      'Health records on your own profile, whoever added them.';

  @override
  String get delSoleFamilies =>
      'Any family where you are the only member, with everything in it.';

  @override
  String get keptProfile =>
      'Your profile on each family tree, no longer linked to you. Relatives built the tree together; a family admin can edit or remove it.';

  @override
  String get keptFamilies =>
      'Families with other members carry on. If you are the Owner, the longest-serving admin (or member) becomes Owner.';

  @override
  String get readPrivacy => 'Read the Privacy Policy';

  @override
  String get yourPassword => 'Your password';

  @override
  String typeToConfirm(String word) {
    return 'Type $word to confirm';
  }

  @override
  String get deleteForGood => 'Delete my account for good';

  @override
  String get exportFirst =>
      'Rather keep your memories? Export your family tree first from the family’s ⓘ menu → GEDCOM.';

  @override
  String get account => 'Account';

  @override
  String get settingsHelp => 'Settings & help';

  @override
  String get family => 'Family';

  @override
  String get yourFamilies => 'Your families';

  @override
  String get atAGlance => 'At a glance';

  @override
  String get startNewTree => 'Start a new family tree';

  @override
  String get joinWithCode => 'Join with an invite code';

  @override
  String get inviteCode => 'Invite code';

  @override
  String get check => 'Check';

  @override
  String inviteStatus(String status) {
    return 'This invite is $status.';
  }

  @override
  String get inviteExpired => 'expired';

  @override
  String get inviteUsedUp => 'used up';

  @override
  String get inviteRevoked => 'revoked';

  @override
  String joinFamilyQ(String family) {
    return 'Join $family?';
  }

  @override
  String joinAs(String role) {
    return 'You’ll join as $role.';
  }

  @override
  String joinAsLinked(String role, String person) {
    return 'You’ll join as $role, linked to $person on the tree.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get join => 'Join';

  @override
  String welcomeLinked(String family) {
    return 'Welcome to the $family! You’re already linked to your profile on the tree.';
  }

  @override
  String welcomeClaim(String family) {
    return 'Welcome to the $family! Find yourself on the tree, tap your card and choose “This is me”.';
  }

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleEditor => 'Editor';

  @override
  String get roleContributor => 'Contributor';

  @override
  String get roleViewer => 'Viewer';

  @override
  String get welcomeToIran => 'Welcome to Ìran';

  @override
  String welcomeName(String name) {
    return 'Welcome, $name!';
  }

  @override
  String get familyAlreadyOn => 'Is your family already on Ìran?';

  @override
  String get step1Title => 'Get an invite code';

  @override
  String get step1Body =>
      'Ask a relative who manages your family on Ìran to send you a code, like K7MQ-4XPA.';

  @override
  String get step2Title => 'Join the family';

  @override
  String get step2Body => 'Tap “Join with a code” below and enter it.';

  @override
  String get step3Title => 'Claim your profile';

  @override
  String get step3Body =>
      'Relatives may have added you already. Tap your card on the tree and choose “This is me”.';

  @override
  String get joinWithCodeShort => 'Join with a code';

  @override
  String get or => 'or';

  @override
  String get thenInvite => 'Then invite relatives from the family’s ⓘ menu.';

  @override
  String get stepJoinOrStart => 'Join or start a family';

  @override
  String get stepClaim => 'Claim your profile with “This is me”';

  @override
  String get stepWords => 'Choose your relationship words';

  @override
  String get comingUp => 'Coming up';

  @override
  String get next30 => 'next 30 days';

  @override
  String get loading => 'Loading…';

  @override
  String get nothingSoon =>
      'Nothing in the next 30 days. Birthdays show here once relatives have birth dates.';

  @override
  String get gettingStarted => 'Getting started';

  @override
  String xOfY(int done, int total) {
    return '$done of $total';
  }

  @override
  String get gettingStartedHint =>
      'Settings has relationship words; tap your card on a tree for “This is me”.';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count days',
      one: 'In 1 day',
    );
    return '$_temp0';
  }

  @override
  String yourRole(String role) {
    return 'Your role: $role';
  }

  @override
  String get inviteRelative => 'Invite a relative';

  @override
  String get editFamilyDetails => 'Edit family details';

  @override
  String get familyDues => 'Family dues';

  @override
  String get familyBookMenu => 'Family book (printable PDF)';

  @override
  String get relationshipWordsMenu =>
      'Relationship words (Yorùbá, Igbo, Hausa…)';

  @override
  String get gedcomMenu => 'Import & export (GEDCOM)';

  @override
  String get familyDetails => 'Family details';

  @override
  String get navTree => 'Tree';

  @override
  String get navMemories => 'Memories';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navMap => 'Map';

  @override
  String get tourTreeTitle => 'Your family tree';

  @override
  String get tourTreeBody =>
      'Pinch or scroll to zoom, and drag to move around. Parents sit above their children; ochre lines join couples.';

  @override
  String get tourYouTitle => 'This is you';

  @override
  String get tourAnyoneTitle => 'Tap anyone';

  @override
  String get tourYouBody =>
      'Tap any card for that person’s details, photos, memories and health history. Ìran also tells you how you’re related.';

  @override
  String get tourAnyoneBody =>
      'Tap a card to see their details. If you’re already on the tree, tap your own card and choose “This is me” to link your account.';

  @override
  String get tourSearchTitle => 'Find anyone';

  @override
  String get tourSearchBody =>
      'Search by name, maiden name or hometown (tone marks optional), and filter by generation, living or deceased, or your direct line.';

  @override
  String get tourControlsTitle => 'Zoom, fit and print';

  @override
  String get tourControlsBody =>
      'Fit the whole tree on screen, print it or save it as a PDF, and jump back to yourself.';

  @override
  String get tourNavTitle => 'Memories, calendar and map';

  @override
  String get tourNavBody =>
      'Old photos, videos and voice notes live in Memories. Birthdays and family events are in the Calendar. The Map shows how the family spread from its roots.';

  @override
  String get tourInfoTitle => 'Family details';

  @override
  String get tourInfoBody =>
      'The family’s story, inviting relatives, and importing or exporting the tree. Help & FAQs are in Settings whenever you need them.';

  @override
  String tourCount(int index, int total) {
    return '$index OF $total';
  }

  @override
  String get closeTour => 'Close the tour';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get letsGo => 'Let’s go';

  @override
  String get startYourTree => 'Start your tree';

  @override
  String get startYourTreeBody =>
      'Add anyone: yourself, a grandparent, or an ancestor who never had a phone. Relatives can claim their own profile when they join.';

  @override
  String get addFirstPerson => 'Add the first person';

  @override
  String get askEditor => 'Ask an editor to add people.';

  @override
  String areYou(String name) {
    return 'Are you $name?';
  }

  @override
  String get claimBody =>
      'Your account will be linked to this profile. Your card will show “You”, and the app can tell you how you’re related to everyone. Each profile can be claimed by one account.';

  @override
  String get yesThisIsMe => 'Yes, this is me';

  @override
  String linkedAs(String name) {
    return 'Linked! You are $name on this tree.';
  }

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get fitTree => 'Fit tree';

  @override
  String get printPdf => 'Print or save as PDF';

  @override
  String get me => 'Me';

  @override
  String get searchHint => 'Search name, maiden name, hometown…';

  @override
  String get clearSearch => 'Clear search and filters';

  @override
  String get filters => 'Filters';

  @override
  String get noOneMatchesHint =>
      'No one matches. Try a first name, maiden name or hometown.';

  @override
  String get noMatches => 'No matches';

  @override
  String matchCursor(int index, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '1 match',
    );
    return '$index of $_temp0';
  }

  @override
  String xOfPeople(int shown, int total) {
    return '$shown of $total people';
  }

  @override
  String get previousMatch => 'Previous match';

  @override
  String get nextMatch => 'Next match';

  @override
  String get filterTree => 'Filter the tree';

  @override
  String get reset => 'Reset';

  @override
  String get status => 'Status';

  @override
  String get everyone => 'Everyone';

  @override
  String get living => 'Living';

  @override
  String get deceased => 'Deceased';

  @override
  String get gender => 'Gender';

  @override
  String get all => 'All';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get generation => 'Generation';

  @override
  String get genEldest => '1st (eldest)';

  @override
  String genN(int n) {
    return '${n}th';
  }

  @override
  String get myLineOnly => 'Only my direct line';

  @override
  String get myLineOnlySubtitle =>
      'You, your parents, grandparents… and your children, grandchildren…';

  @override
  String get noOneMatches => 'No one matches';

  @override
  String showPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count people',
      one: 'Show 1 person',
    );
    return '$_temp0';
  }

  @override
  String lifeBorn(String name) {
    return '$name was born';
  }

  @override
  String lifeMarried(String name) {
    return 'Married $name';
  }

  @override
  String lifeChildBorn(String gender, String name) {
    String _temp0 = intl.Intl.selectLogic(
      gender,
      {
        'MALE': 'Son',
        'FEMALE': 'Daughter',
        'other': 'Child',
      },
    );
    return '$_temp0 $name was born';
  }

  @override
  String lifeGrandchildBorn(String gender, String name) {
    String _temp0 = intl.Intl.selectLogic(
      gender,
      {
        'MALE': 'Grandson',
        'FEMALE': 'Granddaughter',
        'other': 'Grandchild',
      },
    );
    return '$_temp0 $name was born';
  }

  @override
  String lifeLostParent(String gender, String name) {
    String _temp0 = intl.Intl.selectLogic(
      gender,
      {
        'MALE': 'Father',
        'FEMALE': 'Mother',
        'other': 'Parent',
      },
    );
    return '$_temp0 $name passed away';
  }

  @override
  String lifeLostSpouse(String gender, String name) {
    String _temp0 = intl.Intl.selectLogic(
      gender,
      {
        'MALE': 'Husband',
        'FEMALE': 'Wife',
        'other': 'Spouse',
      },
    );
    return '$_temp0 $name passed away';
  }

  @override
  String lifeLostChild(String gender, String name) {
    String _temp0 = intl.Intl.selectLogic(
      gender,
      {
        'MALE': 'Son',
        'FEMALE': 'Daughter',
        'other': 'Child',
      },
    );
    return '$_temp0 $name passed away';
  }

  @override
  String lifeDied(String name) {
    return '$name passed away';
  }

  @override
  String get tabProfile => 'Profile';

  @override
  String get tabLife => 'Life';

  @override
  String personsLife(String name) {
    return '$name’s life';
  }

  @override
  String get lifeBuiltFrom =>
      'Built from the family tree and the memories relatives have shared.';

  @override
  String get loadingMemories => 'Loading memories…';

  @override
  String get lifeEmpty =>
      'Nothing to show yet. Add a birth date, relatives or a memory to start their story.';

  @override
  String get recent50 =>
      'Showing the 50 most recent memories. See Memories for the rest.';

  @override
  String get voiceNote => 'Voice note';

  @override
  String sharedBy(String name) {
    return 'Shared by $name';
  }

  @override
  String calledName(String name) {
    return 'Called “$name”';
  }

  @override
  String get close => 'Close';

  @override
  String get thisIsMe => 'This is me';

  @override
  String get edit => 'Edit';

  @override
  String get inviteToClaim => 'Invite to claim';

  @override
  String get addRelativeTooltip => 'Add a relative';

  @override
  String get addRelative => 'Add relative';

  @override
  String get addParent => 'Add parent';

  @override
  String get addChild => 'Add child';

  @override
  String get addSpouse => 'Add spouse';

  @override
  String get addSibling => 'Add sibling';

  @override
  String get fullPage => 'Full page & life timeline';

  @override
  String get healthHistory => 'Health history';

  @override
  String get healthMine =>
      'Genotype, conditions, allergies. You choose who sees each one';

  @override
  String healthTheirs(String name) {
    return 'What $name’s family has shared with you';
  }

  @override
  String get oriki => 'Oríkì';

  @override
  String get lifeStory => 'Life story';

  @override
  String get contact => 'Contact';

  @override
  String get tapToCall => 'Tap to call';

  @override
  String get openInMaps => 'Open in maps';

  @override
  String get memories => 'Memories';

  @override
  String get youChip => 'You';

  @override
  String get rememberedChip => 'Remembered';

  @override
  String get dateUnknown => 'Date unknown';

  @override
  String get factBorn => 'Born';

  @override
  String get factDied => 'Died';

  @override
  String get factPlaceOfBirth => 'Place of birth';

  @override
  String get factHometown => 'Hometown';

  @override
  String get factLivesIn => 'Lives in';

  @override
  String get factLastLivedIn => 'Last lived in';

  @override
  String get factOccupation => 'Occupation';

  @override
  String get factEducation => 'Education';

  @override
  String get noMemoriesYet => 'No memories yet.';

  @override
  String get addMemory => 'Add memory';

  @override
  String get generations => 'Generations';

  @override
  String get wholeFamily => 'Whole family';

  @override
  String get personal => 'Personal';

  @override
  String get noMemoriesHere => 'No memories here yet.';

  @override
  String genShort(int n) {
    return 'Gen $n';
  }

  @override
  String get playVideo => 'Play video';

  @override
  String voiceNoteN(int n) {
    return 'Voice note $n';
  }

  @override
  String addedBy(String name) {
    return 'Added by $name';
  }

  @override
  String get chooseVideo => 'Choose a video';

  @override
  String get recordVideo => 'Record a video (up to 3 minutes)';

  @override
  String get voice => 'Voice';

  @override
  String uploadingItem(String what, int index, int total) {
    return 'Uploading $what $index of $total…';
  }

  @override
  String uploadingVideoPct(int index, int total, int percent) {
    return 'Uploading video $index of $total… $percent%';
  }

  @override
  String get kindPhoto => 'photo';

  @override
  String get kindVideo => 'video';

  @override
  String get kindVoiceNote => 'voice note';

  @override
  String get tagSomeone => 'Tag at least one person for a personal memory.';

  @override
  String get save => 'Save';

  @override
  String get people => 'People';

  @override
  String generationN(int n) {
    return 'Generation $n';
  }

  @override
  String get title => 'Title';

  @override
  String get giveTitle => 'Give it a title';

  @override
  String get theStory => 'The story';

  @override
  String get place => 'Place';

  @override
  String get date => 'Date';

  @override
  String get mediaHeading => 'Photos, videos and voice notes';

  @override
  String get photos => 'Photos';

  @override
  String get video => 'Video';

  @override
  String get uploaded => 'Uploaded';

  @override
  String get mediaHint =>
      'Tap a photo to change it, or a voice note to listen. Everything uploads when you tap Save.';

  @override
  String get whoAbout => 'Who is this memory about?';

  @override
  String get whoIn => 'Who is in it? (optional)';

  @override
  String get addEvent => 'Add event';

  @override
  String get calendarEmpty =>
      'Nothing here yet. Add birth dates and wedding dates on the tree, and they appear here automatically.';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get nextWeek => 'Next week';

  @override
  String inWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count weeks',
      one: 'In 1 week',
    );
    return '$_temp0';
  }

  @override
  String get mapTitle => 'Your family on the map';

  @override
  String mapLocating(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Locating $count places ($names). Check back in a minute.',
      one: 'Locating 1 place ($names). Check back in a minute.',
    );
    return '$_temp0';
  }

  @override
  String get mapEmpty =>
      'Add a hometown, place of birth and “Lives in” town to people’s profiles, and Ìran will draw how your family spread, from your roots to wherever everyone is now.';

  @override
  String get checkAgain => 'Check again';

  @override
  String howSpread(String family) {
    return 'How the $family spread';
  }

  @override
  String get stop => 'Stop';

  @override
  String get playGenerations => 'Play the generations';

  @override
  String get allGenerations => 'All generations';

  @override
  String upToGeneration(int n) {
    return 'Up to generation $n';
  }

  @override
  String get familyRoots => 'Family roots';

  @override
  String get bornHere => 'Born here';

  @override
  String get livesHere => 'Lives here';

  @override
  String get lastLivedHere => 'Last lived here';

  @override
  String get moves => 'Moves';

  @override
  String get noMoves =>
      'No moves yet: everyone shown lives where the family is from.';

  @override
  String nPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String stillLocating(String names) {
    return 'Still locating: $names. Pull back in a minute.';
  }

  @override
  String couldntFind(String names) {
    return 'Couldn’t find: $names. Check the spelling, or add the state or country.';
  }

  @override
  String tributeTo(String name) {
    return 'A tribute to $name';
  }

  @override
  String get tributeHint => 'A memory, a prayer, what they taught you…';

  @override
  String get post => 'Post';

  @override
  String rememberingName(String name) {
    return 'Remembering $name';
  }

  @override
  String couldntLoadTributes(String error) {
    return 'Couldn’t load tributes: $error';
  }

  @override
  String firstCandle(String name) {
    return 'Be the first to light a candle for $name.';
  }

  @override
  String candlesLit(int candles, int lighters) {
    String _temp0 = intl.Intl.pluralLogic(
      candles,
      locale: localeName,
      other: '$candles candles',
      one: '1 candle',
    );
    String _temp1 = intl.Intl.pluralLogic(
      lighters,
      locale: localeName,
      other: '$lighters relatives',
      one: '1 relative',
    );
    return '$_temp0 lit by $_temp1';
  }

  @override
  String get litToday => 'You lit one today';

  @override
  String get lightCandle => 'Light a candle';

  @override
  String get writeTribute => 'Write a tribute';

  @override
  String get removeTribute => 'Remove tribute';

  @override
  String showAllTributes(int count) {
    return 'Show all $count tributes';
  }

  @override
  String get newDues => 'New dues';

  @override
  String get duesEmptyAdmin =>
      'No dues yet. Start one for a reunion, a burial, school fees support or a family project: choose who’s expected to pay and record payments as they come in.';

  @override
  String get duesEmptyMember =>
      'No dues yet. When a family admin starts one, you’ll see it here with your own status.';

  @override
  String get closed => 'Closed';

  @override
  String amountEach(String amount) {
    return '$amount each';
  }

  @override
  String dueOn(String date) {
    return 'due $date';
  }

  @override
  String collectedOf(String collected, String expected, int paid, int payers) {
    return '$collected of $expected · $paid of $payers paid';
  }

  @override
  String get youPaid => 'You’ve paid';

  @override
  String get paidStatus => 'Paid';

  @override
  String get youPartPaid => 'You’ve part-paid';

  @override
  String get partPaid => 'Part paid';

  @override
  String get youOwe => 'You owe';

  @override
  String get notPaid => 'Not paid';

  @override
  String get deleteDuesQ => 'Delete these dues?';

  @override
  String get deleteDuesBody =>
      'This removes the dues and every payment recorded for them.';

  @override
  String get delete => 'Delete';

  @override
  String paymentFrom(String name) {
    return 'Payment from $name';
  }

  @override
  String amountIn(String currency) {
    return 'Amount ($currency)';
  }

  @override
  String get transfer => 'Transfer';

  @override
  String get cash => 'Cash';

  @override
  String get pos => 'POS';

  @override
  String get other => 'Other';

  @override
  String paidOn(String date) {
    return 'Paid on $date';
  }

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get noteHint => 'e.g. bank reference';

  @override
  String get amountError => 'Enter an amount like 20000 or 20,000.50';

  @override
  String get recordPayment => 'Record payment';

  @override
  String get reopen => 'Reopen';

  @override
  String get closeDues => 'Close (no more payments)';

  @override
  String get adminsOnlySee =>
      'Only the family’s admins see everyone’s payments. You see your own.';

  @override
  String paidAmount(String amount) {
    return 'Paid $amount';
  }

  @override
  String paidToGo(String paid, String left) {
    return '$paid paid · $left to go';
  }

  @override
  String get deletePayment => 'Delete payment';

  @override
  String get noPaymentsYet => 'No payments yet';

  @override
  String recordedBy(String name) {
    return 'recorded by $name';
  }

  @override
  String youSuffix(String name) {
    return '$name (you)';
  }

  @override
  String get choosePayer => 'Choose at least one person to pay';

  @override
  String get editDues => 'Edit dues';

  @override
  String get whatFor => 'What is it for? *';

  @override
  String get whatForHint => 'e.g. December reunion levy';

  @override
  String get giveName => 'Give it a name';

  @override
  String get detailsOptional => 'Details (optional)';

  @override
  String get detailsHint => 'Account to pay into, what it covers…';

  @override
  String get amountEachLabel => 'Amount each *';

  @override
  String get amountShortError => 'Enter an amount like 20,000';

  @override
  String get noDueDate => 'No due date';

  @override
  String dueDate(String date) {
    return 'Due $date';
  }

  @override
  String get everyoneSees => 'Everyone can see who has paid';

  @override
  String get everyoneSeesOff =>
      'Off: members only see their own status and the totals';

  @override
  String whoPays(int count) {
    return 'Who pays ($count)';
  }

  @override
  String get livingAdults => 'Living adults';

  @override
  String get none => 'None';

  @override
  String get deceasedOne => 'Deceased';

  @override
  String get startCollecting => 'Start collecting';

  @override
  String get duesNoMoney =>
      'Ìran keeps the record; money is paid the usual way (transfer, cash). Admins record each payment as it comes in.';

  @override
  String get chooseGallery => 'Choose from gallery';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String addParentsFirst(String name) {
    return 'Add $name’s parents first, so the sibling can be linked to them.';
  }

  @override
  String editName(String name) {
    return 'Edit $name';
  }

  @override
  String newParentOf(String name) {
    return 'New parent of $name';
  }

  @override
  String newChildOf(String name) {
    return 'New child of $name';
  }

  @override
  String newSpouseOf(String name) {
    return 'New spouse of $name';
  }

  @override
  String newSiblingOf(String name) {
    return 'New sibling of $name';
  }

  @override
  String get addPhoto => 'Add photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get remove => 'Remove';

  @override
  String get uploadingPhoto => 'Uploading photo…';

  @override
  String get photoPreview => 'Preview. The photo is saved when you tap Save.';

  @override
  String alsoChildOf(String name) {
    return 'Also a child of $name';
  }

  @override
  String get sectionName => 'Name';

  @override
  String get firstName => 'First name';

  @override
  String get middleName => 'Middle name';

  @override
  String get surname => 'Surname';

  @override
  String get maidenName => 'Maiden name';

  @override
  String get maidenNameHint => 'Surname before marriage';

  @override
  String get familyCallsThem => 'What the family calls them';

  @override
  String get familyCallsThemHint => 'e.g. Pa Adewale, Mama Abike';

  @override
  String get nameMeaning => 'Meaning of the name';

  @override
  String get nameMeaningHint => 'e.g. The crown has come home';

  @override
  String get notSet => 'Not set';

  @override
  String get sectionLife => 'Life';

  @override
  String get dateOfBirth => 'Date of birth';

  @override
  String get livingSwitch => 'Living';

  @override
  String get dateOfDeath => 'Date of death (if known)';

  @override
  String get hometownField => 'Hometown (where the family is from)';

  @override
  String get hometownHint => 'e.g. Ogbomoso';

  @override
  String get livesInField => 'Lives in (town or city)';

  @override
  String get lastLivedInField => 'Last lived in (town or city)';

  @override
  String get educationHint =>
      'e.g. B.Sc. Civil Engineering, University of Ibadan';

  @override
  String get orikiField => 'Oríkì (praise poetry)';

  @override
  String get orikiHint =>
      'The lines the family recites for them or their lineage, one per line';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get phoneError => 'Use digits, with the country code, e.g. +234…';

  @override
  String get currentAddress => 'Current address';

  @override
  String get socialMedia => 'Social media';

  @override
  String get addSocial => 'Add a social profile';

  @override
  String get required => 'Required';

  @override
  String get clear => 'Clear';

  @override
  String inviteName(String name) {
    return 'Invite $name';
  }

  @override
  String get whatCanTheyDo => 'What can they do?';

  @override
  String get helpViewer => 'Can see the tree, memories and calendar';

  @override
  String get helpContributor => 'Can also add memories and events';

  @override
  String get helpEditor => 'Can also add and edit people';

  @override
  String get helpAdmin => 'Can also invite and manage members';

  @override
  String get alreadyOnTree => 'Are they already on the tree?';

  @override
  String get linkingHelp =>
      'Linking means they join already connected to their profile';

  @override
  String get noNotSure => 'No / not sure';

  @override
  String yesTheyAre(String name) {
    return 'Yes, they are $name';
  }

  @override
  String get createInviteCode => 'Create invite code';

  @override
  String get shareThisCode => 'Share this code';

  @override
  String worksOnceExpires(String date) {
    return 'Works once · expires $date';
  }

  @override
  String get copyCode => 'Copy code';

  @override
  String get copyMessage => 'Copy message';

  @override
  String get pasteIt => 'Paste it into WhatsApp, SMS or email.';

  @override
  String get codeCopied => 'Code copied';

  @override
  String get messageCopied => 'Message copied';

  @override
  String inviteMessage(String family, String code) {
    return 'Join the $family on Ìran, our family tree app. Install Ìran, create an account, tap “+ Family” → “Join with an invite code” and enter: $code';
  }

  @override
  String inviteMessageLinked(String family, String person, String code) {
    return 'Join the $family on Ìran, our family tree app (your profile, $person, is already on the tree). Install Ìran, create an account, tap “+ Family” → “Join with an invite code” and enter: $code';
  }

  @override
  String get newFamily => 'New family';

  @override
  String get create => 'Create';

  @override
  String get addLogo => 'Add family logo or crest';

  @override
  String get changeLogo => 'Change logo';

  @override
  String get removeLogo => 'Remove logo';

  @override
  String get logoLater => 'You can add a logo after creating the family.';

  @override
  String get uploadingLogo => 'Uploading logo…';

  @override
  String get logoPreview => 'Preview. The logo is saved when you tap Save.';

  @override
  String get familyName => 'Family name *';

  @override
  String get familyNameHint => 'e.g. Ogunleye family';

  @override
  String get giveFamilyName => 'Give the family a name';

  @override
  String get origin => 'Origin';

  @override
  String get originHint => 'e.g. Ogbomoso, Oyo State';

  @override
  String get motto => 'Family motto or oríkì line';

  @override
  String get aboutFamily => 'About the family';

  @override
  String get aboutFamilyHint =>
      'A clan, a lineage, or one household: who you are and where you come from';

  @override
  String get reminderSettings => 'Reminder settings';

  @override
  String get inboxEmpty =>
      'No notifications yet. Birthday, anniversary and event reminders will appear here.';

  @override
  String couldntRecord(String error) {
    return 'Couldn’t start recording: $error';
  }

  @override
  String get nothingRecorded => 'Nothing was recorded. Try again.';

  @override
  String get recordHelp =>
      'Record a story, a greeting or a song, up to 5 minutes. Hold the phone close to the speaker.';

  @override
  String recordingLeft(String time) {
    return 'Recording… $time left';
  }

  @override
  String get startRecording => 'Start recording';

  @override
  String get recordAgain => 'Record again';

  @override
  String get useIt => 'Use it';

  @override
  String get savedForFamily => 'Saved for the whole family';

  @override
  String get saveOrUndo => 'Save or undo your changes first';

  @override
  String wordsIntroEdit(String family) {
    return 'These are Ìran’s starting words. If your family says it differently, change it here: everyone in the $family family will see your words. Clear a box to go back to the default.';
  }

  @override
  String wordsIntroView(String family) {
    return 'The words the $family family uses. Admins can change them.';
  }

  @override
  String get wordsDraft =>
      'The Yorùbá, Igbo, Hausa and Arabic defaults are a first draft. Please correct anything that doesn’t sound right.';

  @override
  String defaultTerm(String term) {
    return 'Default: $term';
  }

  @override
  String get kinshipSheetIntro =>
      'How Ìran names your relatives. Yorùbá, Hausa and Arabic go further than English: elder or younger, and father’s or mother’s side.';

  @override
  String get evReunion => 'Reunion';

  @override
  String get evWedding => 'Wedding';

  @override
  String get evNaming => 'Naming ceremony';

  @override
  String get evFuneral => 'Funeral / remembrance';

  @override
  String get evBirthday => 'Birthday party';

  @override
  String get evMeeting => 'Family meeting';

  @override
  String get deleteEventQ => 'Delete this event?';

  @override
  String deleteEventBody(String title) {
    return '“$title” and everyone’s RSVPs will be removed.';
  }

  @override
  String get event => 'Event';

  @override
  String get localTime => 'Shown in your local time';

  @override
  String get areYouComing => 'Are you coming?';

  @override
  String get going => 'Going';

  @override
  String get maybe => 'Maybe';

  @override
  String get cantGo => 'Can’t go';

  @override
  String get bringingOthers => 'Bringing others (spouse, children…)';

  @override
  String get fewer => 'Fewer';

  @override
  String get more => 'More';

  @override
  String get update => 'Update';

  @override
  String rsvpCounts(int going, int maybe, int no) {
    return '$going going · $maybe maybe · $no can’t go';
  }

  @override
  String get newEvent => 'New event';

  @override
  String get editEvent => 'Edit event';

  @override
  String get titleRequired => 'Title *';

  @override
  String get eventTitleHint => 'e.g. End-of-year reunion';

  @override
  String get giveEventTitle => 'Give the event a title';

  @override
  String get type => 'Type';

  @override
  String get allDay => 'All day';

  @override
  String get starts => 'Starts';

  @override
  String get endsOptional => 'Ends (optional)';

  @override
  String get timesNote =>
      'Times are in your time zone; relatives abroad see them in theirs.';

  @override
  String get location => 'Location';

  @override
  String get locationHint => 'e.g. Family house, Ogbomoso';

  @override
  String get details => 'Details';

  @override
  String get offlineBanner => 'You’re offline. Showing what you saw last.';

  @override
  String get dataSection => 'Data';

  @override
  String get dataSaver => 'Data saver';

  @override
  String get dataSaverSubtitle =>
      'Smaller photos, for prepaid data and slow networks';

  @override
  String get calEvents => 'Events';

  @override
  String get calBirthdays => 'Birthdays';

  @override
  String get calAnniversaries => 'Anniversaries';

  @override
  String get calRemembrance => 'Remembrance';

  @override
  String nGoing(int count) {
    return '$count going';
  }

  @override
  String get relGroupParents => 'Parents';

  @override
  String get relGroupSpouses => 'Spouses';

  @override
  String get relGroupChildren => 'Children';

  @override
  String get relGroupSiblings => 'Siblings';

  @override
  String get tagAdoptive => 'adoptive';

  @override
  String get tagAdopted => 'adopted';

  @override
  String get tagFoster => 'foster';

  @override
  String get tagHalf => 'half';

  @override
  String marriageNumber(int n) {
    return 'marriage $n';
  }

  @override
  String marriedYear(String year) {
    return 'm. $year';
  }

  @override
  String marriageEnded(String reason) {
    String _temp0 = intl.Intl.selectLogic(
      reason,
      {
        'DIVORCED': 'divorced',
        'SEPARATED': 'separated',
        'WIDOWED': 'widowed',
        'other': 'ended',
      },
    );
    return '$_temp0';
  }

  @override
  String linkDetailsTitle(String a, String b) {
    return '$a and $b';
  }

  @override
  String get marriageDetails => 'Marriage details';

  @override
  String parentLinkDetails(String parent, String child) {
    return 'How $parent is $child’s parent';
  }

  @override
  String get weddingDate => 'Wedding date';

  @override
  String get marriageEndedSwitch => 'This marriage has ended';

  @override
  String get endReasonLabel => 'How it ended';

  @override
  String get endDateLabel => 'When it ended';

  @override
  String get reasonDivorced => 'Divorced';

  @override
  String get reasonSeparated => 'Separated';

  @override
  String get reasonWidowed => 'A partner died';

  @override
  String get parentKindLabel => 'Kind of parent';

  @override
  String get kindBirth => 'Birth parent';

  @override
  String get kindAdoptive => 'Adoptive parent';

  @override
  String get kindFoster => 'Foster parent or guardian';

  @override
  String get adoptionDate => 'Date adopted or taken in';

  @override
  String get healthBirthOnly =>
      'Inherited health patterns only follow birth parents.';

  @override
  String get removeLink => 'Remove this link';

  @override
  String removeLinkConfirm(String a, String b) {
    return 'Remove the link between $a and $b? Both profiles stay on the tree.';
  }

  @override
  String get otherParentLabel => 'Other parent';

  @override
  String get noOtherParent => 'Not on the tree / unknown';

  @override
  String get newChildKindLabel => 'This child is';

  @override
  String get childBornToThem => 'Born to them';

  @override
  String get childAdopted => 'Adopted';

  @override
  String get childFostered => 'Fostered or raised';

  @override
  String get weddingDateOptional => 'Wedding date (optional)';

  @override
  String lifeDivorced(String reason, String name) {
    String _temp0 = intl.Intl.selectLogic(
      reason,
      {
        'SEPARATED': 'Separated from',
        'other': 'Divorced from',
      },
    );
    return '$_temp0 $name';
  }

  @override
  String lifeAdopted(String kind, String name) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'FOSTER': 'Took in',
        'other': 'Adopted',
      },
    );
    return '$_temp0 $name';
  }

  @override
  String lifeLostFormerSpouse(String gender, String name) {
    String _temp0 = intl.Intl.selectLogic(
      gender,
      {
        'MALE': 'Former husband',
        'FEMALE': 'Former wife',
        'other': 'Former spouse',
      },
    );
    return '$_temp0 $name passed away';
  }

  @override
  String get legendDivorced => 'Divorced or separated';

  @override
  String get legendRaised => 'Adopted or fostered';

  @override
  String get whoCanSee => 'Who can see this?';

  @override
  String get audienceFamily => 'Entire family';

  @override
  String get audienceNuclear => 'Nuclear family';

  @override
  String get audienceExtended => 'Extended family';

  @override
  String get audiencePeople => 'Specific people';

  @override
  String get audienceFamilyHint => 'Every member of the family can see it.';

  @override
  String get audienceNuclearHint =>
      'One household: the person, their current husband or wife (or wives) and their children.';

  @override
  String get audienceExtendedHint =>
      'The person, their parents, children, brothers and sisters, and current husband or wife (or wives).';

  @override
  String get audiencePeopleHint =>
      'Only the people you choose. You can always see what you added.';

  @override
  String get whoseHousehold => 'Whose household?';

  @override
  String meName(String name) {
    return 'Me ($name)';
  }

  @override
  String audienceWillSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people will see this',
      one: '1 person will see this',
    );
    return '$_temp0';
  }

  @override
  String get noAccountYet => 'no account yet';

  @override
  String get tagsAreNotAccess =>
      'Tagging someone says who the memory is about. It doesn\'t share it with them.';

  @override
  String get chooseViewers =>
      'Choose at least one person who can see this memory.';

  @override
  String get claimProfileFirst =>
      'Choose whose household this is: you haven\'t said which person on the tree is you yet.';

  @override
  String get changeWhoCanSee => 'Who can see this';

  @override
  String get appTagline => 'Your family’s lineage, memories and history';

  @override
  String get navFamilyTree => 'Family tree';

  @override
  String get navMigrationMap => 'Migration map';

  @override
  String get navFamilyBook => 'Family book';

  @override
  String get navSettings => 'Settings';

  @override
  String get backToFamilies => 'Back to your families';

  @override
  String get youBadge => 'You';

  @override
  String familyTreeTitle(String name) {
    return '$name family tree';
  }

  @override
  String treeGenerationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count generations',
      one: '1 generation',
    );
    return '$_temp0';
  }

  @override
  String treePeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get legendTitle => 'Marriage lines';

  @override
  String get legend1st => '1st marriage';

  @override
  String get legend2nd => '2nd marriage';

  @override
  String get legend3rd => '3rd marriage';

  @override
  String get legend4th => '4th marriage';

  @override
  String legendNth(int n) {
    return 'Marriage $n';
  }

  @override
  String get legendOnly => 'Only marriage';

  @override
  String get legendPassedOn => 'Passed on';

  @override
  String get legendShow => 'Marriage lines';

  @override
  String get scopeTitle => 'Who’s on the tree?';

  @override
  String get scopeButton => 'Who’s on the tree';

  @override
  String get scopeEveryone => 'Whole family';

  @override
  String get scopeNuclear => 'Nuclear family';

  @override
  String get scopeExtended => 'Extended family';

  @override
  String get scopeConnection => 'Connection';

  @override
  String get scopeCustom => 'Custom selection';

  @override
  String get scopeEveryoneHint => 'Everyone on the family tree.';

  @override
  String get scopeNuclearHint =>
      'One household: a person, their current husband or wife (or wives) and their children.';

  @override
  String get scopeExtendedHint =>
      'The household, plus their parents, brothers and sisters.';

  @override
  String get scopeConnectionHint =>
      'Pick two or more people: only the relatives that link them are shown.';

  @override
  String get scopeCustomHint =>
      'Pick people, whole generations or a branch: only those appear.';

  @override
  String get scopePeople => 'People';

  @override
  String get scopeGenerations => 'Generations';

  @override
  String scopeGenerationN(int n) {
    return 'Generation $n';
  }

  @override
  String get scopeBranch => 'A branch';

  @override
  String get scopeBranchHint =>
      'A person, everyone descended from them, and the partners who married in';

  @override
  String get scopeNoBranch => 'No branch';

  @override
  String get scopeSearchPeople => 'Search people';

  @override
  String scopeShowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people on the tree',
      one: '1 person on the tree',
    );
    return '$_temp0';
  }

  @override
  String get scopeShow => 'Show';

  @override
  String get scopeShowAll => 'Show the whole family';

  @override
  String scopeHouseholdOf(String name) {
    return '$name’s household';
  }

  @override
  String scopeExtendedOf(String name) {
    return '$name’s extended family';
  }

  @override
  String scopeConnectionOf(String names) {
    return 'How $names are related';
  }

  @override
  String get scopePickTwo => 'Pick at least two people.';

  @override
  String get scopePickSomething => 'Pick people, a generation or a branch.';

  @override
  String scopeKinship(String from, String to, String word) {
    return '$from is $to’s $word';
  }

  @override
  String get printWho => 'Who’s on the poster?';
}
