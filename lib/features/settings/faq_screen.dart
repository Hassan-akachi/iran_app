import 'package:flutter/material.dart';

import '../../core/theme.dart';

class _Faq {
  const _Faq(this.topic, this.question, this.answer);

  final String topic;
  final String question;
  final String answer;
}

/// Answers to the questions families ask most, with search.
const _faqs = <_Faq>[
  _Faq('Getting started', 'What is Ìran?',
      'A private space for your family: an interactive family tree, a library of memories and photos, and a shared calendar of birthdays, anniversaries and events. Only people invited to your family can see it.'),
  _Faq('Getting started', 'How do I start a family tree?',
      'On the home screen tap “+ Family” → “Start a new family tree”. Give it a name (for example “Ogunleye family”), then tap “Add the first person”. That can be you, a parent, or the oldest ancestor you know.'),
  _Faq('Joining', 'How do I join my family’s tree?',
      'Ask a relative who is an Owner or Admin of your family to send you an invite code (it looks like K7MQ-4XPA). Then tap “+ Family” → “Join with an invite code”, type the code, and tap Join.'),
  _Faq('Joining', 'I just created an account. What now?',
      'If your family is already on Ìran, join it with an invite code from a relative. If not, start a new family tree and invite your relatives. Either way, once you’re in, find yourself on the tree and claim your profile.'),
  _Faq('Joining', 'How do I claim my profile (“This is me”)?',
      'Relatives may have added you to the tree before you had an account. Open the family, tap your card on the tree, and tap “This is me”. Your account is then linked to that profile, and your card shows “You”. If the invite you used was made for your profile, this happens automatically.'),
  _Faq('Joining', 'Someone else claimed my profile by mistake. What do I do?',
      'Ask an Admin of the family to remove that person’s link, then claim it again. Each profile can be linked to one account only.'),
  _Faq('Family members', 'How do I add a new family member?',
      'Open the Tree, tap the person they are related to, then tap “Add relative” and choose parent, child, spouse or sibling. Fill in what you know (a first name is enough) and tap Save. You need the Editor role or higher.'),
  _Faq('Family members', 'Can I add someone who doesn’t have a phone or account?',
      'Yes. Great-grandparents, babies, anyone. A profile doesn’t need an account. If that person joins later, they claim their profile and everything already linked to it stays.'),
  _Faq('Family members', 'How do I invite a relative?',
      'Owners and Admins: open the family, tap ⓘ (family details) → “Invite a relative”. Choose their role and, if they’re already on the tree, link the invite to their profile. Share the code by WhatsApp, SMS or email. You can also tap their card and choose “Invite to claim this profile”.'),
  _Faq('Family members', 'How do I fix a mistake in someone’s profile?',
      'Tap their card on the tree and tap “Edit”. Change what you need and tap Save. If someone else edited the same profile at the same time, you’ll be asked to reload so nobody’s changes are lost.'),
  _Faq('Family members', 'What do the roles mean?',
      'Viewer: sees everything. Contributor: also adds memories and events. Editor: also adds and edits people and relationships. Admin: also invites relatives and manages members. Owner: also manages Admins and can delete the family.'),
  _Faq('Memories & photos', 'How do I add a memory or photos?',
      'Open the Memories tab and tap “Add memory”. Choose whole family, a generation, or specific people, add a title and the story, then tap “Add photos”. You’ll see the photos before saving and can remove or change them. They upload when you tap Save.'),
  _Faq('Memories & photos', 'How do I add a profile photo?',
      'Edit the person and tap “Add photo”. Check the preview, change it if you like, then tap Save.'),
  _Faq('Calendar & reminders', 'How do birthdays get into the calendar?',
      'Automatically. Every date of birth, wedding date and date of passing on the tree appears in the Calendar tab each year. To fix a date, edit the person.'),
  _Faq('Calendar & reminders', 'How do reminders work?',
      'You get a notification on the day and, if you choose, a few days before, at the hour you pick. Change this in Settings → Reminders, and use “Send me a test notification” to check your phone receives them.'),
  _Faq('Calendar & reminders', 'I’m not getting notifications.',
      'Check that notifications are allowed for Ìran in your phone’s settings, that reminders are on in Settings → Reminders, and that your time zone is right. Send a test notification: if it reaches the inbox but not your phone, notifications are blocked on the phone.'),
  _Faq('Privacy', 'Who can see my phone number and address?',
      'Only members of your family on Ìran. Outsiders can’t see your family at all, not even that it exists.'),
  _Faq('Privacy', 'How do I delete my account?',
      'Settings → Delete my account. Enter your password and type DELETE. It happens straight away and can’t be undone. '
      'Your account and what you added (memories, events, health records) are deleted. Your profile stays on the family tree, '
      'no longer linked to you, and families with other members carry on with a new Owner. '
      'Want a copy first? Export the tree from the family’s ⓘ menu → GEDCOM.'),
  _Faq('Health', 'Who can see my health history?',
      'You choose for every record: Only me, Close family (parents, children, siblings, spouse, grandparents, grandchildren) or Whole family. Your role in the family doesn’t change this, so even an Admin can’t see a record you set to Only me.'),
  _Faq('Health', 'How do I add my genotype, blood group or a condition?',
      'Tap your card on the tree, then Health history. Tap the Genotype or Blood group tile, or tap Add for conditions, allergies, medication and more. Each one has its own “Who can see this?” setting.'),
  _Faq('Health', 'What does “Runs in the family” mean?',
      'Ìran looks at the conditions of your blood relatives, up to first cousins, and groups the ones that appear more than once, such as hypertension in your father, grandfather and uncle. It only uses records you’re allowed to see. Share the list with your doctor.'),
  _Faq('Health', 'How does the genotype check for couples work?',
      'If you and your spouse both have a genotype on Ìran and you can see each other’s, the health page shows the odds for your children, e.g. AS + AS gives a 25% chance of SS (sickle-cell disease) for each child. It’s information, not medical advice. Talk to a doctor or genetic counsellor.'),
  _Faq('Health', 'Can I record a late relative’s health history?',
      'Yes. Profiles that aren’t linked to an account, like a grandparent who has passed, can be filled in by Contributors and above. Once someone claims their own profile, only they can add to it.'),
  _Faq('Your tree', 'How do I print the tree or save it as a PDF?',
      'On the tree, tap the printer button next to the zoom controls. Pick the paper size; for big families, turn on Poster to spread the tree over several pages you can tape together. In the preview you can print, share, or save as PDF. Living relatives’ dates are hidden by default.'),
  _Faq('Family', 'How do family dues work?',
      'An admin (the treasurer) starts dues from the family’s ⓘ menu → Family dues: what it’s for, the amount each, '
      'a due date and who’s expected to pay. Payments are made the usual way (transfer, cash) and the treasurer '
      'records them, part payments included. Everyone sees the totals; whether members see who has paid is the '
      'treasurer’s choice. No money passes through Ìran.'),
  _Faq('Family', 'What is a remembrance page?',
      'On the profile of a relative who has passed, anyone in the family can light a candle and write a tribute. '
      'Add their oríkì (praise poetry) in Edit person; it also appears in the family book.'),
  _Faq('Your tree', 'Can I make a book of our family?',
      'Yes. Open the family, tap ⓘ, then Family book. You get a printable PDF: a cover, your family’s story, the tree, '
      'a chapter for each person (their story, life in moments, and memories with photos), a map of where the family '
      'has lived, and an “In loving memory” page. Choose A4 or an A5 booklet, then print it, share it or save it.'),
  _Faq('Your tree', 'I built my tree on Ancestry / MyHeritage. Can I bring it over?',
      'Yes. Export it there as a GEDCOM (.ged) file. In Ìran, open your family, tap ⓘ → Import & export, and choose the file. You’ll see how many people and links it has before anything is saved. Editors and above can import.'),
  _Faq('Your tree', 'Can I take my tree out of Ìran?',
      'Yes. ⓘ → Import & export → Export .ged gives you a standard GEDCOM file that other family-tree apps can open. Phone numbers, addresses, photos and health records are never included.'),
  _Faq('Your tree', 'Can Ìran use Yorùbá, Igbo or Hausa words for relatives?',
      'Yes. Settings → Relationship words: choose English, Yorùbá, Igbo, Hausa, French or Arabic. Ìran picks the right word from the family tree: in Yorùbá an older brother is ẹ̀gbọ́n and a younger one àbúrò (birth dates are needed for that); in Arabic your father’s brother is عم and your mother’s brother خال. The English word is shown underneath.'),
  _Faq('Your tree', 'Our family uses a different word. Can we change it?',
      'Yes. Open the family, tap ⓘ → Relationship words, pick the language and type your family’s word. Admins can change words; everyone in the family then sees them. Clear a box to go back to Ìran’s word.'),
  _Faq('Memories', 'Who can see a memory? Only the people tagged in it?',
      'You choose, under “Who can see this?” when you add it: the entire family, a nuclear family (one household: a person, their current husband or wife or wives, and their children), an extended family (also their parents, brothers and sisters), or specific people. '
      'Before you save, Ìran lists the names in the group. You can change it later with “Who can see this” on the memory. Family admins can’t see a memory that wasn’t shared with them. '
      'Tagging people is separate: it says who the memory is about and where it shows up (their pages and timelines), but it doesn’t share it with them. '
      'Contributors and above can add memories; you can edit or delete your own, and Editors can edit or delete anyone’s they can see. Only you can change who sees what you added. '
      'Photos, videos and voice notes are protected too: Ìran only hands out links to people who may see the memory, and each link stops working after about an hour, so a forwarded link soon goes dead.'),
  _Faq('Your tree', 'Can Ìran handle several wives, divorce, remarriage or adoption?',
      'Yes. Add each wife or husband with “Add spouse”; they appear side by side in marriage order, each with her own children under her. '
      'To record a divorce, separation or a partner’s death, tap the pencil next to the spouse on someone’s card and set “This marriage has ended”. Ended marriages are drawn dashed. '
      'When adding a child, choose which partner is the other parent, and whether the child was born to them, adopted or fostered. An adopted child can keep their birth parents on the tree too. '
      'Relationship words follow: co-wife (orogún), stepmother, half-brother, former husband, adoptive father. Inherited health patterns only follow birth parents.'),
  _Faq('Memories', 'Can I add videos or voice notes to a memory?',
      'Yes. In Add memory, tap Video to choose or record a video (up to 3 minutes, 50 MB), or Voice note to record a story, a greeting or a song (up to 5 minutes). You can listen before saving, and everything uploads when you tap Save. Recording an elder’s stories is one of the best ways to keep them.'),
  _Faq('Your tree', 'What is the life timeline?',
      'Tap anyone, then “Full page & life timeline”. Ìran puts their life in order from the tree and from memories: when they were born, married, had children and grandchildren, lost loved ones, plus every photo, video and voice note shared about them. Add birth dates and wedding dates to fill it in.'),
  _Faq('Your tree', 'How does the family map work?',
      'Open a family and tap Map. Each person’s journey runs from their hometown (where the family is from) to where they were born to where they live now, coloured by generation. Press ▶ to watch the family spread one generation at a time, or tap a town to see who is there. New town names are located within a minute or two; if one can’t be found, add the state or country (e.g. “Ilesa, Osun”).'),
  _Faq('App', 'Can I see the welcome tour again?',
      'Yes. Settings → Replay the app tour, then open any family. Use Next and Back, or the arrow keys on a computer; Esc closes it.'),
  _Faq('App', 'How do I switch to dark mode?',
      'Settings → Appearance → Dark (or System to follow your phone).'),
  _Faq('App', 'Why is the app slow the first time I open it?',
      'The server sleeps when nobody has used it for a while to save costs. The first request can take up to a minute while it wakes up; after that it’s fast.'),
];

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final shown = _faqs
        .where((f) => q.isEmpty || f.question.toLowerCase().contains(q) || f.answer.toLowerCase().contains(q))
        .toList();
    final topics = <String, List<_Faq>>{};
    for (final f in shown) {
      (topics[f.topic] ??= []).add(f);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Help & FAQs')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search, e.g. “invite” or “photo”'),
            onChanged: (v) => setState(() => _query = v.trim()),
          ),
          if (shown.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Text('No answers match that. Try another word.',
                  textAlign: TextAlign.center, style: TextStyle(color: IranColors.muted)),
            ),
          for (final entry in topics.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 20, bottom: 6),
              child: Text(entry.key, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            ),
            Card(
              child: Column(children: [
                for (final f in entry.value)
                  ExpansionTile(
                    shape: const Border(),
                    title: Text(f.question, style: const TextStyle(fontWeight: FontWeight.w600)),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text(f.answer, style: const TextStyle(height: 1.5))],
                  ),
              ]),
            ),
          ],
        ],
      ),
    );
  }
}
