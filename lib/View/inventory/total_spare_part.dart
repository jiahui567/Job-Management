import 'dart:ui';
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
  const IVTotalSparePartWidget({super.key,required this.filter});

  @override
  State<IVTotalSparePartWidget> createState() => _IVTotalSparePartWidgetState();
}

class _IVTotalSparePartWidgetState extends State<IVTotalSparePartWidget> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final sparePartController = SparePartController();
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
  }

  @override
  void dispose() {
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
              width: 40.88,
              height: 40.88,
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
              alignment: AlignmentDirectional(-1, 0),
              child: Padding(
                padding: EdgeInsets.all(10),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: TextFormField(
                        // controller: _model.textController,
                        obscureText: false,
                        decoration: InputDecoration(
                          hintText: 'Search ',
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Color(0xFF021036),
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Color(0x00000000),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Color(0x00000000),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Color(0x00000000),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          filled: true,
                          fillColor: Color(0xFFF1F4F8),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: Color(0xFF384E58),
                            size: 20,
                          ),
                        ),
                        style: GoogleFonts.notoSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontStyle: FontStyle.normal,
                          letterSpacing: 0.0,
                          color: const Color(0xFF021036),
                        ),
                        maxLines: null,
                      ),
                    ),
                    SizedBox(width: 12),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF021036),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.black, width: 1.5),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: FaIcon(
                          FontAwesomeIcons.sortUp,
                          color: Color(0xFFFAF6F4),
                          size: 20,
                        ),
                        onPressed: () {
                          print('IconButton pressed ...');
                        },
                      ),
                    ),
                    SizedBox(width: 12),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF021036),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white, width: 1),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.tune_rounded,
                          color: Color(0xFFFAF6F4),
                          size: 20,
                        ),
                        onPressed: () {
                          print('IconButton pressed ...');
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                // child: ListView.separated(
                //   padding: const EdgeInsets.symmetric(vertical: 15),
                //   itemCount: 1,
                //   separatorBuilder: (_, __) => const SizedBox(height: 15),
                //   itemBuilder: (context, index) =>  _PartTile(),
                // ),
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: _fetch(sparePartController),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final parts = snapshot.data!;
                    if (parts.isEmpty) {
                      return const SizedBox(
                        height: 280,
                        child: Center(child: Text('No spare parts found.')),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      itemCount: parts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 15),
                      itemBuilder: (context, index) {
                        final p = parts[index];

                        return _PartTile(
                          docId:p['id'],
                          title:
                              (p['partName'] as String?)?.trim().isNotEmpty ==
                                  true
                              ? p['partName'] as String
                              : 'Unnamed Part',
                          partId: (p['partId'] as String?) ?? '',
                          category: (p['category'] as String?) ?? '',
                          quantity: (p['quantity'] is int)
                              ? p['quantity'] as int
                              : int.tryParse('${p['quantity']}') ?? 0,
                          location: (p['department'] as String?) ?? '—',
                          lastRestocked: '',
                          imageUrl:
                              (p['imageUrl'] as String?) ?? '',
                          inStockColor:
                              Colors.green,
                        );
                      },
                    );
                  },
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
                width: 50,
                height: 50,
                child: imageUrl.isNotEmpty
                    ? Image.network(imageUrl, fit: BoxFit.cover)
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

                  Text(
                    'Part ID: $partId',
                    style: GoogleFonts.urbanist(
                      fontSize: 12,
                      color: const Color(0xFF57636C),
                    ),
                  ),
                  Text(
                    'Category: $category',
                    style: GoogleFonts.urbanist(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Align(
                    alignment: Alignment.centerRight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (quantity == 0)
                          Text(
                            'In Stock: $quantity units',
                            style: GoogleFonts.notoSans(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          )
                        else if (quantity > 0 && quantity < 10)
                          Text(
                            'In Stock: $quantity units',
                            style: GoogleFonts.notoSans(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.orangeAccent,
                            ),
                          )
                        else if (quantity >= 10)
                            Text(
                              'In Stock: $quantity units',
                              style: GoogleFonts.notoSans(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                        Text(
                          'Location: $location',
                          style: GoogleFonts.urbanist(
                            fontSize: 12,
                            color: const Color(0xFF57636C),
                          ),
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
                                  // TODO: navigate to details with the part id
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
