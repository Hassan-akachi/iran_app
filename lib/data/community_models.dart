/// Models for remembrance pages and family dues.
library;

// ------------------------------------------------------------------ remembrance

class Tribute {
  Tribute({required this.id, required this.authorName, this.message, required this.createdAt, required this.canDelete});

  final String id;
  final String authorName;
  final String? message;
  final DateTime createdAt;
  final bool canDelete;

  factory Tribute.fromJson(Map<String, dynamic> j) => Tribute(
        id: j['id'] as String,
        authorName: j['authorName'] as String? ?? 'A relative',
        message: j['message'] as String?,
        createdAt: DateTime.parse(j['createdAt'] as String).toLocal(),
        canDelete: j['canDelete'] as bool? ?? false,
      );
}

class Remembrance {
  Remembrance({required this.candles, required this.lighters, required this.litByMeToday, required this.tributes});

  /// Every tribute lights a candle.
  final int candles;

  /// How many different relatives lit one.
  final int lighters;
  final bool litByMeToday;
  final List<Tribute> tributes;

  factory Remembrance.fromJson(Map<String, dynamic> j) => Remembrance(
        candles: j['candles'] as int,
        lighters: j['lighters'] as int,
        litByMeToday: j['litByMeToday'] as bool? ?? false,
        tributes: [for (final t in j['tributes'] as List) Tribute.fromJson(t as Map<String, dynamic>)],
      );
}

// ------------------------------------------------------------------ dues

enum PayStatus { unpaid, part, paid }

PayStatus _status(String? s) => switch (s) {
      'PAID' => PayStatus.paid,
      'PART' => PayStatus.part,
      _ => PayStatus.unpaid,
    };

class DuesPayment {
  DuesPayment({required this.id, required this.amountMinor, required this.paidOn, required this.method, this.note, this.recordedBy});

  final String id;
  final int amountMinor;
  final DateTime paidOn;
  final String method;
  final String? note;
  final String? recordedBy;

  factory DuesPayment.fromJson(Map<String, dynamic> j) => DuesPayment(
        id: j['id'] as String,
        amountMinor: (j['amountMinor'] as num).toInt(),
        paidOn: DateTime.parse(j['paidOn'] as String),
        method: j['method'] as String? ?? 'TRANSFER',
        note: j['note'] as String?,
        recordedBy: j['recordedBy'] as String?,
      );
}

class DuesPayer {
  DuesPayer({
    required this.personId,
    required this.name,
    required this.paidMinor,
    required this.outstandingMinor,
    required this.status,
    required this.me,
    required this.payments,
  });

  final String personId;
  final String name;
  final int paidMinor;
  final int outstandingMinor;
  final PayStatus status;
  final bool me;
  final List<DuesPayment> payments;

  factory DuesPayer.fromJson(Map<String, dynamic> j) => DuesPayer(
        personId: j['personId'] as String,
        name: j['name'] as String? ?? '',
        paidMinor: (j['paidMinor'] as num).toInt(),
        outstandingMinor: (j['outstandingMinor'] as num).toInt(),
        status: _status(j['status'] as String?),
        me: j['me'] as bool? ?? false,
        payments: [for (final p in (j['payments'] as List? ?? const [])) DuesPayment.fromJson(p as Map<String, dynamic>)],
      );
}

class Dues {
  Dues({
    required this.id,
    required this.title,
    this.description,
    required this.amountMinor,
    required this.currency,
    this.dueDate,
    required this.visibility,
    required this.closed,
    required this.expectedMinor,
    required this.collectedMinor,
    required this.outstandingMinor,
    required this.percent,
    required this.paidCount,
    required this.payerCount,
    this.myStatus,
    required this.canManage,
    required this.payers,
    required this.version,
  });

  final String id;
  final String title;
  final String? description;

  /// Expected from each payer, in minor units (kobo for NGN).
  final int amountMinor;
  final String currency;
  final DateTime? dueDate;

  /// FAMILY: everyone sees who paid. ADMINS: members see only their own line.
  final String visibility;
  final bool closed;
  final int expectedMinor;
  final int collectedMinor;
  final int outstandingMinor;
  final int percent;
  final int paidCount;
  final int payerCount;

  /// Null if you aren't on the list.
  final PayStatus? myStatus;
  final bool canManage;
  final List<DuesPayer> payers;
  final int version;

  bool get overdue => !closed && dueDate != null && dueDate!.isBefore(DateTime.now()) && outstandingMinor > 0;

  factory Dues.fromJson(Map<String, dynamic> j) => Dues(
        id: j['id'] as String,
        title: j['title'] as String,
        description: j['description'] as String?,
        amountMinor: (j['amountMinor'] as num).toInt(),
        currency: j['currency'] as String? ?? 'NGN',
        dueDate: j['dueDate'] == null ? null : DateTime.parse(j['dueDate'] as String),
        visibility: j['visibility'] as String? ?? 'FAMILY',
        closed: j['closed'] as bool? ?? false,
        expectedMinor: (j['expectedMinor'] as num).toInt(),
        collectedMinor: (j['collectedMinor'] as num).toInt(),
        outstandingMinor: (j['outstandingMinor'] as num).toInt(),
        percent: j['percent'] as int? ?? 0,
        paidCount: j['paidCount'] as int? ?? 0,
        payerCount: j['payerCount'] as int? ?? 0,
        myStatus: j['myStatus'] == null ? null : _status(j['myStatus'] as String?),
        canManage: j['canManage'] as bool? ?? false,
        payers: [for (final p in (j['payers'] as List? ?? const [])) DuesPayer.fromJson(p as Map<String, dynamic>)],
        version: j['version'] as int? ?? 0,
      );
}

/// Currency symbols for the currencies Nigerian families abroad use most.
const _symbols = {'NGN': '₦', 'GBP': '£', 'USD': '\$', 'EUR': '€', 'CAD': 'CA\$', 'GHS': 'GH₵'};

/// 2000000 NGN → "₦20,000"; 2050 GBP → "£20.50". Integer arithmetic only: no rounding errors.
String formatMoney(int minor, String currency) {
  final negative = minor < 0;
  final abs = minor.abs();
  final whole = abs ~/ 100;
  final cents = abs % 100;
  final digits = whole.toString();
  final grouped = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) grouped.write(',');
    grouped.write(digits[i]);
  }
  final symbol = _symbols[currency] ?? '$currency ';
  return '${negative ? '-' : ''}$symbol$grouped${cents == 0 ? '' : '.${cents.toString().padLeft(2, '0')}'}';
}

/// "20,000" or "20000.50" typed by a person → minor units; null if it isn't a valid amount.
int? parseMoney(String text) {
  final t = text.trim().replaceAll(',', '').replaceAll(RegExp(r'^[₦£$€]'), '');
  final m = RegExp(r'^(\d{1,12})(?:\.(\d{1,2}))?$').firstMatch(t);
  if (m == null) return null;
  final whole = int.parse(m.group(1)!);
  final cents = m.group(2) == null ? 0 : int.parse(m.group(2)!.padRight(2, '0'));
  final value = whole * 100 + cents;
  return value > 0 ? value : null;
}
