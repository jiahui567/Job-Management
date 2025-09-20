import 'dart:convert';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_flow/View/inventory/restock.dart';
import 'package:flutter_flow/View/inventory/spare_part_detail.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../Controller/spare_part_controller.dart';
import 'add_new_part.dart';

class IVTotalSparePartWidget extends StatefulWidget {
  final String filter;
  final String? initialCategory;
  const IVTotalSparePartWidget({super.key,required this.filter,this.initialCategory});

  @override
  State<IVTotalSparePartWidget> createState() => _IVTotalSparePartWidgetState();
}

enum SortMode { none, asc, desc }

class _IVTotalSparePartWidgetState extends State<IVTotalSparePartWidget> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final sparePartController = SparePartController();

  final TextEditingController _searchCtrl = TextEditingController();
  SortMode _sort = SortMode.none;
  String? _selectedCategory;
  List<Map<String, dynamic>> _lastRaw = [];
  late Future<void> _loadFuture;
  List<Map<String, dynamic>> _allParts = [];
  List<Map<String, dynamic>> _visibleParts = [];
  String rm(num v) => 'RM ${v.toStringAsFixed(2)}';
  Future<List<Map<String, dynamic>>> _fetch(SparePartController controller) {
    switch (widget.filter) {
      case 'lowStock':
        return controller.fetchLowStockParts();
      case 'outOfStock':
        return controller.fetchOutOfStockParts();
      default:
        return controller.fetchSpareParts();
    }
  }

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;

    // _loadFuture = _fetch(sparePartController).then((data) {
    //   _allParts = data;
    //   _applyAll();
    // });
  }

  void _applyAll() {
    List<Map<String, dynamic>> res = List<Map<String, dynamic>>.from(_allParts);

    // Filter by category
    if (_selectedCategory != null && _selectedCategory!.isNotEmpty) {
      res = res.where((p) {
        final cat = (p['category'] ?? '').toString();
        return cat == _selectedCategory;
      }).toList();
    }

    // Search (name + partId)
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isNotEmpty) {
      res = res.where((p) {
        final name = (p['partName'] ?? '').toString().toLowerCase();
        final id   = (p['partId'] ?? '').toString().toLowerCase();
        return name.contains(q) || id.contains(q);
      }).toList();
    }

    // 🔴 Custom sort: negatives first
    res.sort((a, b) {
      final qa = (a['quantity'] is int) ? a['quantity'] as int : int.tryParse('${a['quantity']}') ?? 0;
      final qb = (b['quantity'] is int) ? b['quantity'] as int : int.tryParse('${b['quantity']}') ?? 0;

      // If one is negative and the other is not → negative first
      if (qa < 0 && qb >= 0) return -1;
      if (qa >= 0 && qb < 0) return 1;

      // Otherwise fallback to partName comparison
      final A = ((a['partName'] ?? '') as String).toLowerCase();
      final B = ((b['partName'] ?? '') as String).toLowerCase();
      return A.compareTo(B);
    });

    // Apply user sort toggle (asc / desc)
    if (_sort == SortMode.desc) {
      res = res.reversed.toList();
    } else if (_sort == SortMode.none) {
      // Optionally: keep negative-first logic but do not apply name sorting
      // In that case, remove A.compareTo(B) above and just group negatives first.
    }

    setState(() => _visibleParts = res);
  }

  void _onSearchPressed() => setState(() {});


  void _onClearFilters() {
    _selectedCategory = null;
    _searchCtrl.clear();
    _sort = SortMode.none;
    setState(() {});
  }
  void _toggleSort() {
    if (_sort == SortMode.none) _sort = SortMode.asc;
    else if (_sort == SortMode.asc) _sort = SortMode.desc;
    else _sort = SortMode.none;
    setState(() {});
  }
  List<Map<String, dynamic>> _process(List<Map<String, dynamic>> input) {
    var res = List<Map<String, dynamic>>.from(input);

    // Filter by category
    if (_selectedCategory != null && _selectedCategory!.isNotEmpty) {
      res = res.where((p) => (p['category'] ?? '').toString() == _selectedCategory).toList();
    }

    // Search (name + partId)
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isNotEmpty) {
      res = res.where((p) {
        final name = (p['partName'] ?? '').toString().toLowerCase();
        final id   = (p['partId'] ?? '').toString().toLowerCase();
        return name.contains(q) || id.contains(q);
      }).toList();
    }

    // Negatives first, then name
    res.sort((a, b) {
      int asInt(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;
      final qa = asInt(a['quantity']);
      final qb = asInt(b['quantity']);
      if (qa < 0 && qb >= 0) return -1;
      if (qa >= 0 && qb < 0) return 1;

      final A = ((a['partName'] ?? '') as String).toLowerCase();
      final B = ((b['partName'] ?? '') as String).toLowerCase();
      return A.compareTo(B);
    });

    // Apply user sort toggle
    if (_sort == SortMode.desc) res = res.reversed.toList();
    // if _sort == none, we keep the “negative-first + name” default above.

    return res;
  }

  Future<void> _openFilterSheet() async {
    // Build category list from data
    final cats = _lastRaw
        .map((p) => (p['category'] ?? '').toString())
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Filter by Category',
                    style: GoogleFonts.urbanist(
                        fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                if (cats.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('No categories found.'),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: cats.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final c = cats[i];
                        final active = c == _selectedCategory;
                        return ListTile(
                          title: Text(c),
                          trailing: active
                              ? const Icon(Icons.check, color: Colors.green)
                              : null,
                          onTap: () => Navigator.pop(context, c),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, '__CLEAR__'),
                        child: const Text('Clear'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(
                            context, _selectedCategory ?? '__KEEP__'),
                        child: const Text('Apply'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted) return;

    if (selected == '__CLEAR__') {
      setState(() => _selectedCategory = null);
    } else if (selected != null && selected != '__KEEP__') {
      setState(() => _selectedCategory = selected);
    }
    _applyAll();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: Color(0xFFF1F4F8),
      appBar: AppBar(
        backgroundColor: Color(0xFF021036),
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: const Color(0xFFFAF6F4),
            size: 30,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
          iconSize: 60,
          padding: EdgeInsets.zero,
        ),
        title: Text(
          'All Spare Part',
          style: GoogleFonts.notoSans(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            fontStyle: FontStyle.normal,
            letterSpacing: 0.0,
            color: Colors.white,
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.all(8),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Color(0xFF2ca212),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: FaIcon(
                  FontAwesomeIcons.plus,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => IVAddNewPartsWidget(),
                    ),

                  );
                  setState(() {
                    _loadFuture = _fetch(sparePartController).then((data) {
                      _allParts = data;
                      _applyAll();
                    });
                  });
                },
              ),
            ),
          ),
        ],
        centerTitle: false,
        elevation: 2,
      ),
      body: Container(
        decoration: BoxDecoration(color: Color(0xFFEFECEC)),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(0)),
              alignment: const AlignmentDirectional(-1, 0),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Search field
                    Expanded(
                      child: TextFormField(
                        controller: _searchCtrl,
                        onFieldSubmitted: (_) => _onSearchPressed(),
                        decoration: InputDecoration(
                          hintText: 'Search by name',
                          enabledBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: Color(0xFF021036),
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: const BorderSide(color: Color(0xFF021036), width: 2),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF1F4F8),
                          prefixIcon: const Icon(Icons.search_rounded,
                              color: Color(0xFF384E58), size: 20),
                        ),
                        style: GoogleFonts.notoSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF021036),
                        ),
                        maxLines: 1,
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Search button (same size as others)
                    _SquareIconButton(
                      onPressed: _onSearchPressed,
                      bgColor: const Color(0xFF021036),
                      borderColor: Colors.white,
                      icon: Icons.search_rounded,
                    ),
                    const SizedBox(width: 12),

                    // Sort button (cycles: none -> asc -> desc)
                    _SquareIconButton(
                      onPressed: _toggleSort,
                      bgColor: const Color(0xFF021036),
                      borderColor: Colors.black,
                      // Neutral shows swap_vert, asc shows A→Z, desc shows Z→A
                      icon: _sort == SortMode.none
                          ? Icons.swap_vert
                          : _sort == SortMode.asc
                          ? Icons.arrow_upward // or Icons.sort_by_alpha on Material 3
                          : Icons.arrow_downward,
                      tooltip: _sort == SortMode.none
                          ? 'Default order'
                          : _sort == SortMode.asc
                          ? 'Ascending (A→Z)'
                          : 'Descending (Z→A)',
                    ),
                    const SizedBox(width: 12),

                    // Filter button
                    _SquareIconButton(
                      onPressed: _openFilterSheet,
                      bgColor: const Color(0xFF021036),
                      borderColor: Colors.white,
                      icon: Icons.tune_rounded,
                    ),
                  ],
                ),
              ),
            ),
            if (_selectedCategory != null && _selectedCategory!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: InputChip(
                    label: Text('Category: ${_selectedCategory!}'),
                    onDeleted: () { setState(() => _selectedCategory = null); _applyAll(); },
                  ),
                ),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 0),
                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance
                          .collection('spare_parts')
                          .snapshots(),
                      builder: (context, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (snap.hasError) {
                          return Center(child: Text('Error: ${snap.error}'));
                        }

                        final docs = snap.data?.docs ?? [];
                        // Map docs -> maps your UI expects
                        final raw = docs.map((d) {
                          final data = d.data();
                          num asNum(dynamic v) =>
                              v is num ? v : num.tryParse('$v') ?? 0;
                          int asInt(dynamic v) =>
                              v is int ? v : int.tryParse('$v') ?? 0;
                          double asDouble(dynamic v) =>
                              v is num ? v.toDouble() : double.tryParse('$v') ?? 0.0;

                          return {
                            'id': d.id,
                            'partName': (data['partName'] ?? '').toString(),
                            'partId': (data['partId'] ?? '').toString(),
                            'quantity': asInt(data['quantity']),
                            'minStock': asInt(data['minStock']),
                            'sellPrice': asDouble(data['sellPrice']),
                            'cost': asDouble(data['cost']),
                            'category': (data['category'] ?? '').toString(),
                            'department': (data['department'] ?? '').toString(),
                            'imagePath': (data['imagePath'] ?? '').toString(),
                          };
                        }).toList();
                        _lastRaw = raw;
                        // Apply top-level page filter
                        List<Map<String, dynamic>> filtered;
                        switch (widget.filter) {
                          case 'lowStock':
                          // strictly low stock: qty > 0 && qty < minStock
                            filtered = raw.where((p) {
                              final q = (p['quantity'] as int);
                              final m = (p['minStock'] as int);
                              return q > 0 && m > 0 && q < m;
                            }).toList();
                            break;
                          case 'outOfStock':
                          // out of stock includes zero or negative
                            filtered = raw.where((p) => (p['quantity'] as int) <= 0).toList();
                            break;
                          default:
                            filtered = raw;
                        }

                        final visible = _process(filtered);

                        if (visible.isEmpty) {
                          return const SizedBox(
                            height: 280,
                            child: Center(child: Text('No spare parts found.')),
                          );
                        }

                        return ListView.separated(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          itemCount: visible.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 15),
                          itemBuilder: (context, index) {
                            final p = visible[index];
                            final double cost = p['cost'] is num
                                ? (p['cost'] as num).toDouble()
                                : double.tryParse('${p['cost']}') ?? 0.0;
                            final double sellPrice = p['sellPrice'] is num
                                ? (p['sellPrice'] as num).toDouble()
                                : double.tryParse('${p['sellPrice']}') ?? 0.0;
                            final int minStock = p['minStock'] is int
                                ? p['minStock'] as int
                                : int.tryParse('${p['minStock']}') ?? 0;

                            return _PartTile(
                              docId: p['id'] as String,
                              title: ((p['partName'] as String?)?.trim().isNotEmpty ?? false)
                                  ? p['partName'] as String
                                  : 'Unnamed Part',
                              partId: (p['partId'] as String?) ?? '',
                              category: (p['category'] as String?) ?? '',
                              quantity: p['quantity'] as int,
                              location: (p['department'] as String?) ?? '—',
                              lastRestocked: '',
                              imageUrl: (p['imagePath'] as String?) ?? '',
                              inStockColor: Colors.green,
                              costPrice: cost,
                              sellPrice: sellPrice,
                              minStock: minStock,
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _PartTile extends StatelessWidget {
  const _PartTile({
    required this.docId,
    required this.title,
    required this.partId,
    required this.category,
    required this.quantity,
    required this.location,
    required this.lastRestocked,
    required this.imageUrl,
    required this.costPrice,
    required this.sellPrice,
    this.minStock,
    this.inStockColor = const Color(0xFF04A24C),
  });
  final String docId;
  final String title;
  final String partId;
  final String category;
  final int quantity;
  final String location;
  final String lastRestocked;
  final String imageUrl;
  final Color inStockColor;
  final double costPrice;
  final double sellPrice;
  final int? minStock;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: const [
          BoxShadow(
            blurRadius: 2,
            color: Color(0x1A000000),
            offset: Offset(0, 1),
          ),
        ],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 80,
                height: 80,
                child: imageUrl.isNotEmpty
                    ? Image.memory(
                        base64Decode(imageUrl),
                        fit: BoxFit.contain,
                      )
                    : Container(
                        color: const Color(0xFFF1F4F8),
                        child: const Icon(
                          Icons.inventory_2,
                          color: Color(0xFF57636C),
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),

            // Text block
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + green dot
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.urbanist(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF57636C),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const SizedBox(
                        width: 8,
                        height: 8,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Color(0xFF04A24C),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // if (partId.trim().isNotEmpty)
                  //   Text(
                  //     'Part ID: $partId',
                  //     style: GoogleFonts.urbanist(
                  //       fontSize: 12,
                  //       color: const Color(0xFF57636C),
                  //     ),
                  //   ),
                  Text(
                    'Category: $category',
                    style: GoogleFonts.urbanist(
                      fontSize: 15,
                      color: Colors.grey,
                    ),
                  ),
                  if (minStock != null)
                    Text(
                      'Min Stock Level: ${minStock! > 0 ? '$minStock units' : 'Not set'}',
                      style: GoogleFonts.urbanist(
                        fontSize: 15,
                        color: const Color(0xFF57636C),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(children: [
                        const Icon(Icons.price_change, size: 16, color: Color(0xFF384E58)),
                        const SizedBox(width: 6),
                        Text('Cost: RM $costPrice',
                          style: GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFF384E58)),
                        ),
                      ]),
                      Row(children: [
                        const Icon(Icons.sell, size: 16, color: Color(0xFF384E58)),
                        const SizedBox(width: 6),
                        Text('Sell: RM $sellPrice',
                          style: GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFF384E58)),
                        ),
                      ]),
                    ],
                  ),
                  const SizedBox(height:4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Builder(
                          builder: (_) {
                            final safeMin = minStock ?? 0;
                            late final Color statusColor;
                            late final String statusText;
                            if (quantity <= 0) {
                              statusColor = Colors.red;
                              statusText = 'Out of Stock';
                            } else if (safeMin > 0 && quantity < safeMin) {
                              statusColor = Colors.orangeAccent;
                              statusText = 'Low Stock';
                            } else {
                              statusColor = Colors.green;
                              statusText = 'In Stock';
                            }

                            return Text(
                              '$statusText: $quantity units',
                              style: GoogleFonts.notoSans(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: statusColor,
                              ),
                            );
                          },
                        ),

                        if (lastRestocked.isNotEmpty)
                          Text(
                            'Last Restocked: $lastRestocked',
                            style: GoogleFonts.urbanist(
                              fontSize: 12,
                              color: const Color(0xFF57636C),
                            ),
                          ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            SizedBox(
                              height: 28,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  backgroundColor: const Color(0xFF616161),
                                  foregroundColor: const Color(0xFFF1F4F8),
                                  side: const BorderSide(
                                    color: Color(0xFF4B39EF),
                                    width: 1,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 0,
                                ),
                                onPressed: () {

                                  Navigator.push(context, MaterialPageRoute(builder: (content)=>IVSparePartDetailsWidget(sparePartId:docId) ));
                                },
                                child: const Text(
                                  'Details',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              height: 28,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 0,
                                ),
                                onPressed: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context)=>IVRestockWidget(sparePartId: docId,))
                                  );
                                },
                                child: const Text(
                                  'Restock',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SquareIconButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Color bgColor;
  final Color borderColor;
  final IconData icon;
  final String? tooltip;

  const _SquareIconButton({
    super.key,
    required this.onPressed,
    required this.bgColor,
    required this.borderColor,
    required this.icon,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final btn = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, color: const Color(0xFFFAF6F4), size: 20),
        onPressed: onPressed,
      ),
    );
    return tooltip == null ? btn : Tooltip(message: tooltip!, child: btn);
  }
}

