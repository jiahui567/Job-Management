import 'package:flutter/material.dart';
import 'package:flutter_flow/View/inventory/add_new_part.dart';
import 'package:flutter_flow/View/inventory/spare_part_detail.dart';
import 'package:flutter_flow/View/inventory/stock_value.dart';
import 'package:flutter_flow/View/inventory/total_spare_part.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';

import 'inventory_report.dart';
import 'low_stock.dart';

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

  // --- Example breakdown data (percentages should sum ~100)
  final List<_CategorySlice> breakdown = const [
    _CategorySlice('Engine Components', 22),
    _CategorySlice('Electrical Parts', 24),
    _CategorySlice('Body Parts', 11),
    _CategorySlice('Fluids', 19),
    _CategorySlice('Tires & Wheels', 23),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
          child: SingleChildScrollView(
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
                        value: '1,254',
                        label: 'Total Spare Parts',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => IVTotalSparePartWidget(filter:"all"),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      _StatTile(
                        color: const Color(0xFFFDECD2),
                        icon: const Icon(
                          Icons.warning_rounded,
                          color: Color(0xFFF57C00),
                          size: 32,
                        ),
                        value: '12',
                        label: 'Low Stock Items',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => IVTotalSparePartWidget(filter:"lowStock"),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      _StatTile(
                        color: const Color(0xFFFADEE2),
                        icon: const Icon(
                          Icons.cancel_rounded,
                          color: Color(0xFFD32F2F),
                          size: 32,
                        ),
                        value: '3',
                        label: 'Out of Stock',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => IVTotalSparePartWidget(filter:"outOfStock"),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      _StatTile(
                        color: const Color(0xB2D6FFD6),
                        icon: const Icon(
                          Icons.attach_money_rounded,
                          color: Color(0xFF388E3C),
                          size: 32,
                        ),
                        value: 'RM 150K',
                        label: 'Stock Value',
                        onTap: () =>{
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:(context) => const IVStockValueWidget(),
                            ),
                          )
                        }
                      ),
                    ],
                  ),
                ),

                // --- Quick Actions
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
                            borderColor: const Color(
                              0xFF2A3347,
                            ),
                            icon: const FaIcon(
                              FontAwesomeIcons.cartArrowDown,
                              size: 28,
                              color: Color(0xFF556170),
                            ),
                            label: 'Request New Parts',
                            onTap: () async {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => IVAddNewPartsWidget(),
                                ),
                              );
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
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context)=>IVTotalSparePartWidget(filter: "all",),),
                            ),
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
                              // Navigator.push(
                              //   context,
                              //   MaterialPageRoute(
                              //     builder: (context) =>
                              //     //TODO
                              //         IVSparePartDetailsWidget(),// need change, because i do testing view ui only
                              //   ),
                              // );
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
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      IVInventoryReportWidget(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // --- Inventory Breakdown (Pie)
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
                          SizedBox(
                            height: 220,
                            child: PieChart(
                              PieChartData(
                                sectionsSpace: 2,
                                centerSpaceRadius: 0,
                                sections: List.generate(
                                  breakdown.length,
                                  (i) => PieChartSectionData(
                                    value: breakdown[i].percent.toDouble(),
                                    radius: 80,
                                    color: chartColors[i % chartColors.length],
                                    title: '${breakdown[i].percent}%',
                                    titleStyle: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Column(
                            children: List.generate(breakdown.length, (i) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 16,
                                          height: 16,
                                          decoration: BoxDecoration(
                                            color:
                                                chartColors[i %
                                                        chartColors.length]
                                                    .withOpacity(1),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          breakdown[i].label,
                                          style: GoogleFonts.urbanist(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14,
                                            color: const Color(0xFF161C24),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '${breakdown[i].percent}%',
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
          ),
        ),
      ),
    );
  }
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
  final int percent;
  const _CategorySlice(this.label, this.percent);
}
