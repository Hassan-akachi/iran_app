// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Ìran';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get wakingServer => 'Réveil du serveur…';

  @override
  String get wakingServerLong =>
      'Réveil du serveur… cela peut prendre jusqu’à une minute.';

  @override
  String get tagline =>
      'La lignée, les souvenirs et l’histoire de votre famille';

  @override
  String get yourName => 'Votre nom';

  @override
  String get yourNameHint => 'ex. Tolulope Ogunleye';

  @override
  String get enterYourName => 'Saisissez votre nom';

  @override
  String get email => 'E-mail';

  @override
  String get enterValidEmail => 'Saisissez une adresse e-mail valide';

  @override
  String get password => 'Mot de passe';

  @override
  String get atLeast8 => 'Au moins 8 caractères';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get enterPassword => 'Saisissez votre mot de passe';

  @override
  String get acceptTermsError =>
      'Veuillez accepter les Conditions d’utilisation et la Politique de confidentialité pour créer un compte.';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get logIn => 'Se connecter';

  @override
  String get haveAccount => 'J’ai déjà un compte';

  @override
  String get createAnAccount => 'Créer un compte';

  @override
  String get useDemo => 'Utiliser la famille de démonstration';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get termsOfUse => 'Conditions d’utilisation';

  @override
  String get agreePrefix =>
      'J’ai 18 ans ou plus (ou l’autorisation d’un parent ou tuteur) et j’accepte les ';

  @override
  String get agreeAnd => ' et la ';

  @override
  String get ourTermsTitle =>
      'Nos Conditions et notre Politique de confidentialité';

  @override
  String get ourTermsBody =>
      'Avant de continuer, veuillez les lire et les accepter. En bref : les informations de votre famille restent privées à votre famille, les données de santé suivent la confidentialité que vous choisissez, nous ne vendons jamais vos données, et vous pouvez nous demander de les corriger ou de les supprimer à tout moment.';

  @override
  String get healthConsentTitle => 'Conserver des informations de santé';

  @override
  String get healthConsentBody =>
      'Les informations de santé sont sensibles. Pour en ajouter, nous avons besoin de votre autorisation pour les conserver.\n\n• Vous choisissez qui voit chaque fiche : vous seul, la famille proche ou toute la famille.\n• Elles ne sont jamais vendues ni utilisées pour la publicité, et jamais incluses dans les exports.\n• Ìran ne fournit pas de conseil médical.\n• Vous pouvez retirer cette autorisation à tout moment dans les Réglages.';

  @override
  String get readPrivacySection5 =>
      'Lire la Politique de confidentialité (section 5)';

  @override
  String get notNow => 'Pas maintenant';

  @override
  String get iAgree => 'J’accepte';

  @override
  String get settings => 'Réglages';

  @override
  String get appearance => 'Apparence';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get language => 'Langue';

  @override
  String get appLanguage => 'Langue de l’application';

  @override
  String get followPhone => 'Comme mon téléphone';

  @override
  String get relationshipWords => 'Termes de parenté';

  @override
  String get notifications => 'Notifications';

  @override
  String get reminders => 'Rappels';

  @override
  String get remindersSubtitle => 'Anniversaires, commémorations et événements';

  @override
  String get helpFaqs => 'Aide et FAQ';

  @override
  String get helpFaqsSubtitle =>
      'Ajouter des proches, rejoindre une famille, revendiquer votre profil…';

  @override
  String get replayTour => 'Revoir la visite guidée';

  @override
  String get replayTourSubtitle =>
      'La visite guidée se lancera la prochaine fois que vous ouvrirez une famille';

  @override
  String get replayTourDone =>
      'C’est fait. Ouvrez une famille pour revoir la visite.';

  @override
  String get privacyLegal => 'Confidentialité et mentions légales';

  @override
  String get allowHealth =>
      'Autoriser la conservation de mes informations de santé';

  @override
  String get allowHealthSubtitle =>
      'Nécessaire pour ajouter des fiches de santé. Si vous le désactivez, les fiches existantes sont conservées jusqu’à ce que vous les supprimiez, mais aucune nouvelle ne peut être ajoutée.';

  @override
  String get about => 'À propos';

  @override
  String get server => 'Serveur';

  @override
  String get logOut => 'Se déconnecter';

  @override
  String get deleteMyAccount => 'Supprimer mon compte';

  @override
  String get englishOnlyNote =>
      'Les antécédents de santé, l’import et l’export GEDCOM, les options d’impression, les articles d’aide et les documents juridiques sont pour l’instant en anglais.';

  @override
  String get remindersMaster =>
      'Rappels d’anniversaires, de commémorations et d’événements';

  @override
  String get remindAhead => 'Me prévenir à l’avance';

  @override
  String get remindAheadSubtitle =>
      'Vous en recevez toujours un le jour même aussi';

  @override
  String daysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours avant',
      one: '1 jour avant',
      zero: 'Le jour même seulement',
    );
    return '$_temp0';
  }

  @override
  String get remindAt => 'À';

  @override
  String get timeZone => 'Fuseau horaire';

  @override
  String usePhoneZone(String zone) {
    return 'Utiliser celui du téléphone : $zone';
  }

  @override
  String get matchesPhone => 'Identique à ce téléphone';

  @override
  String get emailHeading => 'E-mail';

  @override
  String get emailReminders => 'M’envoyer aussi les rappels par e-mail';

  @override
  String get emailRemindersSubtitle =>
      'Les mêmes rappels, envoyés aussi à votre adresse e-mail';

  @override
  String get weeklyDigest => 'Résumé familial hebdomadaire';

  @override
  String get weeklyDigestSubtitle =>
      'Le dimanche soir : ce qui arrive, les nouveaux souvenirs et les nouveaux proches';

  @override
  String get sendTest => 'M’envoyer une notification de test';

  @override
  String get remindersWhere =>
      'Les rappels arrivent sur chaque téléphone où vous êtes connecté, et dans votre boîte de réception.';

  @override
  String get accountDeleted => 'Votre compte a été supprimé. Ó dàbọ̀.';

  @override
  String get cantBeUndone => 'C’est irréversible.';

  @override
  String get deleted => 'Supprimé';

  @override
  String get kept => 'Conservé';

  @override
  String get delAccountData =>
      'Votre compte, votre connexion, vos appareils, notifications et réglages.';

  @override
  String get delYourContent =>
      'Les souvenirs, événements et fiches de santé que vous avez ajoutés, avec leurs photos, vidéos et messages vocaux.';

  @override
  String get delYourHealth =>
      'Les fiches de santé de votre propre profil, quel que soit leur auteur.';

  @override
  String get delSoleFamilies =>
      'Toute famille dont vous êtes le seul membre, avec tout son contenu.';

  @override
  String get keptProfile =>
      'Votre profil dans chaque arbre familial, qui n’est plus lié à vous. Les proches ont construit l’arbre ensemble ; un administrateur de la famille peut le modifier ou le retirer.';

  @override
  String get keptFamilies =>
      'Les familles comptant d’autres membres continuent. Si vous en êtes le Propriétaire, l’administrateur (ou le membre) le plus ancien le devient.';

  @override
  String get readPrivacy => 'Lire la Politique de confidentialité';

  @override
  String get yourPassword => 'Votre mot de passe';

  @override
  String typeToConfirm(String word) {
    return 'Tapez $word pour confirmer';
  }

  @override
  String get deleteForGood => 'Supprimer définitivement mon compte';

  @override
  String get exportFirst =>
      'Vous préférez garder vos souvenirs ? Exportez d’abord votre arbre depuis le menu ⓘ de la famille → GEDCOM.';

  @override
  String get account => 'Compte';

  @override
  String get settingsHelp => 'Réglages et aide';

  @override
  String get family => 'Famille';

  @override
  String get yourFamilies => 'Vos familles';

  @override
  String get atAGlance => 'En un coup d’œil';

  @override
  String get startNewTree => 'Créer un nouvel arbre familial';

  @override
  String get joinWithCode => 'Rejoindre avec un code d’invitation';

  @override
  String get inviteCode => 'Code d’invitation';

  @override
  String get check => 'Vérifier';

  @override
  String inviteStatus(String status) {
    return 'Cette invitation est $status.';
  }

  @override
  String get inviteExpired => 'expirée';

  @override
  String get inviteUsedUp => 'épuisée';

  @override
  String get inviteRevoked => 'révoquée';

  @override
  String joinFamilyQ(String family) {
    return 'Rejoindre $family ?';
  }

  @override
  String joinAs(String role) {
    return 'Vous rejoindrez en tant que $role.';
  }

  @override
  String joinAsLinked(String role, String person) {
    return 'Vous rejoindrez en tant que $role, lié à $person dans l’arbre.';
  }

  @override
  String get cancel => 'Annuler';

  @override
  String get join => 'Rejoindre';

  @override
  String welcomeLinked(String family) {
    return 'Bienvenue dans la famille $family ! Vous êtes déjà lié à votre profil dans l’arbre.';
  }

  @override
  String welcomeClaim(String family) {
    return 'Bienvenue dans la famille $family ! Trouvez-vous dans l’arbre, touchez votre fiche et choisissez « C’est moi ».';
  }

  @override
  String get roleOwner => 'Propriétaire';

  @override
  String get roleAdmin => 'Administrateur';

  @override
  String get roleEditor => 'Éditeur';

  @override
  String get roleContributor => 'Contributeur';

  @override
  String get roleViewer => 'Lecteur';

  @override
  String get welcomeToIran => 'Bienvenue sur Ìran';

  @override
  String welcomeName(String name) {
    return 'Bienvenue, $name !';
  }

  @override
  String get familyAlreadyOn => 'Votre famille est-elle déjà sur Ìran ?';

  @override
  String get step1Title => 'Obtenez un code d’invitation';

  @override
  String get step1Body =>
      'Demandez à un proche qui gère votre famille sur Ìran de vous envoyer un code, comme K7MQ-4XPA.';

  @override
  String get step2Title => 'Rejoignez la famille';

  @override
  String get step2Body =>
      'Touchez « Rejoindre avec un code » ci-dessous et saisissez-le.';

  @override
  String get step3Title => 'Revendiquez votre profil';

  @override
  String get step3Body =>
      'Vos proches vous ont peut-être déjà ajouté. Touchez votre fiche dans l’arbre et choisissez « C’est moi ».';

  @override
  String get joinWithCodeShort => 'Rejoindre avec un code';

  @override
  String get or => 'ou';

  @override
  String get thenInvite =>
      'Invitez ensuite vos proches depuis le menu ⓘ de la famille.';

  @override
  String get stepJoinOrStart => 'Rejoindre ou créer une famille';

  @override
  String get stepClaim => 'Revendiquez votre profil avec « C’est moi »';

  @override
  String get stepWords => 'Choisissez vos termes de parenté';

  @override
  String get comingUp => 'À venir';

  @override
  String get next30 => '30 prochains jours';

  @override
  String get loading => 'Chargement…';

  @override
  String get nothingSoon =>
      'Rien dans les 30 prochains jours. Les anniversaires apparaissent ici dès que les proches ont une date de naissance.';

  @override
  String get gettingStarted => 'Pour commencer';

  @override
  String xOfY(int done, int total) {
    return '$done sur $total';
  }

  @override
  String get gettingStartedHint =>
      'Les termes de parenté sont dans les Réglages ; touchez votre fiche dans un arbre pour « C’est moi ».';

  @override
  String get today => 'Aujourd’hui';

  @override
  String get tomorrow => 'Demain';

  @override
  String inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dans $count jours',
      one: 'Dans 1 jour',
    );
    return '$_temp0';
  }

  @override
  String yourRole(String role) {
    return 'Votre rôle : $role';
  }

  @override
  String get inviteRelative => 'Inviter un proche';

  @override
  String get editFamilyDetails => 'Modifier la famille';

  @override
  String get familyDues => 'Cotisations familiales';

  @override
  String get familyBookMenu => 'Livre de famille (PDF imprimable)';

  @override
  String get relationshipWordsMenu =>
      'Termes de parenté (yoruba, igbo, haoussa…)';

  @override
  String get gedcomMenu => 'Importer et exporter (GEDCOM)';

  @override
  String get familyDetails => 'Détails de la famille';

  @override
  String get navTree => 'Arbre';

  @override
  String get navMemories => 'Souvenirs';

  @override
  String get navCalendar => 'Calendrier';

  @override
  String get navMap => 'Carte';

  @override
  String get tourTreeTitle => 'Votre arbre familial';

  @override
  String get tourTreeBody =>
      'Pincez ou faites défiler pour zoomer, et faites glisser pour vous déplacer. Les parents sont au-dessus de leurs enfants ; des traits ocre relient les couples.';

  @override
  String get tourYouTitle => 'C’est vous';

  @override
  String get tourAnyoneTitle => 'Touchez n’importe qui';

  @override
  String get tourYouBody =>
      'Touchez une fiche pour voir les détails, photos, souvenirs et antécédents de santé de la personne. Ìran vous indique aussi votre lien de parenté.';

  @override
  String get tourAnyoneBody =>
      'Touchez une fiche pour voir les détails. Si vous êtes déjà dans l’arbre, touchez votre propre fiche et choisissez « C’est moi » pour lier votre compte.';

  @override
  String get tourSearchTitle => 'Trouver quelqu’un';

  @override
  String get tourSearchBody =>
      'Cherchez par nom, nom de jeune fille ou ville d’origine (accents facultatifs), et filtrez par génération, vivants ou décédés, ou votre lignée directe.';

  @override
  String get tourControlsTitle => 'Zoomer, ajuster et imprimer';

  @override
  String get tourControlsBody =>
      'Affichez tout l’arbre à l’écran, imprimez-le ou enregistrez-le en PDF, et revenez à vous en un geste.';

  @override
  String get tourNavTitle => 'Souvenirs, calendrier et carte';

  @override
  String get tourNavBody =>
      'Les vieilles photos, vidéos et messages vocaux sont dans Souvenirs. Les anniversaires et événements familiaux sont dans le Calendrier. La Carte montre comment la famille s’est dispersée depuis ses racines.';

  @override
  String get tourInfoTitle => 'Détails de la famille';

  @override
  String get tourInfoBody =>
      'L’histoire de la famille, les invitations et l’import ou l’export de l’arbre. L’aide et la FAQ sont dans les Réglages quand vous en avez besoin.';

  @override
  String tourCount(int index, int total) {
    return '$index SUR $total';
  }

  @override
  String get closeTour => 'Fermer la visite';

  @override
  String get back => 'Retour';

  @override
  String get next => 'Suivant';

  @override
  String get letsGo => 'C’est parti';

  @override
  String get startYourTree => 'Commencez votre arbre';

  @override
  String get startYourTreeBody =>
      'Ajoutez n’importe qui : vous-même, un grand-parent ou un ancêtre qui n’a jamais eu de téléphone. Les proches pourront revendiquer leur profil en rejoignant la famille.';

  @override
  String get addFirstPerson => 'Ajouter la première personne';

  @override
  String get askEditor => 'Demandez à un éditeur d’ajouter des personnes.';

  @override
  String areYou(String name) {
    return 'Êtes-vous $name ?';
  }

  @override
  String get claimBody =>
      'Votre compte sera lié à ce profil. Votre fiche affichera « Vous », et l’application pourra vous dire votre lien avec chacun. Chaque profil ne peut être revendiqué que par un seul compte.';

  @override
  String get yesThisIsMe => 'Oui, c’est moi';

  @override
  String linkedAs(String name) {
    return 'C’est lié ! Vous êtes $name dans cet arbre.';
  }

  @override
  String get zoomOut => 'Dézoomer';

  @override
  String get zoomIn => 'Zoomer';

  @override
  String get fitTree => 'Ajuster l’arbre';

  @override
  String get printPdf => 'Imprimer ou enregistrer en PDF';

  @override
  String get me => 'Moi';

  @override
  String get searchHint => 'Nom, nom de jeune fille, ville d’origine…';

  @override
  String get clearSearch => 'Effacer la recherche et les filtres';

  @override
  String get filters => 'Filtres';

  @override
  String get noOneMatchesHint =>
      'Personne ne correspond. Essayez un prénom, un nom de jeune fille ou une ville d’origine.';

  @override
  String get noMatches => 'Aucun résultat';

  @override
  String matchCursor(int index, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '1 résultat',
    );
    return '$index sur $_temp0';
  }

  @override
  String xOfPeople(int shown, int total) {
    return '$shown sur $total personnes';
  }

  @override
  String get previousMatch => 'Résultat précédent';

  @override
  String get nextMatch => 'Résultat suivant';

  @override
  String get filterTree => 'Filtrer l’arbre';

  @override
  String get reset => 'Réinitialiser';

  @override
  String get status => 'Statut';

  @override
  String get everyone => 'Tout le monde';

  @override
  String get living => 'Vivants';

  @override
  String get deceased => 'Décédés';

  @override
  String get gender => 'Sexe';

  @override
  String get all => 'Tous';

  @override
  String get male => 'Homme';

  @override
  String get female => 'Femme';

  @override
  String get generation => 'Génération';

  @override
  String get genEldest => '1re (aînée)';

  @override
  String genN(int n) {
    return '${n}e';
  }

  @override
  String get myLineOnly => 'Seulement ma lignée directe';

  @override
  String get myLineOnlySubtitle =>
      'Vous, vos parents, grands-parents… et vos enfants, petits-enfants…';

  @override
  String get noOneMatches => 'Personne ne correspond';

  @override
  String showPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count personnes',
      one: 'Afficher 1 personne',
    );
    return '$_temp0';
  }

  @override
  String lifeBorn(String name) {
    return 'Naissance de $name';
  }

  @override
  String lifeMarried(String name) {
    return 'Mariage avec $name';
  }

  @override
  String lifeChildBorn(String gender, String name) {
    String _temp0 = intl.Intl.selectLogic(
      gender,
      {
        'MALE': 'Naissance de son fils',
        'FEMALE': 'Naissance de sa fille',
        'other': 'Naissance de son enfant',
      },
    );
    return '$_temp0 $name';
  }

  @override
  String lifeGrandchildBorn(String gender, String name) {
    String _temp0 = intl.Intl.selectLogic(
      gender,
      {
        'MALE': 'Naissance de son petit-fils',
        'FEMALE': 'Naissance de sa petite-fille',
        'other': 'Naissance de son petit-enfant',
      },
    );
    return '$_temp0 $name';
  }

  @override
  String lifeLostParent(String gender, String name) {
    String _temp0 = intl.Intl.selectLogic(
      gender,
      {
        'MALE': 'Décès de son père',
        'FEMALE': 'Décès de sa mère',
        'other': 'Décès de son parent',
      },
    );
    return '$_temp0 $name';
  }

  @override
  String lifeLostSpouse(String gender, String name) {
    String _temp0 = intl.Intl.selectLogic(
      gender,
      {
        'MALE': 'Décès de son mari',
        'FEMALE': 'Décès de sa femme',
        'other': 'Décès de son conjoint',
      },
    );
    return '$_temp0 $name';
  }

  @override
  String lifeLostChild(String gender, String name) {
    String _temp0 = intl.Intl.selectLogic(
      gender,
      {
        'MALE': 'Décès de son fils',
        'FEMALE': 'Décès de sa fille',
        'other': 'Décès de son enfant',
      },
    );
    return '$_temp0 $name';
  }

  @override
  String lifeDied(String name) {
    return 'Décès de $name';
  }

  @override
  String get tabProfile => 'Profil';

  @override
  String get tabLife => 'Vie';

  @override
  String personsLife(String name) {
    return 'La vie de $name';
  }

  @override
  String get lifeBuiltFrom =>
      'Construite à partir de l’arbre familial et des souvenirs partagés par les proches.';

  @override
  String get loadingMemories => 'Chargement des souvenirs…';

  @override
  String get lifeEmpty =>
      'Rien à afficher pour l’instant. Ajoutez une date de naissance, des proches ou un souvenir pour commencer son histoire.';

  @override
  String get recent50 =>
      'Affichage des 50 souvenirs les plus récents. Voir Souvenirs pour le reste.';

  @override
  String get voiceNote => 'Message vocal';

  @override
  String sharedBy(String name) {
    return 'Partagé par $name';
  }

  @override
  String calledName(String name) {
    return 'Appelé·e « $name »';
  }

  @override
  String get close => 'Fermer';

  @override
  String get thisIsMe => 'C’est moi';

  @override
  String get edit => 'Modifier';

  @override
  String get inviteToClaim => 'Inviter à revendiquer';

  @override
  String get addRelativeTooltip => 'Ajouter un proche';

  @override
  String get addRelative => 'Ajouter un proche';

  @override
  String get addParent => 'Ajouter un parent';

  @override
  String get addChild => 'Ajouter un enfant';

  @override
  String get addSpouse => 'Ajouter un conjoint';

  @override
  String get addSibling => 'Ajouter un frère ou une sœur';

  @override
  String get fullPage => 'Page complète et frise de vie';

  @override
  String get healthHistory => 'Antécédents de santé';

  @override
  String get healthMine =>
      'Génotype, maladies, allergies. Vous choisissez qui voit chaque élément';

  @override
  String healthTheirs(String name) {
    return 'Ce que la famille de $name a partagé avec vous';
  }

  @override
  String get oriki => 'Oríkì';

  @override
  String get lifeStory => 'Histoire de vie';

  @override
  String get contact => 'Contact';

  @override
  String get tapToCall => 'Toucher pour appeler';

  @override
  String get openInMaps => 'Ouvrir dans Plans';

  @override
  String get memories => 'Souvenirs';

  @override
  String get youChip => 'Vous';

  @override
  String get rememberedChip => 'En mémoire';

  @override
  String get dateUnknown => 'Date inconnue';

  @override
  String get factBorn => 'Naissance';

  @override
  String get factDied => 'Décès';

  @override
  String get factPlaceOfBirth => 'Lieu de naissance';

  @override
  String get factHometown => 'Ville d’origine';

  @override
  String get factLivesIn => 'Vit à';

  @override
  String get factLastLivedIn => 'A vécu en dernier à';

  @override
  String get factOccupation => 'Profession';

  @override
  String get factEducation => 'Études';

  @override
  String get noMemoriesYet => 'Pas encore de souvenirs.';

  @override
  String get addMemory => 'Ajouter un souvenir';

  @override
  String get generations => 'Générations';

  @override
  String get wholeFamily => 'Toute la famille';

  @override
  String get personal => 'Personnel';

  @override
  String get noMemoriesHere => 'Pas encore de souvenirs ici.';

  @override
  String genShort(int n) {
    return 'Gén. $n';
  }

  @override
  String get playVideo => 'Lire la vidéo';

  @override
  String voiceNoteN(int n) {
    return 'Message vocal $n';
  }

  @override
  String addedBy(String name) {
    return 'Ajouté par $name';
  }

  @override
  String get chooseVideo => 'Choisir une vidéo';

  @override
  String get recordVideo => 'Filmer une vidéo (3 minutes max.)';

  @override
  String get voice => 'Voix';

  @override
  String uploadingItem(String what, int index, int total) {
    return 'Envoi : $what $index sur $total…';
  }

  @override
  String uploadingVideoPct(int index, int total, int percent) {
    return 'Envoi de la vidéo $index sur $total… $percent %';
  }

  @override
  String get kindPhoto => 'photo';

  @override
  String get kindVideo => 'vidéo';

  @override
  String get kindVoiceNote => 'message vocal';

  @override
  String get tagSomeone =>
      'Identifiez au moins une personne pour un souvenir personnel.';

  @override
  String get save => 'Enregistrer';

  @override
  String get people => 'Personnes';

  @override
  String generationN(int n) {
    return 'Génération $n';
  }

  @override
  String get title => 'Titre';

  @override
  String get giveTitle => 'Donnez-lui un titre';

  @override
  String get theStory => 'L’histoire';

  @override
  String get place => 'Lieu';

  @override
  String get date => 'Date';

  @override
  String get mediaHeading => 'Photos, vidéos et messages vocaux';

  @override
  String get photos => 'Photos';

  @override
  String get video => 'Vidéo';

  @override
  String get uploaded => 'Envoyé';

  @override
  String get mediaHint =>
      'Touchez une photo pour la changer, ou un message vocal pour l’écouter. Tout est envoyé quand vous touchez Enregistrer.';

  @override
  String get whoAbout => 'De qui parle ce souvenir ?';

  @override
  String get whoIn => 'Qui y figure ? (facultatif)';

  @override
  String get addEvent => 'Ajouter un événement';

  @override
  String get calendarEmpty =>
      'Rien ici pour l’instant. Ajoutez des dates de naissance et de mariage dans l’arbre : elles apparaîtront ici automatiquement.';

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count jours',
      one: 'Il y a 1 jour',
    );
    return '$_temp0';
  }

  @override
  String get nextWeek => 'La semaine prochaine';

  @override
  String inWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dans $count semaines',
      one: 'Dans 1 semaine',
    );
    return '$_temp0';
  }

  @override
  String get mapTitle => 'Votre famille sur la carte';

  @override
  String mapLocating(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Localisation de $count lieux ($names). Revenez dans une minute.',
      one: 'Localisation d’un lieu ($names). Revenez dans une minute.',
    );
    return '$_temp0';
  }

  @override
  String get mapEmpty =>
      'Ajoutez une ville d’origine, un lieu de naissance et une ville de résidence aux profils, et Ìran dessinera comment votre famille s’est dispersée, de vos racines jusqu’à aujourd’hui.';

  @override
  String get checkAgain => 'Vérifier à nouveau';

  @override
  String howSpread(String family) {
    return 'Comment la famille $family s’est dispersée';
  }

  @override
  String get stop => 'Arrêter';

  @override
  String get playGenerations => 'Faire défiler les générations';

  @override
  String get allGenerations => 'Toutes les générations';

  @override
  String upToGeneration(int n) {
    return 'Jusqu’à la génération $n';
  }

  @override
  String get familyRoots => 'Racines familiales';

  @override
  String get bornHere => 'Né·e ici';

  @override
  String get livesHere => 'Vit ici';

  @override
  String get lastLivedHere => 'A vécu ici en dernier';

  @override
  String get moves => 'Déplacements';

  @override
  String get noMoves =>
      'Aucun déplacement pour l’instant : tout le monde vit là d’où vient la famille.';

  @override
  String nPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: '1 personne',
    );
    return '$_temp0';
  }

  @override
  String stillLocating(String names) {
    return 'Localisation en cours : $names. Revenez dans une minute.';
  }

  @override
  String couldntFind(String names) {
    return 'Introuvable : $names. Vérifiez l’orthographe, ou ajoutez l’État ou le pays.';
  }

  @override
  String tributeTo(String name) {
    return 'Un hommage à $name';
  }

  @override
  String get tributeHint =>
      'Un souvenir, une prière, ce qu’il ou elle vous a appris…';

  @override
  String get post => 'Publier';

  @override
  String rememberingName(String name) {
    return 'En souvenir de $name';
  }

  @override
  String couldntLoadTributes(String error) {
    return 'Impossible de charger les hommages : $error';
  }

  @override
  String firstCandle(String name) {
    return 'Soyez le premier à allumer une bougie pour $name.';
  }

  @override
  String candlesLit(int candles, int lighters) {
    String _temp0 = intl.Intl.pluralLogic(
      candles,
      locale: localeName,
      other: '$candles bougies allumées',
      one: '1 bougie allumée',
    );
    String _temp1 = intl.Intl.pluralLogic(
      lighters,
      locale: localeName,
      other: '$lighters proches',
      one: '1 proche',
    );
    return '$_temp0 par $_temp1';
  }

  @override
  String get litToday => 'Vous en avez allumé une aujourd’hui';

  @override
  String get lightCandle => 'Allumer une bougie';

  @override
  String get writeTribute => 'Écrire un hommage';

  @override
  String get removeTribute => 'Retirer l’hommage';

  @override
  String showAllTributes(int count) {
    return 'Afficher les $count hommages';
  }

  @override
  String get newDues => 'Nouvelle cotisation';

  @override
  String get duesEmptyAdmin =>
      'Aucune cotisation pour l’instant. Lancez-en une pour une réunion, des obsèques, un soutien scolaire ou un projet familial : choisissez qui doit payer et enregistrez les paiements à mesure qu’ils arrivent.';

  @override
  String get duesEmptyMember =>
      'Aucune cotisation pour l’instant. Quand un administrateur en lancera une, vous la verrez ici avec votre statut.';

  @override
  String get closed => 'Clôturée';

  @override
  String amountEach(String amount) {
    return '$amount chacun';
  }

  @override
  String dueOn(String date) {
    return 'échéance le $date';
  }

  @override
  String collectedOf(String collected, String expected, int paid, int payers) {
    return '$collected sur $expected · $paid sur $payers ont payé';
  }

  @override
  String get youPaid => 'Vous avez payé';

  @override
  String get paidStatus => 'Payé';

  @override
  String get youPartPaid => 'Paiement partiel';

  @override
  String get partPaid => 'Partiel';

  @override
  String get youOwe => 'À payer';

  @override
  String get notPaid => 'Non payé';

  @override
  String get deleteDuesQ => 'Supprimer cette cotisation ?';

  @override
  String get deleteDuesBody =>
      'Cela supprime la cotisation et tous les paiements enregistrés.';

  @override
  String get delete => 'Supprimer';

  @override
  String paymentFrom(String name) {
    return 'Paiement de $name';
  }

  @override
  String amountIn(String currency) {
    return 'Montant ($currency)';
  }

  @override
  String get transfer => 'Virement';

  @override
  String get cash => 'Espèces';

  @override
  String get pos => 'TPE';

  @override
  String get other => 'Autre';

  @override
  String paidOn(String date) {
    return 'Payé le $date';
  }

  @override
  String get noteOptional => 'Note (facultatif)';

  @override
  String get noteHint => 'ex. référence bancaire';

  @override
  String get amountError => 'Saisissez un montant comme 20000 ou 20,000.50';

  @override
  String get recordPayment => 'Enregistrer un paiement';

  @override
  String get reopen => 'Rouvrir';

  @override
  String get closeDues => 'Clôturer (plus de paiements)';

  @override
  String get adminsOnlySee =>
      'Seuls les administrateurs voient les paiements de chacun. Vous voyez les vôtres.';

  @override
  String paidAmount(String amount) {
    return 'Payé $amount';
  }

  @override
  String paidToGo(String paid, String left) {
    return '$paid payé · reste $left';
  }

  @override
  String get deletePayment => 'Supprimer le paiement';

  @override
  String get noPaymentsYet => 'Aucun paiement pour l’instant';

  @override
  String recordedBy(String name) {
    return 'enregistré par $name';
  }

  @override
  String youSuffix(String name) {
    return '$name (vous)';
  }

  @override
  String get choosePayer => 'Choisissez au moins une personne qui paie';

  @override
  String get editDues => 'Modifier la cotisation';

  @override
  String get whatFor => 'C’est pour quoi ? *';

  @override
  String get whatForHint => 'ex. cotisation pour la réunion de décembre';

  @override
  String get giveName => 'Donnez-lui un nom';

  @override
  String get detailsOptional => 'Détails (facultatif)';

  @override
  String get detailsHint => 'Compte à créditer, ce que cela couvre…';

  @override
  String get amountEachLabel => 'Montant par personne *';

  @override
  String get amountShortError => 'Saisissez un montant comme 20,000';

  @override
  String get noDueDate => 'Pas d’échéance';

  @override
  String dueDate(String date) {
    return 'Échéance : $date';
  }

  @override
  String get everyoneSees => 'Tout le monde voit qui a payé';

  @override
  String get everyoneSeesOff =>
      'Désactivé : les membres ne voient que leur statut et les totaux';

  @override
  String whoPays(int count) {
    return 'Qui paie ($count)';
  }

  @override
  String get livingAdults => 'Adultes vivants';

  @override
  String get none => 'Aucun';

  @override
  String get deceasedOne => 'Décédé·e';

  @override
  String get startCollecting => 'Commencer la collecte';

  @override
  String get duesNoMoney =>
      'Ìran tient le registre ; l’argent se paie comme d’habitude (virement, espèces). Les administrateurs enregistrent chaque paiement à son arrivée.';

  @override
  String get chooseGallery => 'Choisir dans la galerie';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String addParentsFirst(String name) {
    return 'Ajoutez d’abord les parents de $name, pour pouvoir y rattacher le frère ou la sœur.';
  }

  @override
  String editName(String name) {
    return 'Modifier $name';
  }

  @override
  String newParentOf(String name) {
    return 'Nouveau parent de $name';
  }

  @override
  String newChildOf(String name) {
    return 'Nouvel enfant de $name';
  }

  @override
  String newSpouseOf(String name) {
    return 'Nouveau conjoint de $name';
  }

  @override
  String newSiblingOf(String name) {
    return 'Nouveau frère ou sœur de $name';
  }

  @override
  String get addPhoto => 'Ajouter une photo';

  @override
  String get changePhoto => 'Changer la photo';

  @override
  String get remove => 'Retirer';

  @override
  String get uploadingPhoto => 'Envoi de la photo…';

  @override
  String get photoPreview =>
      'Aperçu. La photo est enregistrée quand vous touchez Enregistrer.';

  @override
  String alsoChildOf(String name) {
    return 'Aussi enfant de $name';
  }

  @override
  String get sectionName => 'Nom';

  @override
  String get firstName => 'Prénom';

  @override
  String get middleName => 'Deuxième prénom';

  @override
  String get surname => 'Nom de famille';

  @override
  String get maidenName => 'Nom de jeune fille';

  @override
  String get maidenNameHint => 'Nom de famille avant le mariage';

  @override
  String get familyCallsThem => 'Comment la famille l’appelle';

  @override
  String get familyCallsThemHint => 'ex. Pa Adewale, Mama Abike';

  @override
  String get nameMeaning => 'Signification du nom';

  @override
  String get nameMeaningHint => 'ex. La couronne est rentrée à la maison';

  @override
  String get notSet => 'Non renseigné';

  @override
  String get sectionLife => 'Vie';

  @override
  String get dateOfBirth => 'Date de naissance';

  @override
  String get livingSwitch => 'En vie';

  @override
  String get dateOfDeath => 'Date de décès (si connue)';

  @override
  String get hometownField => 'Ville d’origine (d’où vient la famille)';

  @override
  String get hometownHint => 'ex. Ogbomoso';

  @override
  String get livesInField => 'Vit à (ville)';

  @override
  String get lastLivedInField => 'A vécu en dernier à (ville)';

  @override
  String get educationHint => 'ex. Licence de génie civil, Université d’Ibadan';

  @override
  String get orikiField => 'Oríkì (poésie de louange)';

  @override
  String get orikiHint =>
      'Les vers que la famille récite pour la personne ou sa lignée, un par ligne';

  @override
  String get phoneNumber => 'Numéro de téléphone';

  @override
  String get phoneError =>
      'Utilisez des chiffres, avec l’indicatif du pays, ex. +234…';

  @override
  String get currentAddress => 'Adresse actuelle';

  @override
  String get socialMedia => 'Réseaux sociaux';

  @override
  String get addSocial => 'Ajouter un réseau social';

  @override
  String get required => 'Obligatoire';

  @override
  String get clear => 'Effacer';

  @override
  String inviteName(String name) {
    return 'Inviter $name';
  }

  @override
  String get whatCanTheyDo => 'Que peut-il ou elle faire ?';

  @override
  String get helpViewer => 'Peut voir l’arbre, les souvenirs et le calendrier';

  @override
  String get helpContributor =>
      'Peut aussi ajouter des souvenirs et des événements';

  @override
  String get helpEditor => 'Peut aussi ajouter et modifier des personnes';

  @override
  String get helpAdmin => 'Peut aussi inviter et gérer les membres';

  @override
  String get alreadyOnTree => 'Figure-t-il ou elle déjà dans l’arbre ?';

  @override
  String get linkingHelp =>
      'Le lien permet de rejoindre la famille déjà relié à son profil';

  @override
  String get noNotSure => 'Non / je ne sais pas';

  @override
  String yesTheyAre(String name) {
    return 'Oui, c’est $name';
  }

  @override
  String get createInviteCode => 'Créer un code d’invitation';

  @override
  String get shareThisCode => 'Partagez ce code';

  @override
  String worksOnceExpires(String date) {
    return 'Valable une fois · expire le $date';
  }

  @override
  String get copyCode => 'Copier le code';

  @override
  String get copyMessage => 'Copier le message';

  @override
  String get pasteIt => 'Collez-le dans WhatsApp, un SMS ou un e-mail.';

  @override
  String get codeCopied => 'Code copié';

  @override
  String get messageCopied => 'Message copié';

  @override
  String inviteMessage(String family, String code) {
    return 'Rejoins la famille $family sur Ìran, notre application d’arbre familial. Installe Ìran, crée un compte, touche « + Famille » → « Rejoindre avec un code d’invitation » et saisis : $code';
  }

  @override
  String inviteMessageLinked(String family, String person, String code) {
    return 'Rejoins la famille $family sur Ìran, notre application d’arbre familial (ton profil, $person, est déjà dans l’arbre). Installe Ìran, crée un compte, touche « + Famille » → « Rejoindre avec un code d’invitation » et saisis : $code';
  }

  @override
  String get newFamily => 'Nouvelle famille';

  @override
  String get create => 'Créer';

  @override
  String get addLogo => 'Ajouter un logo ou un blason';

  @override
  String get changeLogo => 'Changer le logo';

  @override
  String get removeLogo => 'Retirer le logo';

  @override
  String get logoLater =>
      'Vous pourrez ajouter un logo après avoir créé la famille.';

  @override
  String get uploadingLogo => 'Envoi du logo…';

  @override
  String get logoPreview =>
      'Aperçu. Le logo est enregistré quand vous touchez Enregistrer.';

  @override
  String get familyName => 'Nom de la famille *';

  @override
  String get familyNameHint => 'ex. famille Ogunleye';

  @override
  String get giveFamilyName => 'Donnez un nom à la famille';

  @override
  String get origin => 'Origine';

  @override
  String get originHint => 'ex. Ogbomoso, État d’Oyo';

  @override
  String get motto => 'Devise familiale ou vers d’oríkì';

  @override
  String get aboutFamily => 'À propos de la famille';

  @override
  String get aboutFamilyHint =>
      'Un clan, une lignée ou un foyer : qui vous êtes et d’où vous venez';

  @override
  String get reminderSettings => 'Réglages des rappels';

  @override
  String get inboxEmpty =>
      'Pas encore de notifications. Les rappels d’anniversaires, de commémorations et d’événements apparaîtront ici.';

  @override
  String couldntRecord(String error) {
    return 'Impossible de lancer l’enregistrement : $error';
  }

  @override
  String get nothingRecorded => 'Rien n’a été enregistré. Réessayez.';

  @override
  String get recordHelp =>
      'Enregistrez une histoire, un salut ou un chant, jusqu’à 5 minutes. Tenez le téléphone près de la personne qui parle.';

  @override
  String recordingLeft(String time) {
    return 'Enregistrement… $time restantes';
  }

  @override
  String get startRecording => 'Démarrer l’enregistrement';

  @override
  String get recordAgain => 'Réenregistrer';

  @override
  String get useIt => 'Utiliser';

  @override
  String get savedForFamily => 'Enregistré pour toute la famille';

  @override
  String get saveOrUndo => 'Enregistrez ou annulez d’abord vos modifications';

  @override
  String wordsIntroEdit(String family) {
    return 'Voici les termes de départ d’Ìran. Si votre famille dit autrement, modifiez-les ici : tous les membres de la famille $family verront vos termes. Videz une case pour revenir à la valeur par défaut.';
  }

  @override
  String wordsIntroView(String family) {
    return 'Les termes utilisés par la famille $family. Les administrateurs peuvent les modifier.';
  }

  @override
  String get wordsDraft =>
      'Les termes par défaut en yoruba, igbo, haoussa et arabe sont une première version. Corrigez tout ce qui ne sonne pas juste.';

  @override
  String defaultTerm(String term) {
    return 'Par défaut : $term';
  }

  @override
  String get kinshipSheetIntro =>
      'Comment Ìran nomme vos proches. Le yoruba, le haoussa et l’arabe vont plus loin que l’anglais : aîné ou cadet, côté paternel ou maternel.';

  @override
  String get evReunion => 'Réunion de famille';

  @override
  String get evWedding => 'Mariage';

  @override
  String get evNaming => 'Cérémonie de baptême';

  @override
  String get evFuneral => 'Obsèques / commémoration';

  @override
  String get evBirthday => 'Fête d’anniversaire';

  @override
  String get evMeeting => 'Réunion familiale';

  @override
  String get deleteEventQ => 'Supprimer cet événement ?';

  @override
  String deleteEventBody(String title) {
    return '« $title » et toutes les réponses seront supprimés.';
  }

  @override
  String get event => 'Événement';

  @override
  String get localTime => 'Affiché à votre heure locale';

  @override
  String get areYouComing => 'Venez-vous ?';

  @override
  String get going => 'J’y vais';

  @override
  String get maybe => 'Peut-être';

  @override
  String get cantGo => 'Je ne peux pas';

  @override
  String get bringingOthers => 'Accompagné·e (conjoint, enfants…)';

  @override
  String get fewer => 'Moins';

  @override
  String get more => 'Plus';

  @override
  String get update => 'Mettre à jour';

  @override
  String rsvpCounts(int going, int maybe, int no) {
    return '$going viennent · $maybe peut-être · $no ne viennent pas';
  }

  @override
  String get newEvent => 'Nouvel événement';

  @override
  String get editEvent => 'Modifier l’événement';

  @override
  String get titleRequired => 'Titre *';

  @override
  String get eventTitleHint => 'ex. réunion de fin d’année';

  @override
  String get giveEventTitle => 'Donnez un titre à l’événement';

  @override
  String get type => 'Type';

  @override
  String get allDay => 'Toute la journée';

  @override
  String get starts => 'Début';

  @override
  String get endsOptional => 'Fin (facultatif)';

  @override
  String get timesNote =>
      'Les heures sont dans votre fuseau horaire ; les proches à l’étranger les voient dans le leur.';

  @override
  String get location => 'Lieu';

  @override
  String get locationHint => 'ex. maison familiale, Ogbomoso';

  @override
  String get details => 'Détails';

  @override
  String get offlineBanner =>
      'Vous êtes hors ligne. Affichage de ce que vous avez vu en dernier.';

  @override
  String get dataSection => 'Données';

  @override
  String get dataSaver => 'Économiseur de données';

  @override
  String get dataSaverSubtitle =>
      'Photos plus légères, pour les forfaits prépayés et les réseaux lents';

  @override
  String get calEvents => 'Événements';

  @override
  String get calBirthdays => 'Anniversaires';

  @override
  String get calAnniversaries => 'Anniversaires de mariage';

  @override
  String get calRemembrance => 'Commémorations';

  @override
  String nGoing(int count) {
    return '$count viennent';
  }

  @override
  String get relGroupParents => 'Parents';

  @override
  String get relGroupSpouses => 'Conjoints';

  @override
  String get relGroupChildren => 'Enfants';

  @override
  String get relGroupSiblings => 'Frères et sœurs';

  @override
  String get tagAdoptive => 'adoptif';

  @override
  String get tagAdopted => 'adopté';

  @override
  String get tagFoster => 'd\'accueil';

  @override
  String get tagHalf => 'demi';

  @override
  String marriageNumber(int n) {
    return 'mariage $n';
  }

  @override
  String marriedYear(String year) {
    return 'mariés en $year';
  }

  @override
  String marriageEnded(String reason) {
    String _temp0 = intl.Intl.selectLogic(
      reason,
      {
        'DIVORCED': 'divorcés',
        'SEPARATED': 'séparés',
        'WIDOWED': 'veuvage',
        'other': 'terminé',
      },
    );
    return '$_temp0';
  }

  @override
  String linkDetailsTitle(String a, String b) {
    return '$a et $b';
  }

  @override
  String get marriageDetails => 'Détails du mariage';

  @override
  String parentLinkDetails(String parent, String child) {
    return 'Comment $parent est le parent de $child';
  }

  @override
  String get weddingDate => 'Date du mariage';

  @override
  String get marriageEndedSwitch => 'Ce mariage a pris fin';

  @override
  String get endReasonLabel => 'Comment il a pris fin';

  @override
  String get endDateLabel => 'Date de fin';

  @override
  String get reasonDivorced => 'Divorce';

  @override
  String get reasonSeparated => 'Séparation';

  @override
  String get reasonWidowed => 'Décès d\'un conjoint';

  @override
  String get parentKindLabel => 'Type de parent';

  @override
  String get kindBirth => 'Parent biologique';

  @override
  String get kindAdoptive => 'Parent adoptif';

  @override
  String get kindFoster => 'Parent d\'accueil ou tuteur';

  @override
  String get adoptionDate => 'Date d\'adoption ou d\'accueil';

  @override
  String get healthBirthOnly =>
      'Les antécédents héréditaires ne suivent que les parents biologiques.';

  @override
  String get removeLink => 'Supprimer ce lien';

  @override
  String removeLinkConfirm(String a, String b) {
    return 'Supprimer le lien entre $a et $b ? Les deux profils restent dans l\'arbre.';
  }

  @override
  String get otherParentLabel => 'Autre parent';

  @override
  String get noOtherParent => 'Absent de l\'arbre / inconnu';

  @override
  String get newChildKindLabel => 'Cet enfant est';

  @override
  String get childBornToThem => 'Leur enfant biologique';

  @override
  String get childAdopted => 'Adopté';

  @override
  String get childFostered => 'Accueilli ou élevé';

  @override
  String get weddingDateOptional => 'Date du mariage (facultatif)';

  @override
  String lifeDivorced(String reason, String name) {
    String _temp0 = intl.Intl.selectLogic(
      reason,
      {
        'SEPARATED': 'Séparation d\'avec',
        'other': 'Divorce d\'avec',
      },
    );
    return '$_temp0 $name';
  }

  @override
  String lifeAdopted(String kind, String name) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'FOSTER': 'Accueil de',
        'other': 'Adoption de',
      },
    );
    return '$_temp0 $name';
  }

  @override
  String lifeLostFormerSpouse(String gender, String name) {
    String _temp0 = intl.Intl.selectLogic(
      gender,
      {
        'MALE': 'Décès de son ex-mari',
        'FEMALE': 'Décès de son ex-épouse',
        'other': 'Décès de son ex-conjoint',
      },
    );
    return '$_temp0 $name';
  }

  @override
  String get legendDivorced => 'Divorcés ou séparés';

  @override
  String get legendRaised => 'Adopté ou accueilli';

  @override
  String get whoCanSee => 'Qui peut voir ce souvenir ?';

  @override
  String get audienceFamily => 'Toute la famille';

  @override
  String get audienceNuclear => 'Famille proche';

  @override
  String get audienceExtended => 'Famille élargie';

  @override
  String get audiencePeople => 'Personnes choisies';

  @override
  String get audienceFamilyHint =>
      'Tous les membres de la famille peuvent le voir.';

  @override
  String get audienceNuclearHint =>
      'Un foyer : la personne, son mari ou sa femme actuel(le) (ou ses épouses) et ses enfants.';

  @override
  String get audienceExtendedHint =>
      'La personne, ses parents, ses enfants, ses frères et sœurs, et son conjoint actuel (ou ses épouses).';

  @override
  String get audiencePeopleHint =>
      'Seulement les personnes que vous choisissez. Vous voyez toujours ce que vous avez ajouté.';

  @override
  String get whoseHousehold => 'Le foyer de qui ?';

  @override
  String meName(String name) {
    return 'Moi ($name)';
  }

  @override
  String audienceWillSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes verront ce souvenir',
      one: '1 personne verra ce souvenir',
    );
    return '$_temp0';
  }

  @override
  String get noAccountYet => 'pas encore de compte';

  @override
  String get tagsAreNotAccess =>
      'Identifier quelqu\'un dit de qui parle le souvenir. Cela ne le partage pas avec cette personne.';

  @override
  String get chooseViewers =>
      'Choisissez au moins une personne qui peut voir ce souvenir.';

  @override
  String get claimProfileFirst =>
      'Choisissez le foyer : vous n\'avez pas encore indiqué quelle personne de l\'arbre vous êtes.';

  @override
  String get changeWhoCanSee => 'Qui peut voir';

  @override
  String get appTagline =>
      'La lignée, les souvenirs et l’histoire de votre famille';

  @override
  String get navFamilyTree => 'Arbre familial';

  @override
  String get navMigrationMap => 'Carte des migrations';

  @override
  String get navFamilyBook => 'Livre de famille';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get backToFamilies => 'Retour à vos familles';

  @override
  String get youBadge => 'Vous';

  @override
  String familyTreeTitle(String name) {
    return 'Arbre de la famille $name';
  }

  @override
  String treeGenerationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count générations',
      one: '1 génération',
    );
    return '$_temp0';
  }

  @override
  String treePeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: '1 personne',
    );
    return '$_temp0';
  }

  @override
  String get legendTitle => 'Lignes de mariage';

  @override
  String get legend1st => '1er mariage';

  @override
  String get legend2nd => '2e mariage';

  @override
  String get legend3rd => '3e mariage';

  @override
  String get legend4th => '4e mariage';

  @override
  String legendNth(int n) {
    return 'Mariage $n';
  }

  @override
  String get legendOnly => 'Mariage unique';

  @override
  String get legendPassedOn => 'Décédé(e)';

  @override
  String get legendShow => 'Lignes de mariage';

  @override
  String get scopeTitle => 'Qui est sur l’arbre ?';

  @override
  String get scopeButton => 'Qui est sur l’arbre';

  @override
  String get scopeEveryone => 'Toute la famille';

  @override
  String get scopeNuclear => 'Famille nucléaire';

  @override
  String get scopeExtended => 'Famille élargie';

  @override
  String get scopeConnection => 'Lien de parenté';

  @override
  String get scopeCustom => 'Sélection personnalisée';

  @override
  String get scopeEveryoneHint => 'Tout le monde sur l’arbre familial.';

  @override
  String get scopeNuclearHint =>
      'Un foyer : une personne, son mari ou sa femme (ou ses femmes) actuels et leurs enfants.';

  @override
  String get scopeExtendedHint =>
      'Le foyer, avec ses parents, frères et sœurs.';

  @override
  String get scopeConnectionHint =>
      'Choisissez deux personnes ou plus : seuls les parents qui les relient sont montrés.';

  @override
  String get scopeCustomHint =>
      'Choisissez des personnes, des générations entières ou une branche : seuls ceux-là apparaissent.';

  @override
  String get scopePeople => 'Personnes';

  @override
  String get scopeGenerations => 'Générations';

  @override
  String scopeGenerationN(int n) {
    return 'Génération $n';
  }

  @override
  String get scopeBranch => 'Une branche';

  @override
  String get scopeBranchHint =>
      'Une personne, toute sa descendance et les conjoints entrés par mariage';

  @override
  String get scopeNoBranch => 'Aucune branche';

  @override
  String get scopeSearchPeople => 'Chercher des personnes';

  @override
  String scopeShowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes sur l’arbre',
      one: '1 personne sur l’arbre',
    );
    return '$_temp0';
  }

  @override
  String get scopeShow => 'Afficher';

  @override
  String get scopeShowAll => 'Afficher toute la famille';

  @override
  String scopeHouseholdOf(String name) {
    return 'Le foyer de $name';
  }

  @override
  String scopeExtendedOf(String name) {
    return 'La famille élargie de $name';
  }

  @override
  String scopeConnectionOf(String names) {
    return 'Le lien entre $names';
  }

  @override
  String get scopePickTwo => 'Choisissez au moins deux personnes.';

  @override
  String get scopePickSomething =>
      'Choisissez des personnes, une génération ou une branche.';

  @override
  String scopeKinship(String from, String to, String word) {
    return '$from est $word de $to';
  }

  @override
  String get printWho => 'Qui est sur l’affiche ?';
}
