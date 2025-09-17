import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'add_cus_history_sheet.dart';   // 新增记录的 bottom sheet
import 'edit_cus_history_sheet.dart';  // ⬅ 新增：编辑记录的 bottom sheet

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
}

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

  Stream<DocumentSnapshot<Map<String, dynamic>>> get _customerDoc =>
      FirebaseFirestore.instance
          .collection('customers')
          .doc(widget.customerId)
          .snapshots();

  // 取该客户的 communication，客户端按 createdAt desc 排序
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
                // 顶部客户信息 + 最近一次交互（来自 communication.createdAt）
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
                            border: Border.all(
                              color: AppColors.grayBlue.withOpacity(.4),
                            ),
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
                                    Text(
                                      phone.isEmpty ? '—' : phone,
                                      style: _t.bodyMedium?.copyWith(
                                        color: AppColors.richDimmBlue,
                                        fontWeight: FontWeight.w600,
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
                                      child: Text(
                                        email.isEmpty ? '—' : email,
                                        overflow: TextOverflow.ellipsis,
                                        style: _t.bodyMedium?.copyWith(
                                          color: AppColors.richDimmBlue,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Last interaction: ${last == null ? '—' : _fmt(last)}',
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

                const SizedBox(height: 16),

                // 列表 / 空状态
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
                    if (docs.isEmpty) {
                      return SizedBox(
                        height: 260,
                        child: Center(
                          child: Text(
                            'No available communication history.',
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
                      itemCount: docs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final doc = docs[i];
                        final m = doc.data();
                        final ts = m['createdAt'];
                        final dateLabel =
                        (ts is Timestamp) ? _fmt(ts.toDate()) : '—';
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
                          // ⬇️ 这里是“编辑”按钮的动作：打开编辑表单
                          onEdit: () async {
                            final updated =
                            await showModalBottomSheet<bool>(
                              context: context,
                              isScrollControlled: true,
                              useSafeArea: true,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(16)),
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
                                const SnackBar(content: Text('Record updated.')),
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

  String _fmt(DateTime dt) {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec',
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
            // 顶部：日期 + 服务类型 Chip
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
                  color: AppColors.grayBlue.withOpacity(.18),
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

            // —— 这里是 Edit 按钮（右下角） ——
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit,
                      size: 20, color: Colors.black54),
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
