import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../Controller/customer_controller.dart';
import '../../Model/customer_model.dart';
import 'add_customer.dart';
import 'cus_profile.dart';
import 'cus_history.dart';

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

class CRMCustomerListPage extends StatefulWidget {
  const CRMCustomerListPage({super.key});

  static String routeName = 'CRM_CustomerList';
  static String routePath = 'cRMCustomerList';

  @override
  State<CRMCustomerListPage> createState() => _CRMCustomerListPageState();
}

enum _SortMode { original, ascAZ, descZA }

class _CRMCustomerListPageState extends State<CRMCustomerListPage> {
  final _customerController = CustomerController();
  final _searchCtrl = TextEditingController();

  _SortMode _sortMode = _SortMode.original;
  String _alpha = 'All';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _pickSort(String label) {
    final picked = (label == 'Descending') ? _SortMode.descZA : _SortMode.ascAZ;
    setState(() {
      _sortMode = (_sortMode == picked) ? _SortMode.original : picked;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.ghost,
        appBar: AppBar(
          backgroundColor: AppColors.richDimmBlue,
          title: const Text(
            'Customer List',
            style: TextStyle(
              color: AppColors.floralWhite,
              fontWeight: FontWeight.w600,
              fontSize: 20,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Add Customer',
              icon: const Icon(
                Icons.person_add,
                size: 24,
                color: AppColors.floralWhite,
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AddCustomerPage()),
                );
              },
            ),
            const SizedBox(width: 6),
          ],
          centerTitle: true,
        ),
        body: SafeArea(
          child: Column(
            children: [
              /// Controls row: Search + All + Sort
              Container(
                width: double.infinity,
                color: AppColors.culturedWhite2,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    /// Search
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        decoration: InputDecoration(
                          hintText: 'Search',
                          isDense: true,
                          prefixIcon: const Icon(Icons.search_rounded),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          filled: true,
                          fillColor: AppColors.culturedWhite1,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: const BorderSide(
                              color: AppColors.richTealBlue,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: const BorderSide(
                              color: AppColors.steelTeal,
                            ),
                          ),
                          suffixIcon: (_searchCtrl.text.isNotEmpty)
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() {});
                                  },
                                )
                              : null,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),

                    const SizedBox(width: 8),

                    /// Alphabet filter
                    _PopupSelectField<String>(
                      valueText: _alpha,
                      hintText: 'All',
                      items: const ['All', ..._AZ.az],
                      visibleItemCount: 8,
                      // show ~8 items; scroll for the rest
                      itemHeight: 40,
                      onSelected: (v) => setState(() => _alpha = v),
                    ),

                    const SizedBox(width: 8),

                    /// Sort
                    _PopupSelectField<String>(
                      valueText: _sortMode == _SortMode.ascAZ
                          ? 'Ascending'
                          : _sortMode == _SortMode.descZA
                          ? 'Descending'
                          : 'Sort',
                      hintText: 'Sort',
                      items: const ['Ascending', 'Descending'],
                      visibleItemCount: 6,
                      itemHeight: 40,
                      onSelected: _pickSort,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              /// Data area
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 0),
                  child: StreamBuilder<List<Customer>>(
                    stream: _customerController.customersTyped(
                      search: '',
                      sort:
                          CustomerSort.createdAtDesc,
                    ),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      }

                      final base = snapshot.data ?? [];

                      /// Filters
                      final q = _searchCtrl.text.trim().toLowerCase();
                      final alpha = _alpha;

                      List<Customer> filtered = base.where((c) {
                        final name = c.name.trim();
                        final matchSearch =
                            q.isEmpty || name.toLowerCase().contains(q);
                        final matchAlpha = (alpha == 'All')
                            ? true
                            : (name.isNotEmpty &&
                                  name[0].toUpperCase() == alpha);
                        return matchSearch && matchAlpha;
                      }).toList();

                      /// Sort
                      switch (_sortMode) {
                        case _SortMode.ascAZ: /// A→Z
                          filtered.sort(
                            (a, b) => a.name.toLowerCase().compareTo(
                              b.name.toLowerCase(),
                            ),
                          );
                          break;
                        case _SortMode.descZA: /// Z→A
                          filtered.sort(
                            (a, b) => b.name.toLowerCase().compareTo(
                              a.name.toLowerCase(),
                            ),
                          );
                          break;
                        case _SortMode.original:
                          filtered.sort(
                            (b, a) =>
                                (a.createdAt?.toDate() ??
                                        DateTime.fromMillisecondsSinceEpoch(0))
                                    .compareTo(
                                      b.createdAt?.toDate() ??
                                          DateTime.fromMillisecondsSinceEpoch(
                                            0,
                                          ),
                                    ),
                          );
                          break;
                      }

                      final countTile = _CountCard(count: filtered.length);

                      if (filtered.isEmpty) {
                        return Column(
                          children: [
                            countTile,
                            const SizedBox(height: 8),
                            const Expanded(
                              child: Center(child: Text('No customers found.')),
                            ),
                          ],
                        );
                      }

                      return Column(
                        children: [
                          countTile,
                          Expanded(
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(0, 6, 0, 100),
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (_, i) => _CustomerTile(
                                customer: filtered[i],
                                onDetails: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => CRMCustomerProfilePage(
                                        customerId: filtered[i].id,
                                      ),
                                    ),
                                  );
                                },
                                onHistory: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => CRMCustomerHistoryPage(
                                        customerId: filtered[i].id,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PopupSelectField<T> extends StatelessWidget {
  const _PopupSelectField({
    required this.valueText,
    required this.hintText,
    required this.items,
    required this.onSelected,
    this.menuColor = AppColors.culturedWhite1,
    this.visibleItemCount = 8, // how many rows to show at once
    this.itemHeight = 40.0, // height of each row
  });

  final String valueText; // what to display (or hintText)
  final String hintText; // placeholder when no value
  final List<T> items; // values to show in menu
  final void Function(T) onSelected;
  final Color menuColor;

  final int visibleItemCount;
  final double itemHeight;

  InputDecoration _pillDecoration() => InputDecoration(
    isDense: true,
    filled: true,
    fillColor: AppColors.culturedWhite1,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(25),
      borderSide: const BorderSide(color: AppColors.richTealBlue, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(25),
      borderSide: const BorderSide(color: AppColors.steelTeal, width: 1),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final isHint = valueText.isEmpty || valueText == hintText;

    final field = InputDecorator(
      decoration: _pillDecoration(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              valueText.isEmpty ? hintText : valueText,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isHint ? AppColors.mediumGrey : Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
        ],
      ),
    );

    // Cap menu height to show only [visibleItemCount] rows (scrollable beyond)
    final double maxMenuHeight = math.min(
      MediaQuery.of(context).size.height * 0.6, // never exceed 60% of screen
      visibleItemCount * itemHeight + 16, // + a little padding
    );

    return IntrinsicWidth(
      child: PopupMenuButton<T>(
        offset: const Offset(0, 48),
        // open below the ~48 field height
        color: menuColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        constraints: BoxConstraints(
          minWidth: 120,
          maxWidth: 160, // tight width
          maxHeight: maxMenuHeight, // <-- key line for shorter list
        ),
        onSelected: onSelected,
        itemBuilder: (_) => items
            .map(
              (e) => PopupMenuItem<T>(
                value: e,
                height: itemHeight, // tighter rows
                child: Text('$e'),
              ),
            )
            .toList(),
        child: field,
      ),
    );
  }
}

class _CountCard extends StatelessWidget {
  const _CountCard({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final t = GoogleFonts.urbanistTextTheme(Theme.of(context).textTheme);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFD6DFEA),
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              blurRadius: 6,
              color: Color(0x22000000),
              offset: Offset(0, 3),
            ),
          ],
          border: Border.all(color: AppColors.grayBlue),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.people_alt_rounded,
              size: 28,
              color: Colors.black87,
            ),
            const SizedBox(width: 12),
            Text(
              'Total Customers',
              style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Text(
              '$count',
              overflow: TextOverflow.fade,
              softWrap: false,
              style: t.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.vibrantRed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomerTile extends StatelessWidget {
  const _CustomerTile({
    required this.customer,
    required this.onDetails,
    required this.onHistory,
  });

  final Customer customer;
  final VoidCallback onDetails;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final textTheme = GoogleFonts.urbanistTextTheme(
      Theme.of(context).textTheme,
    );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.floralWhite,
        boxShadow: const [
          BoxShadow(
            blurRadius: 4,
            color: Color(0x33000000),
            offset: Offset(0, 2),
          ),
        ],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFAFB3B3)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.culturedWhite2,
            child: Text(
              _initials(customer.name),
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.name,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  customer.phone,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.mediumGrey,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              SizedBox(
                height: 30,
                child: OutlinedButton(
                  onPressed: onDetails,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(84, 30),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    side: const BorderSide(
                      width: 1,
                      color: AppColors.mediumGrey,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Details',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 32,
                child: ElevatedButton(
                  onPressed: onHistory,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(84, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    backgroundColor: AppColors.richDimmBlue,
                    foregroundColor: AppColors.floralWhite,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: const Text('History'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final n = parts.first;
      final take = math.min(2, n.length);
      return n.substring(0, take).toUpperCase();
    }
    final a = parts.first[0];
    final b = parts.last[0];
    return (a + b).toUpperCase();
  }
}

class _AZ {
  static const List<String> az = [
    'A',
    'B',
    'C',
    'D',
    'E',
    'F',
    'G',
    'H',
    'I',
    'J',
    'K',
    'L',
    'M',
    'N',
    'O',
    'P',
    'Q',
    'R',
    'S',
    'T',
    'U',
    'V',
    'W',
    'X',
    'Y',
    'Z',
  ];
}
