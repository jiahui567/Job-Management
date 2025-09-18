import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_flow/View/inventory/total_spare_part.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../Controller/spare_part_controller.dart';
import '../../Model/spare_part_model.dart';

class IVStockValueWidget extends StatefulWidget {
  const IVStockValueWidget({super.key});

  static String routeName = 'IV_StockValue';
  static String routePath = 'iVStockValue';

  @override
  State<IVStockValueWidget> createState() => _IVStockValueWidgetState();
}

class _IVStockValueWidgetState extends State<IVStockValueWidget> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final _controller = SparePartController();
  late Future<StockValueMetrics> _future;
  @override
  void initState() {
    super.initState();
    _future = _controller.fetchStockValueMetrics();
  }

  @override
  void dispose() {
    super.dispose();
  }
  String rm(num v) => 'RM ${v.toStringAsFixed(2)}';
  String percent(num v) => '${v.toStringAsFixed(1)}%';
  String comma(int v) => v.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: Color(0xFFEFECEC),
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
            'Stock Value',
            style: GoogleFonts.urbanist(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.normal,
              letterSpacing: 0.0,
              color: Color(0xFFF1F4F8),
            ),
          ),
          actions: [],
          centerTitle: false,
          elevation: 0,
        ),
        body: SafeArea(
          top: true,
          child: FutureBuilder<StockValueMetrics>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Center(child: Text('Error: ${snap.error}'));
              }
              final metrics = snap.data!;
              final highest = metrics.highestSalesCategory;
              final lowest = metrics.lowestCostCategory;

              return Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),

                      // ==== GRID CARDS (bind values) ====
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(30, 0, 30, 0),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final isWide = constraints.maxWidth >= 600;
                            const spacing = 15.0;
                            final availableWidth = constraints.maxWidth;
                            final cardWidth = isWide
                                ? (availableWidth - spacing) / 2
                                : availableWidth;
                            final cards = <Widget>[
                              _MetricCard(
                                borderColor: const Color(0xFF780C28),
                                icon: Icons.attach_money_rounded,
                                iconColor: const Color(0xFF780C28),
                                title: rm(metrics.totalCost),
                                subtitle: 'Total Stock Value',
                                titleColor: const Color(0xFF336A4A),
                              ),
                              _MetricCard(
                                borderColor: const Color(0xFF780C28),
                                icon: Icons.inventory_2_outlined,
                                iconColor: const Color(0xFF780C28),
                                title: comma(metrics.totalUnits),
                                subtitle: 'Total Items (Units on Hand)',
                                titleColor: const Color(0xFF35252f),
                              ),
                              _MetricCard(
                                borderColor: const Color(0xFF780C28),
                                icon: Icons.trending_up_rounded,
                                iconColor: const Color(0xFF6D604A),
                                title: highest?.name ?? '-',
                                subtitle: 'Highest Value Category',
                                trailingSmall:
                                    highest != null ? rm(highest.totalCost) : null,
                                titleColor: const Color(0xFF6D604A),
                              ),
                              _MetricCard(
                                borderColor: const Color(0xFF780C28),
                                icon: Icons.trending_down_rounded,
                                iconColor: const Color(0xFF305d72),
                                title: lowest?.name ?? '-',
                                subtitle: 'Lowest Value Category',
                                trailingSmall:
                                    lowest != null ? rm(lowest.totalCost) : null,
                                titleColor: const Color(0xFF174b64),
                              ),
                            ];

                            return Wrap(
                              spacing: spacing,
                              runSpacing: spacing,
                              children: cards
                                  .map(
                                    (card) => SizedBox(
                                      width:
                                          cardWidth.clamp(0.0, availableWidth),
                                      child: card,
                                    ),
                                  )
                                  .toList(),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.all(16),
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
                              children: [
                                Text(
                                  'Stock Value by Category',
                                  style: GoogleFonts.urbanist(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 18,
                                    color: const Color(0xFF0B191E),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                SizedBox(
                                  height: 250,
                                  child: PieChart(
                                    PieChartData(
                                      sectionsSpace: 2,
                                      centerSpaceRadius: 40,
                                      sections: _buildPieSections(metrics.categories),
                                    ),
                                  ),
                                ),
                                Column(
                                  children: metrics.categories.asMap().entries.map((entry) {
                                    final i = entry.key;
                                    final c = entry.value;
                                    final colors = [
                                      Colors.blueAccent,
                                      Colors.green,
                                      Colors.orange,
                                      Colors.purple,
                                      Colors.red,
                                      Colors.teal,
                                    ];
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 14,
                                            height: 14,
                                            decoration: BoxDecoration(
                                              color: colors[i % colors.length],
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            '${c.name} - RM ${c.totalCost.toStringAsFixed(2)}',
                                            style: GoogleFonts.urbanist(fontSize: 14),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),


                      // ===== Category Breakdown List (dynamic) =====
                      _CategoryBreakdownList(
                        categories: metrics.categories, // we’ll define this widget below
                        rm: rm,
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
class _CategoryBreakdownList extends StatelessWidget {
  final List<CategoryStat> categories;
  final String Function(num) rm;

  const _CategoryBreakdownList({
    required this.categories,
    required this.rm,
  });

  @override
  Widget build(BuildContext context) {
    final cats = [...categories]..sort((a, b) => b.totalSales.compareTo(a.totalSales));
    return Column(
      children: [
        Text(
          'Category Breakdown',
          style: GoogleFonts.urbanist(
              fontSize: 20, fontWeight: FontWeight.w800, color: const Color(0xFF0B191E)),
        ),
        const SizedBox(height: 6),
        ...cats.map((c) => Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(10, 0, 10, 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => IVTotalSparePartWidget(
                    filter: 'all',                 // or 'lowStock' if you want
                    initialCategory: c.name,       // <-- this pre-filters by category
                  ),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: const [BoxShadow(blurRadius: 4, color: Color(0x1A000000), offset: Offset(0,2))],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.name,
                            style: GoogleFonts.urbanist(
                                fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF08415A)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${c.skuCount} items • Avg: ${rm(c.avgSellWeighted)}/item',
                            style: GoogleFonts.notoSans(
                                fontSize: 12, fontWeight: FontWeight.w500, color: const Color(0xFF384e58)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            rm(c.totalCost),
                            style: GoogleFonts.urbanist(
                                fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF336a4a)),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Color(0xFF384E58), size: 30),
                  ],
                ),
              ),
            ),
          ),
        )),
      ],
    );
  }
}
class _MetricCard extends StatelessWidget {
  final Color borderColor;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Color titleColor;
  final String? trailingSmall;

  const _MetricCard({
    required this.borderColor,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.titleColor,
    this.trailingSmall,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: const [BoxShadow(color: Color(0x1A000000), offset: Offset(0,2))],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor,width: 1.5),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.urbanist(
                fontSize: 20, fontWeight: FontWeight.w800, color: titleColor),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: GoogleFonts.notoSans(
                fontSize: 12, fontWeight: FontWeight.w500, color: const Color(0xFF384e58)),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (trailingSmall != null) ...[
            const SizedBox(height: 6),
            Text(
              trailingSmall!,
              style: GoogleFonts.urbanist(
                  fontSize: 11, fontWeight: FontWeight.w600, color: titleColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
List<PieChartSectionData> _buildPieSections(List<CategoryStat> categories) {
  final totalValue = categories.fold<double>(0, (sum, c) => sum + c.totalCost);
  final colors = [
    Colors.blueAccent,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.red,
    Colors.teal,
  ];

  return categories.asMap().entries.map((entry) {
    final i = entry.key;
    final c = entry.value;
    final percent = totalValue > 0 ? (c.totalCost / totalValue) * 100 : 0.0;

    return PieChartSectionData(
      value: c.totalCost,
      color: colors[i % colors.length],
      radius: 80,
      title: '${percent.toStringAsFixed(1)}%',
      titleStyle: GoogleFonts.urbanist(
        fontWeight: FontWeight.bold,
        fontSize: 12,
        color: Colors.white,
      ),
    );
  }).toList();
}
