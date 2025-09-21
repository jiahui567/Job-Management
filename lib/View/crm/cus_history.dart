import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'add_cus_history_sheet.dart';
import 'edit_cus_history_sheet.dart';

class AppColors {
  static const culturedWhite1 = Color(0xFFF3F3F3);
  static const grayBlue = Color(0xFFA7B1B5);
  static const imperialRed = Color(0xFFCB3E49);
  static const richTealBlue = Color(0xFF08415A);
  static const charcoalNavy = Color(0xFF233D4A);
  static const culturedWhite2 = Color(0xFFE9E8E9);
  static const ghost = Color(0xFFEFECEC);
  static const steelTeal = Color(0xFF305D72);
  static const darkCyanBlue = Color(0xFF174B64);
  static const floralWhite = Color(0xFFFAF6F4);
  static const darkDimmRed = Color(0xFF780C28);
  static const vibrantRed = Color(0xFFB60000);
  static const vibrantOrange = Color(0xFFFF8500);
  static const vibrantGreen = Color(0xFF2CA212);
  static const pureRed = Color(0xFFFF0000);
  static const mediumGrey = Color(0xFF969A9E);
  static const richDimmBlue = Color(0xFF021036);

  // for date range middle bar
  static const rangeGray = Color(0xFFE0E0E0);
}

enum _DateFilter { all, last7d, last30d, custom }

class CRMCustomerHistoryPage extends StatefulWidget {
  const CRMCustomerHistoryPage({super.key, required this.customerId});

  final String customerId;

  static String routeName = 'CRM_CustomerHistory';
  static String routePath = 'cRMCustomerHistory';

  @override
  State<CRMCustomerHistoryPage> createState() => _CRMCustomerHistoryPageState();
}

class _CRMCustomerHistoryPageState extends State<CRMCustomerHistoryPage> {
  TextTheme get _t =>
      GoogleFonts.urbanistTextTheme(Theme.of(context).textTheme);

  final _searchCtrl = TextEditingController();

  _DateFilter _dateFilter = _DateFilter.all;
  DateTimeRange? _customRange;

  String _serviceFilter = 'All';

  Stream<DocumentSnapshot<Map<String, dynamic>>> get _customerDoc =>
      FirebaseFirestore.instance
          .collection('customers')
          .doc(widget.customerId)
          .snapshots();

  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>> get _history =>
      FirebaseFirestore.instance
          .collection('communication')
          .where('customerId', isEqualTo: widget.customerId)
          .snapshots()
          .map((snap) {
        final docs = snap.docs.toList();
        docs.sort((a, b) {
          final at = a.data()['createdAt'];
          final bt = b.data()['createdAt'];
          final ad = (at is Timestamp) ? at.toDate() : DateTime(1970);
          final bd = (bt is Timestamp) ? bt.toDate() : DateTime(1970);
          return bd.compareTo(ad);
        });
        return docs;
      });

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ────────────────── WhatsApp helpers ──────────────────

