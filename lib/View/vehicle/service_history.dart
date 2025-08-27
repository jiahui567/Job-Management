import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';


class VMServiceHistoryWidget extends StatefulWidget {
  const VMServiceHistoryWidget({super.key});

  static String routeName = 'VM_serviceHistory';
  static String routePath = 'vMServiceHistory';

  @override
  State<VMServiceHistoryWidget> createState() => _VMServiceHistoryWidgetState();
}

class _VMServiceHistoryWidgetState extends State<VMServiceHistoryWidget> {
  // late VMServiceHistoryModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    // _model = createModel(context, () => VMServiceHistoryModel());
  }

  @override
  void dispose() {
    // _model.dispose();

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
        backgroundColor: Color(0xFFEFECEC),
        appBar: AppBar(
          backgroundColor: Color(0xFF021036),
          automaticallyImplyLeading: false,
          leading: IconButton(
            iconSize: 60,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFFFAF6F4),
              size: 30,
            ),
            onPressed: () async {
              Navigator.pop(context);
            },
          ),
          title: Text(
            'Service History',
            style: GoogleFonts.urbanist(
              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                letterSpacing: 0.0,
                color: Color(0xFFfaf6f4),
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          actions: [],
          centerTitle: false,
          elevation: 2,
        ),
        body: SafeArea(
          top: true,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height:16),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color:Colors.white,
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 8,
                                color: Color(0x1A000000),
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
                            padding: EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.max,
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding:
                                            EdgeInsetsDirectional.fromSTEB(0, 0, 0, 8),
                                            child: Text(
                                              'ABC 1234',
                                              style: GoogleFonts.urbanist(
                                                textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                  letterSpacing: 0.0,
                                                  color: Colors.black,
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding:
                                            EdgeInsetsDirectional.fromSTEB(0, 0, 0, 4),
                                            child: Text(
                                              'VIN: 123456789',
                                              style: GoogleFonts.urbanist(
                                                textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                  letterSpacing: 0.0,
                                                  color: Color(0xFF57636C),
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding:
                                            EdgeInsetsDirectional.fromSTEB(0, 0, 0, 4),
                                            child: Text(
                                              'Mileage: 45,230 miles',
                                              style: GoogleFonts.urbanist(
                                                textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                  letterSpacing: 0.0,
                                                  color: Color(0xFF57636C),
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Text(
                                            '2023 Toyota Camry',
                                            style: GoogleFonts.urbanist(
                                              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                letterSpacing: 0.0,
                                                color: Color(0xFF57636C),
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      width: 120,
                                      height: 100,
                                      decoration: BoxDecoration(
                                        color: Color(0xFFE0E3E7),
                                        image: DecorationImage(
                                          fit: BoxFit.cover,
                                          image: Image.network(
                                            'https://images.unsplash.com/photo-1731258941270-532fff19652d?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w0NTYyMDF8MHwxfHJhbmRvbXx8fHx8fHx8fDE3NTMxOTc2NDl8&ixlib=rb-4.1.0&q=80&w=1080',
                                          ).image,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ],
                                ),
                                Padding(
                                  padding: EdgeInsetsDirectional.fromSTEB(0, 10, 0, 0),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Align(
                                        alignment: AlignmentDirectional(0, 0),
                                        child: Text(
                                          'Last Service: Dec 15, 2023',
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Color(0xFF57636C),
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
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
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(20, 16, 0, 16),
                        child: Text(
                          'Service History',
                          style: GoogleFonts.urbanist(
                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              letterSpacing: 0.0,
                              color: Colors.black,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                        child: ListView(
                          padding: EdgeInsets.zero,
                          primary: false,
                          shrinkWrap: true,
                          scrollDirection: Axis.vertical,
                          children: [
                            Padding(
                              padding:
                              EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                              child: InkWell(
                                splashColor: Colors.transparent,
                                focusColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () async {
                                  // context.pushNamed(VMServiceRecordWidget.routeName);
                                },
                                child: Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Color(0xFFFAF6F4),
                                    boxShadow: [
                                      BoxShadow(
                                        blurRadius: 4,
                                        color: Color(0x0D000000),
                                        offset: Offset(0.0, 1,),
                                      )
                                    ],
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Color(0xFF35252F),
                                    ),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.max,
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            children: [
                                              Padding(
                                                padding: EdgeInsetsDirectional
                                                    .fromSTEB(0, 0, 0, 4),
                                                child: Text(
                                                  'Oil Change & Filter Replacement',
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                      letterSpacing: 0.0,
                                                      color: Colors.black,
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsetsDirectional
                                                    .fromSTEB(0, 0, 0, 4),
                                                child: Text(
                                                  'December 15, 2023',
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                      letterSpacing: 0.0,
                                                      color: Color(0xFF57636C),
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Row(
                                                mainAxisSize: MainAxisSize.max,
                                                children: [
                                                  Row(
                                                    mainAxisSize:
                                                    MainAxisSize.max,
                                                    children: [
                                                      SizedBox(width:4),
                                                      Icon(
                                                        Icons.location_on,
                                                        color:Color(0xFF4B39EF),
                                                        size: 16,
                                                      ),
                                                      SizedBox(width:4),
                                                      Text(
                                                        'AutoCare Plus',
                                                        style: GoogleFonts.urbanist(
                                                          textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                            letterSpacing: 0.0,
                                                            color: Color(0xFF57636C),
                                                            fontSize: 14,
                                                            fontWeight: FontWeight.w700,
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(width:4),
                                                    ],
                                                  ),
                                                  Row(
                                                    mainAxisSize:
                                                    MainAxisSize.max,
                                                    children: [
                                                      SizedBox(width:4),
                                                      Icon(
                                                        Icons.attach_money,
                                                        color:Color(0xFF04A24C),
                                                        size: 16,
                                                      ),
                                                      SizedBox(width:4),
                                                      Text(
                                                        'RM 89.99',
                                                        style: GoogleFonts.urbanist(
                                                          textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                            letterSpacing: 0.0,
                                                            color: Color(0xFF57636C),
                                                            fontSize: 14,
                                                            fontWeight: FontWeight.w700,
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(width:4),
                                                    ],
                                                  ),
                                                  SizedBox(width:16),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        Icon(
                                          Icons.chevron_right_rounded,
                                          color: Color(0xFF57636C),
                                          size: 24,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height:10),
                            Padding(
                              padding:
                              EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Color(0xFFFAF6F4),
                                  boxShadow: [
                                    BoxShadow(
                                      blurRadius: 4,
                                      color: Color(0x0D000000),
                                      offset: Offset(
                                        0.0,
                                        1,
                                      ),
                                    )
                                  ],
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Color(0xFF35252F),
                                  ),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                    CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.max,
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(0, 0, 0, 4),
                                              child: Text(
                                                'Brake Pad Replacement',
                                                style: GoogleFonts.urbanist(
                                                  textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                    letterSpacing: 0.0,
                                                    color: Colors.black,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding: EdgeInsetsDirectional
                                                  .fromSTEB(0, 0, 0, 4),
                                              child: Text(
                                                'November 8, 2023',
                                                style: GoogleFonts.urbanist(
                                                  textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                    letterSpacing: 0.0,
                                                    color: Color(0xFF57636C),
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Row(
                                              mainAxisSize: MainAxisSize.max,
                                              children: [
                                                Row(
                                                  mainAxisSize:
                                                  MainAxisSize.max,
                                                  children: [
                                                    SizedBox(width:4),
                                                    Icon(
                                                      Icons.location_on,
                                                      color:Color(0xFF4B39EF),
                                                      size: 16,
                                                    ),
                                                    SizedBox(width:4),
                                                    Text(
                                                      'Precision Auto',
                                                      style: GoogleFonts.urbanist(
                                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Color(0xFF57636C),
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width:4),
                                                  ],
                                                ),
                                                Row(
                                                  mainAxisSize:
                                                  MainAxisSize.max,
                                                  children: [
                                                    SizedBox(width:4),
                                                    Icon(
                                                      Icons.attach_money,
                                                      color:Color(0xFF04A24C),
                                                      size: 16,
                                                    ),
                                                    SizedBox(width:4),
                                                    Text(
                                                      'RM 245.50',
                                                      style: GoogleFonts.urbanist(
                                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Color(0xFF57636C),
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.w700,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width:4),
                                                  ],
                                                ),
                                                SizedBox(width:16),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        color: Color(0xFF57636C),
                                        size: 24,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height:12),
                          ],
                        ),
                      ),
                      SizedBox(height:12),
                    ],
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
