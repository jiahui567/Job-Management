import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_flow/View/inventory/add_new_part.dart';
import 'package:flutter_flow/View/inventory/stock_value.dart';
import 'package:flutter_flow/View/inventory/total_spare_part.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'inventory_report.dart';

class IVDashboardPage extends StatefulWidget {
  const IVDashboardPage({super.key});

  static const String routeName = 'IV_Dashboard';
  static const String routePath = '/iVDashboard';

  @override
  State<IVDashboardPage> createState() => _IVDashboardPageState();
}

class _IVDashboardPageState extends State<IVDashboardPage> {
  // --- Colors used for the pie chart (kept close to your originals)
  static const chartColors = <Color>[
    Color(0x881976D2),
    Color(0x85F57C00),
    Color(0x8C388E3C),
    Color(0x85D32F2F),
    Color(0x897B1FA2),
  ];
  static const int _lowStockThreshold = 10;

  final Stream<QuerySnapshot<Map<String, dynamic>>> _inventoryStream =
      FirebaseFirestore.instance.collection('spare_parts').snapshots();

  final NumberFormat _countFormat = NumberFormat.decimalPattern();
  final NumberFormat _compactCurrencyFormat =
      NumberFormat.compactCurrency(symbol: 'RM ');
  final NumberFormat _standardCurrencyFormat =
      NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);

  @override
  Widget build(BuildContext context) {
    final titleStyle = GoogleFonts.urbanist(
      fontWeight: FontWeight.w800,
      color: const Color(0xFF3B2E5A), // dark purple-ish
      fontSize: 24,
    );

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F8FA),
        appBar: AppBar(
          backgroundColor: const Color(0xFF021036),
          elevation: 2,
          centerTitle: true,
          title: Text(
            'Inventory Control',
            style: GoogleFonts.urbanist(
              color: const Color(0xFFF1F4F8),
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: SafeArea(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _inventoryStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Color(0xFFD32F2F)),
                        const SizedBox(height: 12),
                        Text(
                          'Failed to load inventory data. Please check your connection.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.urbanist(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: const Color(0xFF3B2E5A),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final docs = snapshot.data?.docs ??
                  const <QueryDocumentSnapshot<Map<String, dynamic>>>[];
              final stats = _calculateStats(docs);

              return _buildDashboardContent(context, titleStyle, stats);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardContent(
      BuildContext context, TextStyle titleStyle, _InventoryStats stats) {
    final totalSpareParts = _formatCount(stats.totalItems);
    final lowStockItems = _formatCount(stats.lowStockItems);
    final outOfStockItems = _formatCount(stats.outOfStockItems);
    final stockValue = _formatCurrency(stats.stockValue);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: [
                _StatTile(
                  color: const Color(0xFFCFE5F6),
                  icon: const FaIcon(
                    FontAwesomeIcons.box,
                    color: Color(0xFF1A1741),
                    size: 32,
                  ),
                  value: totalSpareParts,
                  label: 'Total Spare Parts',
                  onTap: () async {
                    final changed = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            IVTotalSparePartWidget(filter: "all"),
                      ),
                    );
                    if (changed == true && mounted) {
                      setState(() {});
                    }
                  },
                ),
                const SizedBox(width: 16),
                _StatTile(
                  color: const Color(0xFFFDECD2),
                  icon: const Icon(
                    Icons.warning_rounded,
                    color: Color(0xFFF57C00),
                    size: 32,
                  ),
                  value: lowStockItems,
                  label: 'Low Stock Items',
                  onTap: () async {
                    final changed = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            IVTotalSparePartWidget(filter: "lowStock"),
                      ),
                    );
                    if (changed == true && mounted) {
                      setState(() {});
                    }
                  },
                ),
                const SizedBox(width: 16),
                _StatTile(
                  color: const Color(0xFFFADEE2),
                  icon: const Icon(
                    Icons.cancel_rounded,
                    color: Color(0xFFD32F2F),
                    size: 32,
                  ),
                  value: outOfStockItems,
                  label: 'Out of Stock',
                  onTap: () async {
                    final changed = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            IVTotalSparePartWidget(filter: "outOfStock"),
                      ),
                    );
                    if (changed == true && mounted) {
                      setState(() {});
                    }
                  },
                ),
                const SizedBox(width: 16),
                _StatTile(
                  color: const Color(0xB2D6FFD6),
                  icon: const Icon(
                    Icons.attach_money_rounded,
                    color: Color(0xFF388E3C),
                    size: 32,
                  ),
                  value: stockValue,
                  label: 'Stock Value',
                  onTap: () async {
                    final changed = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const IVStockValueWidget(),
                      ),
                    );
                    if (changed == true && mounted) {
                      setState(() {});
                    }
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(30, 0, 30, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text('Quick Actions', style: titleStyle),
                ),
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 1.5,
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  children: [
                    _ActionCard(
                      borderColor: const Color(0xFF2A3347),
                      icon: const FaIcon(
                        FontAwesomeIcons.cartArrowDown,
                        size: 28,
                        color: Color(0xFF556170),
                      ),
                      label: 'Request New Parts',
                      onTap: () async {
                        final created = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => IVAddNewPartsWidget(),
                          ),
                        );
                        if (created == true && mounted) {
                          setState(() {});
                        }
                      },
                    ),
                    _ActionCard(
                      borderColor: const Color(0xFF2A3347),
                      icon: const Icon(
                        Icons.inventory_rounded,
                        size: 30,
                        color: Color(0xFF556170),
                      ),
                      label: 'View Inventory List',
                      onTap: () async {
                        final changed = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                IVTotalSparePartWidget(filter: "all"),
                          ),
                        );
                        if (changed == true && mounted) {
                          setState(() {});
                        }
                      },
                    ),
                    _ActionCard(
                      borderColor: const Color(0xFF2A3347),
                      icon: const Icon(
                        Icons.hourglass_empty_rounded,
                        size: 30,
                        color: Color(0xFF556170),
                      ),
                      label: 'Check Low Stock',
                      onTap: () async {
                        final changed = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                IVTotalSparePartWidget(filter: "lowStock"),
                          ),
                        );
                        if (changed == true && mounted) {
                          setState(() {});
                        }
                      },
                    ),
                    _ActionCard(
                      borderColor: const Color(0xFF2A3347),
                      icon: const Icon(
                        Icons.description_rounded,
                        size: 32,
                        color: Color(0xFF556170),
                      ),
                      label: 'Generate Report',
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => IVInventoryReportWidget(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A000000),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Inventory Breakdown by Category',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.urbanist(
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF3B2E5A),
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (stats.breakdown.isEmpty)
                      SizedBox(
                        height: 220,
                        child: Center(
                          child: Text(
                            'No inventory data available yet.',
                            style: GoogleFonts.urbanist(
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                              color: const Color(0xFF636F81),
                            ),
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: 220,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 2,
                            centerSpaceRadius: 0,
                            sections: List.generate(
                              stats.breakdown.length,
                              (i) {
                                final slice = stats.breakdown[i];
                                return PieChartSectionData(
                                  value: slice.quantity.toDouble(),
                                  radius: 80,
                                  color: chartColors[i % chartColors.length],
                                  title: _formatPercent(slice.percent),
                                  titleStyle: GoogleFonts.poppins(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: Colors.black87,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    if (stats.breakdown.isEmpty)
                      Text(
                        'Add spare parts to see the category breakdown.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.urbanist(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          color: const Color(0xFF161C24),
                        ),
                      )
                    else
                      Column(
                        children: List.generate(stats.breakdown.length, (i) {
                          final slice = stats.breakdown[i];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 16,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        color: chartColors[i % chartColors.length],
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      slice.label,
                                      style: GoogleFonts.urbanist(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                        color: const Color(0xFF161C24),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '${_formatPercent(slice.percent)} (${_formatCount(slice.quantity)} units)',
                                  style: GoogleFonts.urbanist(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: const Color(0xFF161C24),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  String _formatCount(int value) => _countFormat.format(value);

  String _formatCurrency(double value) {
    if (value >= 1000) {
      return _compactCurrencyFormat.format(value);
    }
    return _standardCurrencyFormat.format(value);
  }

  String _formatPercent(double value) {
    if (value == 0) {
      return '0%';
    }
    if (value < 10) {
      return '${value.toStringAsFixed(1)}%';
    }
    return '${value.toStringAsFixed(0)}%';
  }

  _InventoryStats _calculateStats(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    if (docs.isEmpty) {
      return const _InventoryStats(
        totalItems: 0,
        distinctParts: 0,
        lowStockItems: 0,
        outOfStockItems: 0,
        stockValue: 0,
        breakdown: <_CategorySlice>[],
      );
    }

    int totalItems = 0;
    int lowStock = 0;
    int outOfStock = 0;
    double totalValue = 0;
    final Map<String, int> quantityByCategory = {};

    for (final doc in docs) {
      final data = doc.data();
      final quantity = _parseInt(data['quantity']);
      final minStock = _parseInt(data['minStock']);

      final safeQuantity = quantity > 0 ? quantity : 0;
      totalItems += safeQuantity;

      if (safeQuantity <= 0) {
        outOfStock++;
      } else {
        final effectiveThreshold =
            minStock > 0 ? minStock : _lowStockThreshold;
        if (safeQuantity < effectiveThreshold) {
          lowStock++;
        }
      }

      final unitValue = _resolveUnitValue(data);
      totalValue += unitValue * safeQuantity;

      final category = _parseCategory(data['category']);
      quantityByCategory[category] =
          (quantityByCategory[category] ?? 0) + safeQuantity;
    }

    final breakdown = _buildCategorySlices(quantityByCategory);

    return _InventoryStats(
      totalItems: totalItems,
      distinctParts: docs.length,
      lowStockItems: lowStock,
      outOfStockItems: outOfStock,
      stockValue: totalValue,
      breakdown: breakdown,
    );
  }

  int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  double _parseDouble(dynamic value) {
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  double _resolveUnitValue(Map<String, dynamic> data) {
    double? fallback;
    for (final key in const ['cost', 'price', 'sellPrice']) {
      if (!data.containsKey(key)) continue;
      final parsed = _parseDouble(data[key]);
      if (parsed > 0) {
        return parsed;
      }
      fallback ??= parsed;
    }
    return fallback ?? 0;
  }

  String _parseCategory(dynamic value) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return 'Uncategorized';
  }

  List<_CategorySlice> _buildCategorySlices(Map<String, int> categoryData) {
    if (categoryData.isEmpty) {
      return const <_CategorySlice>[];
    }

    final totalQuantity =
        categoryData.values.fold<int>(0, (sum, qty) => sum + qty);
    if (totalQuantity == 0) {
      return const <_CategorySlice>[];
    }

    final entries = categoryData.entries
        .where((entry) => entry.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (entries.isEmpty) {
      return const <_CategorySlice>[];
    }

    final List<MapEntry<String, int>> topEntries =
        entries.take(5).toList(growable: true);
    if (entries.length > 5) {
      final othersTotal =
          entries.skip(5).fold<int>(0, (sum, entry) => sum + entry.value);
      if (othersTotal > 0) {
        topEntries.add(MapEntry('Others', othersTotal));
      }
    }

    return topEntries
        .map((entry) => _CategorySlice(
              entry.key,
              (entry.value / totalQuantity) * 100,
              entry.value,
            ))
        .toList();
  }
}

class _InventoryStats {
  final int totalItems;
  final int distinctParts;
  final int lowStockItems;
  final int outOfStockItems;
  final double stockValue;
  final List<_CategorySlice> breakdown;

  const _InventoryStats({
    required this.totalItems,
    required this.distinctParts,
    required this.lowStockItems,
    required this.outOfStockItems,
    required this.stockValue,
    required this.breakdown,
  });
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.color,
    required this.icon,
    required this.value,
    required this.label,
    this.onTap,
    this.valueFontSize = 20,
  });

  final Color color;
  final Widget icon;
  final String value;
  final String label;
  final VoidCallback? onTap;
  final double valueFontSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            height: 148,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(
                  blurRadius: 2,
                  color: Color(0x33000000),
                  offset: Offset(2, 2),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icon,
                const SizedBox(height: 8),
                Text(
                  value,
                  style: GoogleFonts.urbanist(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF161C24),
                    fontSize: valueFontSize,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.urbanist(
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF636F81),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'View >',
                    style: GoogleFonts.notoSans(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: const Color(0xFF161C24),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.borderColor,
    required this.icon,
    required this.label,
    this.onTap,
  });

  final Color borderColor;
  final Widget icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBF2), // floral white
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 2),
          boxShadow: const [
            BoxShadow(
              blurRadius: 4,
              color: Color(0x33000000),
              offset: Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.urbanist(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF556170), // feldgrau-ish
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategorySlice {
  final String label;
  final double percent;
  final int quantity;

  const _CategorySlice(this.label, this.percent, this.quantity);
}