  String _normalizeToE164(String raw, {String defaultCountryCode = '60'}) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '';
    if (raw.trim().startsWith('+')) {
      return digits; // strip the +
    }
    if (digits.startsWith(defaultCountryCode)) {
      return digits;
    }
    if (digits.startsWith('0')) {
      return '$defaultCountryCode${digits.substring(1)}';
    }
    return '$defaultCountryCode$digits';
  }

  Future<void> _openWhatsApp({
    required String? phone,
    String? customerName,
  }) async {
    if (phone == null || phone.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No phone number on this customer')),
      );
      return;
    }
    final e164 = _normalizeToE164(phone);
    if (e164.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Invalid phone number')));
      return;
    }

    final text =
        'Hi ${customerName?.trim().isEmpty == true ? '' : customerName}';
    final encoded = Uri.encodeComponent(text);

    final appUri = Uri.parse('whatsapp://send?phone=$e164&text=$encoded');
    final webUri = Uri.parse('https://wa.me/$e164?text=$encoded');

    if (await canLaunchUrl(appUri)) {
      await launchUrl(appUri, mode: LaunchMode.externalApplication);
    } else {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    }
  }

  // ────────────────── Phone / Email helpers ──────────────────

  Future<void> _dialNumber(String phone) async {
    final normalized = phone.trim();
    if (normalized.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No phone number')),
      );
      return;
    }

    final tel = Uri(scheme: 'tel', path: normalized);
    if (await canLaunchUrl(tel)) {
      await launchUrl(tel, mode: LaunchMode.externalApplication);
      return;
    }

    if (Platform.isIOS) {
      final telPrompt = Uri.parse('telprompt:$normalized');
      if (await canLaunchUrl(telPrompt)) {
        await launchUrl(telPrompt, mode: LaunchMode.externalApplication);
        return;
      }
    }

    _showCopyDialog(
      title: 'Dialer unavailable',
      body: 'No dialer app found. Copy the number below.',
      valueToCopy: normalized,
    );
  }

  Future<void> _sendEmail(String email, {String? customerName}) async {
    final to = email.trim();
    if (to.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No email address')),
      );
      return;
    }

    final subject = 'Hello ${customerName ?? ''}'.trim();
    final mailto = Uri(
      scheme: 'mailto',
      path: to,
      queryParameters: {
        'subject': subject,
      },
    );

    if (await canLaunchUrl(mailto)) {
      await launchUrl(mailto, mode: LaunchMode.externalApplication);
      return;
    }

    final gmailWeb = Uri.parse(
      'https://mail.google.com/mail/?view=cm&to=${Uri.encodeComponent(to)}'
          '&su=${Uri.encodeComponent(subject)}',
    );
    if (await canLaunchUrl(gmailWeb)) {
      await launchUrl(gmailWeb, mode: LaunchMode.externalApplication);
      return;
    }

    _showCopyDialog(
      title: 'No email app found',
      body: 'Cannot open an email app. Copy the email below.',
      valueToCopy: to,
    );
  }

  void _showCopyDialog({
    required String title,
    required String body,
    required String valueToCopy,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(body),
            const SizedBox(height: 12),
            SelectableText(
              valueToCopy,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────

  String _fmt(DateTime? dt) {
    if (dt == null) return '—';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final m = months[dt.month - 1];
    final d = dt.day.toString().padLeft(2, '0');
    final y = dt.year;
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$m $d, $y, $hh:$mm';
  }

  Icon _iconForChannel(String raw) {
    final s = raw.toLowerCase();
    if (s == 'call' || s == 'phone') {
      return const Icon(Icons.phone, size: 20, color: Colors.black54);
    }
    if (s == 'sms' || s == 'text' || s == 'message') {
      return const Icon(Icons.sms, size: 20, color: Colors.black54);
    }
    if (s == 'whatsapp' || s == 'wa') {
      return const Icon(Icons.chat_bubble, size: 20, color: Color(0xFF25D366));
    }
    if (s == 'email' || s == 'mail') {
      return const Icon(Icons.email, size: 20, color: Colors.black54);
    }
    if (s == 'in-person' ||
        s == 'inperson' ||
        s == 'facetoface' ||
        s == 'face' ||
        s == 'meet') {
      return const Icon(Icons.person, size: 20, color: Colors.black54);
    }
    return const Icon(
      Icons.chat_bubble_outline,
      size: 20,
      color: Colors.black45,
    );
  }

  bool _matchDate(DateTime? createdAt) {
    if (createdAt == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 23, 59, 59);

    switch (_dateFilter) {
      case _DateFilter.all:
        return true;
      case _DateFilter.last7d:
        final start = today.subtract(const Duration(days: 7));
        return !createdAt.isBefore(start) && !createdAt.isAfter(today);
      case _DateFilter.last30d:
        final start = today.subtract(const Duration(days: 30));
        return !createdAt.isBefore(start) && !createdAt.isAfter(today);
      case _DateFilter.custom:
        if (_customRange == null) return true;
        final from = DateTime(
          _customRange!.start.year,
          _customRange!.start.month,
          _customRange!.start.day,
        );
        final to = DateTime(
          _customRange!.end.year,
          _customRange!.end.month,
          _customRange!.end.day,
          23,
          59,
          59,
        );
        return !createdAt.isBefore(from) && !createdAt.isAfter(to);
    }
  }

  bool _matchService(String serviceType) {
    if (_serviceFilter == 'All') return true;
    return serviceType.trim().toLowerCase() ==
        _serviceFilter.trim().toLowerCase();
  }

  bool _matchSearch({
    required String staff,
    required String service,
    required String method,
    required String desc,
    required DateTime? dt,
  }) {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return true;
    final hay = [
      staff, service, method, desc, _fmt(dt),
    ].join(' ').toLowerCase();
    return hay.contains(q);
  }

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final first = DateTime(now.year - 3);
    final initStart = _customRange?.start ?? now.subtract(const Duration(days: 7));
    final initEnd = _customRange?.end ?? now;

    final picked = await showDateRangePicker(
      context: context,
      firstDate: first,
      lastDate: now,
      initialDateRange: DateTimeRange(start: initStart, end: initEnd),
      builder: (ctx, child) {
        final base = Theme.of(ctx);
        return Theme(
          data: base.copyWith(
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 0,
            ),
            colorScheme: const ColorScheme.light(
              primary: AppColors.steelTeal,
              onPrimary: Colors.white,
              onSurface: Colors.black,
              surface: Colors.white,
              secondary: AppColors.rangeGray,
              secondaryContainer: AppColors.rangeGray,
            ),
            textTheme: base.textTheme.apply(
              bodyColor: Colors.black,
              displayColor: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.black,
              ),
            ),
            iconTheme: const IconThemeData(color: Colors.black),
            datePickerTheme: DatePickerThemeData(
              backgroundColor: Colors.white,
              headerBackgroundColor: Colors.white,
              headerForegroundColor: Colors.black,
              rangePickerHeaderForegroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              dayForegroundColor: WidgetStateColor.resolveWith(
                    (states) => Colors.black,
              ),
              rangeSelectionBackgroundColor: AppColors.rangeGray,
              todayBorder: const BorderSide(color: AppColors.steelTeal),
              todayForegroundColor: WidgetStateColor.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                    ? Colors.white
                    : AppColors.steelTeal,
              ),
              todayBackgroundColor: WidgetStateColor.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                    ? AppColors.steelTeal
                    : Colors.transparent,
              ),
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        _dateFilter = _DateFilter.custom;
        _customRange = picked;
      });
    }
  }

  Widget _dateChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.imperialRed,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: selected ? Colors.white : Colors.black,
          fontWeight: FontWeight.w600,
        ),
        side: const BorderSide(color: AppColors.grayBlue),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.ghost,
        appBar: AppBar(
          backgroundColor: AppColors.richDimmBlue,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.floralWhite),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Customer History',
            style: TextStyle(
              color: AppColors.floralWhite,
              fontWeight: FontWeight.w600,
              fontSize: 20,
            ),
          ),
          elevation: 2,
          actions: [
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: _customerDoc,
              builder: (context, snap) {
                final data = snap.data?.data();
                final phone = (data?['phone'] ?? '').toString();
                final name = (data?['name'] ?? '').toString();

                return IconButton(
                  tooltip: 'WhatsApp',
                  onPressed: phone.trim().isEmpty
                      ? null
                      : () => _openWhatsApp(phone: phone, customerName: name),
                  icon: const FaIcon(
                    FontAwesomeIcons.whatsapp,
                    size: 20,
                    color: Colors.white,
                  ),
                );
              },
            ),
            const SizedBox(width: 6),
          ],
        ),
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: FloatingActionButton.extended(
            backgroundColor: const Color(0xFF305D72),
            onPressed: () async {
              final created = await showModalBottomSheet<bool>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                builder: (_) =>
                    CRMAddNewHistorySheet(customerId: widget.customerId),
              );
              if (created == true && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('New record added.')),
                );
              }
            },
            label: Row(
              children: [
                Icon(Icons.add, color: Theme.of(context).colorScheme.onPrimary),
                const SizedBox(width: 8),
                Text(
                  'Add New Record',
                  style: _t.titleSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
            child: Column(
              children: [
                // Customer header + last interaction
                StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  stream: _customerDoc,
                  builder: (context, snap) {
                    final d = snap.data?.data() ?? {};
                    final name = (d['name'] ?? '').toString();
                    final phone = (d['phone'] ?? '').toString();
                    final email = (d['email'] ?? '').toString();

                    return StreamBuilder<
                        List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
                      stream: _history,
                      builder: (context, hsnap) {
                        DateTime? last;
                        if (hsnap.hasData && hsnap.data!.isNotEmpty) {
                          final ts = hsnap.data!.first.data()['createdAt'];
                          if (ts is Timestamp) last = ts.toDate();
                        }

                        return Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.floralWhite,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(
                                blurRadius: 6,
                                color: Color(0x33000000),
                                offset: Offset(0, 2),
                              ),
                            ],
                            border: Border.all(color: AppColors.mediumGrey),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name.isEmpty ? '—' : name,
                                  style: _t.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.phone,
                                      size: 18,
                                      color: AppColors.richDimmBlue,
                                    ),
                                    const SizedBox(width: 8),
                                    InkWell(
                                      onTap: phone.trim().isEmpty
                                          ? null
                                          : () => _dialNumber(phone),
                                      child: Text(
                                        phone.isEmpty ? '—' : phone,
                                        style: _t.bodyMedium?.copyWith(
                                          color: AppColors.richDimmBlue,
                                          fontWeight: FontWeight.w600,
                                          decoration: phone.trim().isEmpty
                                              ? TextDecoration.none
                                              : TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.email,
                                      size: 18,
                                      color: AppColors.richDimmBlue,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: InkWell(
                                        onTap: email.trim().isEmpty
                                            ? null
                                            : () => _sendEmail(
                                          email,
                                          customerName: name,
                                        ),
                                        child: Text(
                                          email.isEmpty ? '—' : email,
                                          overflow: TextOverflow.ellipsis,
                                          style: _t.bodyMedium?.copyWith(
                                            color: AppColors.richDimmBlue,
                                            fontWeight: FontWeight.w600,
                                            decoration: email.trim().isEmpty
                                                ? TextDecoration.none
                                                : TextDecoration.underline,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Last interaction: ${_fmt(last)}',
                                  style: _t.labelMedium?.copyWith(
                                    color: AppColors.mediumGrey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 12),

                // Search
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Search history (staff, service, notes...)',
                    prefixIcon: const Icon(Icons.search_rounded),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.grayBlue),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.steelTeal),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),

                const SizedBox(height: 10),

                // Date filter row
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _dateChip(
                        label: 'All',
                        selected: _dateFilter == _DateFilter.all,
                        onTap: () => setState(() {
                          _dateFilter = _DateFilter.all;
                          _customRange = null;
                        }),
                      ),
                      _dateChip(
                        label: 'Last 7d',
                        selected: _dateFilter == _DateFilter.last7d,
                        onTap: () => setState(() {
                          _dateFilter = _DateFilter.last7d;
                          _customRange = null;
                        }),
                      ),
                      _dateChip(
                        label: 'Last 30d',
                        selected: _dateFilter == _DateFilter.last30d,
                        onTap: () => setState(() {
                          _dateFilter = _DateFilter.last30d;
                          _customRange = null;
                        }),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: OutlinedButton(
                          onPressed: _pickCustomRange,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            side: const BorderSide(color: AppColors.grayBlue),
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            _dateFilter == _DateFilter.custom &&
                                _customRange != null
                                ? '${_customRange!.start.year}/${_customRange!.start.month.toString().padLeft(2, '0')}/${_customRange!.start.day.toString().padLeft(2, '0')}'
                                ' – '
                                '${_customRange!.end.year}/${_customRange!.end.month.toString().padLeft(2, '0')}/${_customRange!.end.day.toString().padLeft(2, '0')}'
                                : 'Pick range',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // Full-width "Service Type: [All]" dropdown under its field
                _ServiceTypeFullWidth(
                  stream: _history,
                  value: _serviceFilter,
                  onChanged: (v) => setState(() => _serviceFilter = v),
                ),

                const SizedBox(height: 14),

                // History list
                StreamBuilder<
                    List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
                  stream: _history,
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final docs = snap.data ?? const [];
                    final filtered = docs.where((doc) {
                      final m = doc.data();
                      final ts = m['createdAt'];
                      final dt = (ts is Timestamp) ? ts.toDate() : null;
                      final service = (m['serviceType'] ?? '').toString();
                      final staff = (m['staffName'] ?? '').toString();
                      final method =
                      (m['communicationMethod'] ?? m['channel'] ?? '')
                          .toString();
                      final notes =
                      (m['description'] ?? m['notes'] ?? '').toString();

                      return _matchDate(dt) &&
                          _matchService(service) &&
                          _matchSearch(
                            staff: staff,
                            service: service,
                            method: method,
                            desc: notes,
                            dt: dt,
                          );
                    }).toList();

                    if (filtered.isEmpty) {
                      return SizedBox(
                        height: 260,
                        child: Center(
                          child: Text(
                            'No matching records.',
                            style: _t.titleMedium?.copyWith(
                              color: AppColors.mediumGrey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final doc = filtered[i];
                        final m = doc.data();
                        final ts = m['createdAt'];
                        final dt = (ts is Timestamp) ? ts.toDate() : null;
                        final dateLabel = _fmt(dt);
                        final serviceType =
                        (m['serviceType'] ?? '').toString().trim();
                        final staffName =
                        (m['staffName'] ?? '').toString().trim();
                        final method =
                        (m['communicationMethod'] ?? m['channel'] ?? '')
                            .toString()
                            .trim();
                        final notes =
                        (m['description'] ?? m['notes'] ?? '').toString();

                        return _HistoryCard(
                          dateLabel: dateLabel,
                          serviceType: serviceType.isEmpty ? '—' : serviceType,
                          staffName: staffName.isEmpty ? '—' : staffName,
                          channelIcon: _iconForChannel(method),
                          notes: notes,
                          onEdit: () async {
                            final updated = await showModalBottomSheet<bool>(
                              context: context,
                              isScrollControlled: true,
                              useSafeArea: true,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(16),
                                ),
                              ),
                              builder: (_) => CRMEditHistorySheet(
                                customerId: widget.customerId,
                                docId: doc.id,
                                initial: {
                                  'createdAt': ts,
                                  'staffName': m['staffName'],
                                  'serviceType': m['serviceType'],
                                  'communicationMethod':
                                  m['communicationMethod'] ?? m['channel'],
                                  'description': m['description'] ?? m['notes'],
                                },
                              ),
                            );
                            if (updated == true && mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Record updated.'),
                                ),
                              );
                            }
                          },
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.dateLabel,
    required this.serviceType,
    required this.staffName,
    required this.channelIcon,
    required this.notes,
    required this.onEdit,
  });

  final String dateLabel;
  final String serviceType;
  final String staffName;
  final Icon channelIcon;
  final String notes;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final t = GoogleFonts.urbanistTextTheme(Theme.of(context).textTheme);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            blurRadius: 3,
            color: Color(0x1A000000),
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 4),
                  child: Text(
                    dateLabel,
                    style: t.labelMedium?.copyWith(color: AppColors.mediumGrey),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.darkDimmRed,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Text(
                    serviceType,
                    style: t.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                channelIcon,
                const SizedBox(width: 10),
                Text(
                  staffName,
                  style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            if (notes.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.grayBlue.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(10),
                child: Text(
                  notes,
                  textAlign: TextAlign.justify,
                  style: t.bodyMedium?.copyWith(height: 1.35),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit, size: 20, color: Colors.black54),
                  onPressed: onEdit,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Full-width popup dropdown with label "Service Type:"
class _ServiceTypeFullWidth extends StatelessWidget {
  const _ServiceTypeFullWidth({
    required this.stream,
    required this.value,
    required this.onChanged,
  });

  final Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>> stream;
  final String value;
  final ValueChanged<String> onChanged;

  InputDecoration _decoration() => InputDecoration(
    isDense: true,
    filled: true,
    fillColor: Colors.white,
    contentPadding:
    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.grayBlue),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.steelTeal),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = GoogleFonts.urbanistTextTheme(Theme.of(context).textTheme);

    return StreamBuilder<List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
      stream: stream,
      builder: (context, snap) {
        final docs = snap.data ?? const [];
        final set = <String>{};
        for (final d in docs) {
          final s = (d.data()['serviceType'] ?? '').toString().trim();
          if (s.isNotEmpty) set.add(s);
        }
        final options = ['All', ...set.toList()..sort()];
        final current = options.contains(value) ? value : 'All';

        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return PopupMenuButton<String>(
              offset: const Offset(0, 52),
              constraints: BoxConstraints(
                minWidth: width,
                maxWidth: width,
                maxHeight: math.min(
                  MediaQuery.of(context).size.height * 0.6,
                  9 * 44.0 + 16,
                ),
              ),
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onSelected: onChanged,
              itemBuilder: (_) => options
                  .map(
                    (e) => PopupMenuItem<String>(
                  value: e,
                  height: 44,
                  child: Text(
                    e,
                    style: t.bodyMedium?.copyWith(color: Colors.black),
                  ),
                ),
              )
                  .toList(),
              child: SizedBox(
                width: double.infinity,
                child: InputDecorator(
                  decoration: _decoration(),
                  child: Row(
                    children: [
                      Text(
                        'Service Type:',
                        style: t.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          current,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
