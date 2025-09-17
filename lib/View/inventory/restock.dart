import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../Controller/spare_part_controller.dart';
import 'package:flutter/services.dart';

class IVRestockWidget extends StatefulWidget {
  final String sparePartId;
  const IVRestockWidget({super.key,required this.sparePartId});


  @override
  State<IVRestockWidget> createState() => _IVRestockWidgetState();
}

class _IVRestockWidgetState extends State<IVRestockWidget> {
  final SparePartController _controller = SparePartController();
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final _options = const ['Sakura Supplier', 'Honda Parts Co', 'AutoMax Supply'];
  String? _selected;
  final _optionsWarehouse = const ['Warehouse A', 'Warehouse B', 'Main Storage'];
  String? _selectedWarehouse;
  final TextEditingController qtyController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  @override
  void initState() {
    qtyController.clear();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _confirmRestock() async {
    final qtyText = qtyController.text.trim();
    final qtyToAdd = int.tryParse(qtyText);

    if (qtyToAdd == null || qtyToAdd <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid quantity")),
      );
      return;
    }

    try {
      await _controller.restockSparePart(
        docId: widget.sparePartId,
        quantityToAdd: qtyToAdd,
        supplier: _selected,
        warehouse: _selectedWarehouse,
        notes: notesController.text,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Stock updated successfully")),
      );
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }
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
          leading:IconButton(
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
            'Restock',
            textAlign: TextAlign.start,
            style: GoogleFonts.urbanist(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.normal,
              letterSpacing: 0.0,
              color: Color(0xFFF1F4F8),
            ),
          ),
          centerTitle: false,
          elevation: 0,
        ),
        body: SafeArea(
          top: true,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: Color(0xFFEFECEC),
              ),
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height:16),
                    FutureBuilder(
                      future: _controller.fetchSparePartDetail(widget.sparePartId),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (!snapshot.hasData || snapshot.data == null) {
                          return const Center(child: Text("Part not found"));
                        }
                        final part = snapshot.data!;
                        final partId = part['partId'];
                        final qty = part['quantity'] as int;
                        final category = part['category'];
                        final location = part['location'];
                        return Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Color(0xFFF1F4F8),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Color(0xFF021036),
                              width: 1.5,
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Icon(
                                      Icons.inventory_2_outlined,
                                      color:Color(0xFF780C28),
                                      size: 24,
                                    ),
                                    SizedBox(width:8),
                                    Text(
                                      'Spare Part Info',
                                      style:GoogleFonts.urbanist(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                Padding(
                                  padding:
                                  EdgeInsetsDirectional.fromSTEB(0, 12, 0, 0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(height:8),
                                      Row(
                                        mainAxisSize: MainAxisSize.max,
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Code:',
                                            style: GoogleFonts.urbanist(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 0.0,
                                              color: Color(0xFF57636C),
                                            ),

                                          ),
                                          Text(partId, style: GoogleFonts.urbanist(
                                              fontSize: 20,
                                              color: Color(0xFF57636C),
                                            )
                                          ),
                                        ],
                                      ),
                                      SizedBox(height:8),
                                      Row(
                                        mainAxisSize: MainAxisSize.max,
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              'Current Stock:',
                                              style: GoogleFonts.urbanist(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w500,
                                                letterSpacing: 0.0,
                                                color: Color(0xFF57636C),
                                              ),
                                            ),
                                          ),
                                          if (qty == 0)
                                            Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                color: Colors.red[100],
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child:  Text('Out of Stock: $qty units',
                                                  style: TextStyle(color: Colors.red, fontSize: 12)),
                                            ),
                                          if (qty > 0 && qty < 10)
                                            Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                color: Colors.orange[100],
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child:  Text('⚠ Low Stock: $qty units',
                                                  style:
                                                  TextStyle(color: Colors.orangeAccent, fontSize: 12)),
                                            ),
                                          Text('$qty units',
                                              style: GoogleFonts.urbanist(
                                                  fontSize: 20, color: Color(0xFF57636C))),
                                          SizedBox(width:4),
                                        ],
                                      ),
                                      SizedBox(height:8),
                                      Row(
                                        mainAxisSize: MainAxisSize.max,
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Location:',
                                            style: GoogleFonts.urbanist(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 0.0,
                                              color: Color(0xFF57636C),
                                            ),
                                          ),
                                          Text(
                                            //TODO need to add field "location" decide important or not
                                            'Warehouse A',
                                            style: GoogleFonts.urbanist(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 0.0,
                                              color: Color(0xFF57636C),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height:8),
                                      Row(
                                        mainAxisSize: MainAxisSize.max,
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Category:',
                                            style: GoogleFonts.urbanist(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w500,
                                              letterSpacing: 0.0,
                                              color: Color(0xFF57636C),
                                            ),
                                          ),
                                          Text(category, style: GoogleFonts.urbanist(fontSize: 20,color: Color(0xFF57636C))),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                    ),
                    SizedBox(height:16),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color:Color(0xFFF1F4F8),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Color(0xFF021036),
                          width: 1.5,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  mainAxisSize: MainAxisSize.max,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Icon(
                                          Icons.add_circle_outline,
                                          color: Color(0xFF780C28),
                                          size: 20,
                                        ),
                                        SizedBox(width:8),
                                        Text(
                                          'Restock Quantity',
                                          style: GoogleFonts.urbanist(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.0,
                                            color: Color(0xFF57636C),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          0, 8, 0, 0),
                                      child: TextFormField(
                                        controller: qtyController,
                                        autofocus: false,
                                        obscureText: false,
                                        decoration: InputDecoration(
                                          hintText: 'Enter quantity',
                                          hintStyle: GoogleFonts.urbanist(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w500,
                                            letterSpacing: 0.0,
                                            color: Color(0xFF57636C),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color:Color(0xFFE0E3E7),
                                              width: 1,
                                            ),
                                            borderRadius:
                                            BorderRadius.circular(8),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color:Color(0xFF4B39EF),
                                              width: 1,
                                            ),
                                            borderRadius:
                                            BorderRadius.circular(8),
                                          ),
                                          errorBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Color(0x00000000),
                                              width: 1,
                                            ),
                                            borderRadius:
                                            BorderRadius.circular(8),
                                          ),
                                          focusedErrorBorder:
                                          OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Color(0x00000000),
                                              width: 1,
                                            ),
                                            borderRadius:
                                            BorderRadius.circular(8),
                                          ),
                                          filled: true,
                                          fillColor:Colors.white,
                                          contentPadding:
                                          EdgeInsetsDirectional.fromSTEB(
                                              16, 12, 16, 12),
                                        ),
                                        style: GoogleFonts.urbanist(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF57636C),
                                        ),
                                        keyboardType: TextInputType.number,
                                        inputFormatters: [
                                          FilteringTextInputFormatter.digitsOnly,
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height:16),
                                Column(
                                  mainAxisSize: MainAxisSize.max,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Icon(
                                          Icons.business_outlined,
                                          color: Color(0xFF780C28),
                                          size: 20,
                                        ),
                                        SizedBox(width:8),
                                        Text(
                                          'Supplier',
                                          style: GoogleFonts.urbanist(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.0,
                                            color: Color(0xFF57636C),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          0, 8, 0, 0),
                                      child: DropdownButtonFormField<String>(
                                        value: _selected,
                                        items: _options
                                            .map((o) => DropdownMenuItem(
                                          value: o,
                                          child: Text(
                                            o,
                                            style: GoogleFonts.urbanist( // or GoogleFonts.notoSans
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ))
                                            .toList(),
                                        onChanged: (val) => setState(() => _selected = val),
                                        icon: Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6) ??
                                              const Color(0xFF57636C), // secondaryText-ish
                                          size: 24,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: 'Select supplier',
                                          hintStyle: GoogleFonts.urbanist(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: const Color(0xFF57636C),
                                          ),
                                          filled: true,
                                          fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.2)
                                          // or const Color(0xFFF1F4F8) to match FlutterFlow secondaryBackground
                                          ,
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(8),
                                            borderSide: BorderSide(
                                              color: const Color(0xFFE0E3E7), // alternate
                                              width: 1,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(8),
                                            borderSide: BorderSide(
                                              color: const Color(0xFFE0E3E7),
                                              width: 1,
                                            ),
                                          ),
                                        ),
                                        style: GoogleFonts.urbanist(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: Theme.of(context).textTheme.bodyMedium?.color ?? const Color(0xFF101518),
                                        ),
                                        dropdownColor: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height:16),
                                Column(
                                  mainAxisSize: MainAxisSize.max,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Icon(
                                          Icons.calendar_today_outlined,
                                          color: Color(0xFF780C28),
                                          size: 20,
                                        ),
                                        SizedBox(width:8),
                                        Text(
                                          'Expected Delivery',
                                          style: GoogleFonts.urbanist(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w500,
                                            letterSpacing: 0.0,
                                            color: Color(0xFF57636C),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          0, 8, 0, 0),
                                      child: Container(
                                        width: double.infinity,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                          BorderRadius.circular(8),
                                          border: Border.all(
                                            color: Color(0xFFE0E3E7),
                                            width: 1,
                                          ),
                                        ),
                                        child: Padding(
                                          padding:
                                          EdgeInsetsDirectional.fromSTEB(
                                              16, 0, 16, 0),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.max,
                                            mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                '2025-08-02',
                                                style:
                                                GoogleFonts.urbanist(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w500,
                                                  letterSpacing: 0.0,
                                                  color: Color(0xFF57636C),
                                                ),
                                              ),
                                              Icon(
                                                Icons.date_range_outlined,
                                                color:Color(0xFF57636C),
                                                size: 20,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height:16),
                                Column(
                                  mainAxisSize: MainAxisSize.max,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Icon(
                                          Icons.location_on_outlined,
                                          color: Color(0xFF780C28),
                                          size: 20,
                                        ),
                                        SizedBox(width: 8,),
                                        Text(
                                          'Delivery Location',
                                          style: GoogleFonts.urbanist(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.0,
                                            color: Color(0xFF57636C),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          0, 8, 0, 0),
                                      child: DropdownButtonFormField<String>(
                                        value: _selectedWarehouse,
                                        items: _optionsWarehouse
                                            .map((o) => DropdownMenuItem(
                                          value: o,
                                          child: Text(
                                            o,
                                            style: GoogleFonts.urbanist(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(0xFF101518), // body text color
                                            ),
                                          ),
                                        ))
                                            .toList(),
                                        onChanged: (val) => setState(() => _selectedWarehouse = val),
                                        icon: const Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          color: Color(0xFF57636C), // secondaryText
                                          size: 24,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: 'Select location',
                                          hintStyle: GoogleFonts.urbanist(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: const Color(0xFF57636C), // secondaryText
                                          ),
                                          filled: true,
                                          fillColor: const Color(0xFFF1F4F8), // secondaryBackground
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(8),
                                            borderSide: const BorderSide(
                                              color: Color(0xFFE0E3E7), // alternate
                                              width: 1,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(8),
                                            borderSide: const BorderSide(
                                              color: Color(0xFFE0E3E7),
                                              width: 1,
                                            ),
                                          ),
                                        ),
                                        dropdownColor: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height:16),
                                Column(
                                  mainAxisSize: MainAxisSize.max,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Icon(
                                          Icons.chat_bubble_outline,
                                          color: Color(0xFF780C28),
                                          size: 20,
                                        ),
                                        SizedBox(width:8),
                                        Text(
                                          'Notes (optional)',
                                          style: GoogleFonts.urbanist(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.0,
                                            color: Color(0xFF57636C),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                          0, 8, 0, 0),
                                      child: TextFormField(
                                        // controller: _model.textController2,
                                        // focusNode: _model.textFieldFocusNode2,
                                        autofocus: false,
                                        obscureText: false,
                                        decoration: InputDecoration(
                                          hintText:
                                          'Add any additional notes...',
                                          hintStyle: GoogleFonts.urbanist(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.0,
                                            color: Color(0xFF57636C),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color:Color(0xFFE0E3E7),
                                              width: 1,
                                            ),
                                            borderRadius:
                                            BorderRadius.circular(8),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color:Color(0xFF4B39EF),
                                              width: 1,
                                            ),
                                            borderRadius:
                                            BorderRadius.circular(8),
                                          ),
                                          errorBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Color(0x00000000),
                                              width: 1,
                                            ),
                                            borderRadius:
                                            BorderRadius.circular(8),
                                          ),
                                          focusedErrorBorder:
                                          OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Color(0x00000000),
                                              width: 1,
                                            ),
                                            borderRadius:
                                            BorderRadius.circular(8),
                                          ),
                                          filled: true,
                                          fillColor:Colors.white,
                                          contentPadding:
                                          EdgeInsetsDirectional.fromSTEB(
                                              16, 12, 16, 12),
                                        ),
                                        style: GoogleFonts.urbanist(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: 0.0,
                                          color: Color(0xFF57636C),
                                        ),
                                        maxLines: 3,
                                        minLines: 3,
                                        keyboardType: TextInputType.multiline,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 16,),
                    Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: () {_confirmRestock();},
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            backgroundColor: const Color(0xFF2CA212),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(
                                color: Colors.transparent,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Text(
                            'Confirm Restock',
                            style: GoogleFonts.urbanist(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height:24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
