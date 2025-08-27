import 'dart:ui';
// import '/index.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'service_history.dart';
import 'service_record.dart';
import 'add_service.dart';
import '../../Controller/vehicle_controller.dart';

class VMVehicleDetailWidget extends StatefulWidget {
  final String docId;

  const VMVehicleDetailWidget({Key? key, required this.docId}) : super(key: key);

  @override
  State<VMVehicleDetailWidget> createState() => _VMVehicleDetailWidgetState();
}

class _VMVehicleDetailWidgetState extends State<VMVehicleDetailWidget> {

  final scaffoldKey = GlobalKey<ScaffoldState>();
  final vehicleService = VehicleService();
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> showEditOwnerDialog(
      BuildContext context, String customerId, Map<String, dynamic> customer) async {
    final phoneController = TextEditingController(text: customer['phone']);
    final emailController = TextEditingController(text: customer['email']);

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text("Edit Owner Contact"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: phoneController,
                decoration: InputDecoration(labelText: "Phone"),
                keyboardType: TextInputType.phone,
              ),
              TextField(
                controller: emailController,
                decoration: InputDecoration(labelText: "Email"),
                keyboardType: TextInputType.emailAddress,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection('customers')
                    .doc(customerId)
                    .update({
                  "phone": phoneController.text.trim(),
                  "email": emailController.text.trim(),
                });

                Navigator.pop(context);
                setState(() {

                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Owner info updated!")),
                );
              },
              child: Text("Save"),
            ),
          ],
        );
      },
    );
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
        backgroundColor: Color(0xFFefecec),
        appBar: AppBar(
          backgroundColor: Color(0xFF021036),
          automaticallyImplyLeading: false,
          leading:IconButton(
            iconSize:60,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFFfaf6f4),
              size: 30,
            ),
            onPressed: () async {
              Navigator.pop(context);
            },
          ),
          title: Text(
            'Vehicle Detail',
            style: GoogleFonts.urbanist(
              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                letterSpacing: 0.0,
                color: Color(0xFFfaf6f4),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          actions: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(0, 0, 20, 0),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(width:10),
                  // IconButton(
                  //   // borderRadius: 20,
                  //   iconSize: 40,
                  //   color: Color(0xFF2ca212),
                  //   icon: Icon(
                  //     Icons.edit,
                  //     color: Colors.white,
                  //     size: 24,
                  //   ),
                  //   onPressed: () {
                  //
                  //   },
                  // ),
                  SizedBox(width: 10,),
                  IconButton(
                    // borderRadius: 20,
                    iconSize: 40,
                    color: Color(0xFFb60000),
                    icon: Icon(
                      Icons.delete_forever,
                      color: Colors.white,
                      size: 24,
                    ),
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text('Confirm Delete'),
                          content: Text('Are you sure you want to delete this vehicle?'),
                          actions: [
                            TextButton(
                              child: Text('Cancel'),
                              onPressed: () => Navigator.pop(context, false),
                            ),
                            TextButton(
                              child: Text('Delete',style: TextStyle(color: Colors.red),),
                              onPressed: () {
                                vehicleService.deleteVehicle(widget.docId);
                                Navigator.pop(context, true);
                                },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
          centerTitle: false,
          elevation: 2,
        ),
        body: FutureBuilder<Map<String, dynamic>>(
            future: vehicleService.getVehicleDetail(widget.docId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData) {
                return const Center(child: Text("Vehicle not found"));
              }

              final vehicle = snapshot.data!['vehicle'];
              final customer = snapshot.data!['customer'];
            return SafeArea(
              top: true,
              child: Container(
                decoration: BoxDecoration(),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Padding(
                        padding: EdgeInsets.all(20),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 4,
                                color: Color(0x33000000),
                                offset: Offset(
                                  0,
                                  2,
                                ),
                              )
                            ],
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Color(0xFF021036),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(width:16),
            
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
            
                                    Container(
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        color: Color(0xFFE8F5E8),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Align(
                                        alignment: AlignmentDirectional(0, 0),
                                        child: Icon(
                                          Icons.directions_car,
                                          color: Colors.green,
                                          size: 40,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(width:16),
            
                                Center(
                                  child: Text(
                                      "${vehicle['plateNumber']}",
                                    textAlign: TextAlign.center,
                                    style:  GoogleFonts.urbanist(
                                      textStyle: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                        letterSpacing: 0.0,
                                        color: Colors.black,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width:16),
                                
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(20),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 8,
                                color: Color(0x1A4CAF50),
                                offset: Offset(
                                  0.0,
                                  2,
                                ),
                              )
                            ],
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Color(0xFF021036),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Vehicle Information',
                                  style: GoogleFonts.urbanist(
                                    textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                      letterSpacing: 0.0,
                                      color: Colors.black,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    SizedBox(height:16),
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Make',
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          "${vehicle['brand']}",
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Color(0xFF021036),
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height:16),
            
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: Color(0xFFE8F5E8),
                                    ),
                                    SizedBox(height:16),
            
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Model',
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          "${vehicle['model']}",
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height:16),
            
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: Color(0xFFE8F5E8),
                                    ),
                                    SizedBox(height:16),
            
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Year',
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          "${vehicle['year']}",
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height:16),
            
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: Color(0xFFE8F5E8),
                                    ),
                                    SizedBox(height:16),
            
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'VIN',
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          "${vehicle['vin']}",
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height:16),
            
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: Color(0xFFE8F5E8),
                                    ),
                                    SizedBox(height:16),
            
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'License Plate',
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          "${vehicle['plateNumber']}",
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height:16),
            
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: Color(0xFFE8F5E8),
                                    ),
                                    SizedBox(height:16),
            
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Mileage',
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          "${vehicle['mileage']}",
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height:16),
            
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: Color(0xFFE8F5E8),
                                    ),
                                    SizedBox(height:16),
            
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Color',
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          "${vehicle['color']}",
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height:16),
            
                                  ],
                                ),
                                SizedBox(height:20),
            
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(20),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 8,
                                color: Color(0x1A4CAF50),
                                offset: Offset(
                                  0.0,
                                  2,
                                ),
                              )
                            ],
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Color(0xFF021036),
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
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Service History',
                                      style: GoogleFonts.urbanist(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Colors.black,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    ElevatedButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (context) => const VMServiceHistoryWidget()),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        backgroundColor: const Color(0xFF00C853), // Replace with your vibrantGreen color
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          side: BorderSide(color: Colors.transparent),
                                        ),
                                      ),
                                      child: Text(
                                        'View All',
                                        style: GoogleFonts.urbanist( // Replace with your desired font
                                          color: const Color(0xFFFFF8E1), // Replace with your floralWhite color
                                          fontSize: 12, // match with bodySmall
                                          letterSpacing: 0.0,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
            
                                  ],
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.all(16),
                                      child: InkWell(
                                        splashColor: Colors.transparent,
                                        focusColor: Colors.transparent,
                                        hoverColor: Colors.transparent,
                                        highlightColor: Colors.transparent,
            
                                        onTap: () async {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(builder: (context) => const VMServiceRecordWidget()),
                                          );
                                        },
                                        child: Container(
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            color:Color(0xFFefecec),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Padding(
                                            padding: EdgeInsets.all(16),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.max,
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                SizedBox(height:8),
            
                                                Row(
                                                  mainAxisSize: MainAxisSize.max,
                                                  mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                                  children: [
                                                    Text(
                                                      'Oil Change Service',
                                                      style: GoogleFonts.urbanist(
                                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Colors.black,
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                    Text(
                                                      'Dec 15, 2023',
                                                      style: GoogleFonts.urbanist(
                                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Colors.black,
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(height:8),
            
                                                Text(
                                                  'Mileage: 14,850 miles',
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                      letterSpacing: 0.0,
                                                      color: Colors.black,
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(height:8),
            
                                                Text(
                                                  'Next service due at 18,000 miles',
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                      letterSpacing: 0.0,
                                                      color: Colors.black,
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.all(16),
                                      child: Container(
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: Color(0xFFefecec),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.max,
                                          children: [
                                            Padding(
                                              padding: EdgeInsets.all(16),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                                children: [
                                                  SizedBox(height:8),
            
                                                  Row(
                                                    mainAxisSize: MainAxisSize.max,
                                                    mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                    children: [
                                                      Text(
                                                        'Tire Rotation',
                                                        style: GoogleFonts.urbanist(
                                                          textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                            letterSpacing: 0.0,
                                                            color: Colors.black,
                                                            fontSize: 14,
                                                            fontWeight: FontWeight.w600,
                                                          ),
                                                        ),
                                                      ),
                                                      Text(
                                                        'Nov 8, 2023',
                                                        style: GoogleFonts.urbanist(
                                                          textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                            letterSpacing: 0.0,
                                                            color: Colors.black,
                                                            fontSize: 14,
                                                            fontWeight: FontWeight.w600,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height:8),
            
                                                  Text(
                                                    'Mileage: 13,200 miles',
                                                    style: GoogleFonts.urbanist(
                                                      textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                        letterSpacing: 0.0,
                                                        color: Colors.black,
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(height:8),
                                                  Text(
                                                    'All tires rotated and balanced',
                                                    style: GoogleFonts.urbanist(
                                                      textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                        letterSpacing: 0.0,
                                                        color: Colors.black,
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.w600,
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
                                    Padding(
                                      padding: EdgeInsets.all(16),
                                      child: Container(
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: Color(0xFFefecec),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Padding(
                                          padding: EdgeInsets.all(16),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.max,
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            children: [
                                              SizedBox(height:8),
            
                                              Row(
                                                mainAxisSize: MainAxisSize.max,
                                                mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(
                                                    'Annual Inspection',
                                                    style: GoogleFonts.urbanist(
                                                      textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                        letterSpacing: 0.0,
                                                        color: Colors.black,
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                    'Sep 22, 2023',
                                                    style: GoogleFonts.urbanist(
                                                      textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                        letterSpacing: 0.0,
                                                        color: Colors.black,
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height:8),
            
                                              Text(
                                                'Mileage: 11,450 miles',
                                                style: GoogleFonts.urbanist(
                                                  textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                    letterSpacing: 0.0,
                                                    color: Colors.black,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(height:8),
            
                                              Text(
                                                'Passed all safety inspections',
                                                style: GoogleFonts.urbanist(
                                                  textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                    letterSpacing: 0.0,
                                                    color: Colors.black,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(height:8),
            
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height:20),
            
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(20),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 4,
                                color: Color(0x33000000),
                                offset: Offset(
                                  0,
                                  2,
                                ),
                              )
                            ],
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Color(0xFF021036),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children:[
                                    Text(
                                      'Owner Information',
                                      style: GoogleFonts.urbanist(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Colors.black,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(Icons.edit, color: Colors.blue),
                                      onPressed: () {
                                        showEditOwnerDialog(context, vehicle['customerId'], customer);
                                      },
                                    ),
                                  ]
                                ),
                                SizedBox(height:10),
                                Column(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Owner Name',
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          "${customer['name']}",
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height:6),
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: Color(0xFFE8F5E8),
                                    ),
                                    SizedBox(height:6),
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Phone',
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          "${customer['phone']}",
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height:6),
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: Color(0xFFE8F5E8),
                                    ),
                                    SizedBox(height:6),
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Email',
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          "${customer['email']}",
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height:6),
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: Color(0xFFE8F5E8),
                                    ),
                                    SizedBox(height:6),
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Registration Date',
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          (vehicle['createdAt'] as Timestamp).toDate().toString().split(' ')[0],
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8,)
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height:8),
                      ElevatedButton(
                        onPressed: () async {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => VMAddServiceWidget(vehicleId:widget.docId ,)),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 32), // height: 32
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          backgroundColor: const Color(0xFF2CA212), // Green color
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(
                          '+ Schedule Service',
                          style: GoogleFonts.urbanist(
                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              letterSpacing: 0.0,
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
            
                    ],
                  ),
                ),
              ),
            );
          }
        ),
      ),
    );
  }
}
