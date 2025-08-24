import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'View/add_vehicle.dart';
import 'View/vehicle_detail.dart';
import 'package:firebase_core/firebase_core.dart';
import 'Controller/vehicle_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vehicle List',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const VehicleListWidget(),
      debugShowCheckedModeBanner: false,
    );
  }
}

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

  @override
  void initState() {
    super.initState();
    // _model = createModel(context, () => VehicleListModel());
  }

  @override
  void dispose() {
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
                  //   context.pushNamed(AddVehicleWidget.routeName);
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
                          // controller: _model.textController,
                          // focusNode: _model.textFieldFocusNode,
                          autofocus: false,
                          textInputAction: TextInputAction.search,
                          obscureText: false,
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
                                color: Color(0xFFE08415A),
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.blue,
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0x00000000),
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0x00000000),
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: Color(0xFF57636C),
                              size: 20,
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
                          // validator: _model.textControllerValidator.asValidator(context),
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
                        onPressed: () {
                          print('IconButton pressed ...');
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12),
                Padding(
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
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Color(0xFF233d4a),
                                width: 1,
                              ),
                            ),
                              child: StreamBuilder<QuerySnapshot>(
                                stream: vehicleService.getVehiclesStream(),
                                builder: (context, snapshot) {
                                  if (!snapshot.hasData) {
                                    return Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  }

                                  final vehicles = snapshot.data!.docs;
                                  for (var doc in vehicles) {
                                    print('Vehicle data: ${doc.data()}');
                                  }
                                  return ListView.builder(
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    itemCount: vehicles.length,
                                    itemBuilder: (context, index) {
                                      final vehicleData =
                                          vehicles[index].data()!
                                              as Map<String, dynamic>;

                                      final plateNumber = vehicleData['plateNumber'] ?? 'N/A';
                                      final model = vehicleData['model'] ?? 'N/A';
                                      final customerId = vehicleData['customerId'] ?? 'N/A';
                                      final imageUrl = vehicleData['imageUrl'] ?? 'https://via.placeholder.com/80x60';
                                      final docId = vehicles[index].id;
                                      return InkWell(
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
                                              ClipRRect(
                                                borderRadius: BorderRadius.circular(
                                                  8,
                                                ),
                                                child: Image.network(
                                                  'https://images.unsplash.com/photo-1491446559770-3fc03a481cdf?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w0NTYyMDF8MHwxfHJhbmRvbXx8fHx8fHx8fDE3NTMxOTE3NzR8&ixlib=rb-4.1.0&q=80&w=1080',
                                                  width: 80,
                                                  height: 60,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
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
                                                                  FontWeight.w600,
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
                                                          size: 16,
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
                                                                      fontSize: 14,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                    ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(height: 4),
                                                    Row(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      children: [
                                                        Icon(
                                                          Icons.person_outline,
                                                          color: Color(0xFF57636C),
                                                          size: 16,
                                                        ),
                                                        SizedBox(width: 8),

                                                        Text(
                                                          customerId,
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
                                                                      fontSize: 14,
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
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ),
                        ),

                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

    );
  }
}
