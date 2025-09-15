import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'add_vehicle.dart';
import 'vehicle_detail.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../Controller/vehicle_controller.dart';
import '../cms/add_customer.dart';



class VehicleListWidget extends StatefulWidget {
  const VehicleListWidget({super.key});

  static String routeName = 'vehicle_list';
  static String routePath = '/vehicleList';

  @override
  State<VehicleListWidget> createState() => _VehicleListWidgetState();
}

class _VehicleListWidgetState extends State<VehicleListWidget> {
  final vehicleService = VehicleService();
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  String _search = '';
  @override
  void initState() {
    super.initState();
    // _model = createModel(context, () => VehicleListModel());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
        backgroundColor: Color(0xFFF8F8F8),
        appBar: AppBar(
          backgroundColor: Color(0xFF021036),
          automaticallyImplyLeading: false,
          title: Text(
            'Vehicle List',
            style: GoogleFonts.interTight(
              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                letterSpacing: 0.0,
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          actions: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
              child: IconButton(
                iconSize: 48,
                icon: Icon(Icons.add_rounded, color: Colors.white, size: 24),
                onPressed: () async {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const VMAddVehicleWidget(),
                    ),
                  );
                },
              ),
            ),
          ],
          centerTitle: true,
          elevation: 2,
        ),
        body: SafeArea(
          top: true,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                SizedBox(height: 12),
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _searchController,
                          autofocus: false,
                          textInputAction: TextInputAction.search,
                          obscureText: false,
                          onChanged: (val)=>setState(()=>_search = val.trim()),

                          decoration: InputDecoration(
                            hintText: 'Search vehicles...',
                            hintStyle: GoogleFonts.notoSans(
                              textStyle: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    letterSpacing: 0.0,
                                    color: Colors.black,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0xFF08415A),
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.blue,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0x00000000),
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0x00000000),
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: Color(0xFF57636C),
                              size:  20,
                            ),
                          ),
                          style: GoogleFonts.notoSans(
                            textStyle: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  letterSpacing: 0.0,
                                  color: Colors.black,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          cursorColor: Colors.black,
                        ),
                      ),
                      IconButton(
                        iconSize: 48,
                        color: Colors.white,
                        icon: Icon(
                          Icons.tune_rounded,
                          color: Colors.black,
                          size: 24,
                        ),
                        onPressed: () async {


                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                    child: ListView(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      scrollDirection: Axis.vertical,
                      children: [
                        InkWell(
                          splashColor: Colors.transparent,
                          focusColor: Colors.transparent,
                          hoverColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          child: Material(
                            color: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),

                                child: StreamBuilder<List<Map<String, dynamic>>>(
                                  stream: vehicleService.streamVehiclesWithCustomer(),
                                  builder: (context, snapshot) {
                                    if (!snapshot.hasData) {
                                      return Center(
                                        child: CircularProgressIndicator(),
                                      );
                                    }
                                    final all = snapshot.data!;
                                    final term = _search.toLowerCase();

                                    bool matches(String? s) =>
                                        (s ?? '').toLowerCase().contains(term);

                                    final list = term.isEmpty
                                        ? all
                                        : all.where((row) {
                                      final vehicle = (row['vehicle'] ?? {}) as Map<String, dynamic>;
                                      final cus = (row['customer'] ?? {}) as Map<String, dynamic>;

                                      return matches(vehicle['plateNumber']?.toString()) ||
                                          matches(vehicle['model']?.toString()) ||
                                          matches(vehicle['brand']?.toString()) ||
                                          matches(vehicle['vin']?.toString()) ||
                                          matches(cus['name']?.toString());
                                    }).toList();

                                    if (list.isEmpty) {
                                      return const Center(child: Text('No results for your search.'));
                                    }
                                    return ListView.builder(
                                      shrinkWrap: true,
                                      physics: NeverScrollableScrollPhysics(),
                                      itemCount: list.length,
                                      itemBuilder: (context, index) {
                                        final row = list[index];
                                        final vehicle = (row['vehicle'] ?? {}) as Map<String, dynamic>;
                                        final customer = (row['customer'] ?? {}) as Map<String, dynamic>;
                                        final docId = row['vehicleId'] as String;
                                        final base64Image = vehicle['photoBase64'];
                                        final plateNumber = vehicle['plateNumber'] ?? 'N/A';
                                        final model = vehicle['model'] ?? 'N/A';
                                        Uint8List? bytes;
                                        if (base64Image != null && base64Image.isNotEmpty) {
                                          try {
                                            bytes = base64Decode(base64Image);
                                          } catch (e) {
                                            debugPrint(
                                              "Error decoding base64: $e");
                                          }
                                        }
                                        return Container(
                                          width: double.infinity,
                                          margin: EdgeInsets.symmetric(vertical: 8),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: Color(0xFF233d4a),
                                              width: 1.5,
                                            ),
                                          ),
                                          child: InkWell(
                                            splashColor: Colors.transparent,
                                            focusColor: Colors.transparent,
                                            hoverColor: Colors.transparent,
                                            highlightColor: Colors.transparent,
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => VMVehicleDetailWidget(docId: docId),
                                                ),
                                              );
                                            },
                                            child: Padding(
                                              padding: EdgeInsets.all(16),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.max,
                                                children: [

                                                  if (bytes != null)
                                                    ClipRRect(
                                                      borderRadius: BorderRadius.circular(8),
                                                      child: Image.memory(
                                                        bytes,
                                                        width: 80,
                                                        height: 60,
                                                        fit: BoxFit.cover,
                                                      ),
                                                    )
                                                  else
                                                    const Icon(Icons.directions_car, size: 40, color: Colors.grey),


                                                  SizedBox(width: 20),
                                                  Expanded(
                                                    child: Column(
                                                      mainAxisSize: MainAxisSize.max,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment.start,
                                                      children: [
                                                        SizedBox(height: 4),
                                                        Text(
                                                          plateNumber,
                                                          style: GoogleFonts.notoSans(
                                                            textStyle: Theme.of(context)
                                                                .textTheme
                                                                .headlineMedium
                                                                ?.copyWith(
                                                                  letterSpacing: 0.0,
                                                                  color: Colors.black,
                                                                  fontSize: 18,
                                                                  fontWeight:
                                                                      FontWeight.w800,
                                                                ),
                                                          ),
                                                        ),
                                                        SizedBox(height: 4),
                                                        Row(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          children: [
                                                            Icon(
                                                              Icons
                                                                  .confirmation_number_outlined,
                                                              color: Color(0xFF57636C),
                                                              size: 18,
                                                            ),
                                                            SizedBox(width: 8),
                                                            Text(
                                                              model,
                                                              style: GoogleFonts.notoSans(
                                                                textStyle:
                                                                    Theme.of(context)
                                                                        .textTheme
                                                                        .headlineMedium
                                                                        ?.copyWith(
                                                                          letterSpacing:
                                                                              0.0,
                                                                          color: Color(
                                                                            0xFF57636c,
                                                                          ),
                                                                          fontSize: 16,
                                                                          fontWeight:
                                                                              FontWeight
                                                                                  .w600,
                                                                        ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        SizedBox(height: 6),
                                                        Row(
                                                          mainAxisSize:
                                                              MainAxisSize.max,
                                                          children: [
                                                            Icon(
                                                              Icons.person_outline,
                                                              color: Color(0xFF57636C),
                                                              size: 18,
                                                            ),
                                                            SizedBox(width: 8),

                                                            Text(
                                                              "${customer['name']}",
                                                              style: GoogleFonts.notoSans(
                                                                textStyle:
                                                                    Theme.of(context)
                                                                        .textTheme
                                                                        .headlineMedium
                                                                        ?.copyWith(
                                                                          letterSpacing:
                                                                              0.0,
                                                                          color: Color(
                                                                            0xFF57636c,
                                                                          ),
                                                                          fontSize: 16,
                                                                          fontWeight:
                                                                              FontWeight
                                                                                  .w600,
                                                                        ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(width: 4),
                                                  Icon(
                                                    Icons.chevron_right_rounded,
                                                    color: Color(0xFF57636C),
                                                    size: 20,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                            ),


                      ],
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
