import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../Model/jobs_model.dart';
import 'colouring.dart';

class WSJobDetailsWidget extends StatefulWidget {
  final Jobs job;

  const WSJobDetailsWidget({super.key, required this.job});

  @override
  State<WSJobDetailsWidget> createState() => _WSJobDetailsWidgetState();
}

class _WSJobDetailsWidgetState extends State<WSJobDetailsWidget> {
  final TextEditingController _vehicleModelController = TextEditingController(
    text: 'Honda Civic',
  );
  final TextEditingController _carPlateController = TextEditingController(
    text: 'XYZ5678',
  );
  final TextEditingController _reportedDateController = TextEditingController(
    text: '25 July 2025',
  );
  final TextEditingController _reportedTimeController = TextEditingController(
    text: '9:00 AM',
  );
  final TextEditingController _vehicleIssueController = TextEditingController(
    text: 'Engine Oil required exchange',
  );
  final TextEditingController _commentsController = TextEditingController(
    text:
        'The engine will be always overheat, please help to do further investigation too.',
  );

  @override
  void dispose() {
    _vehicleModelController.dispose();
    _carPlateController.dispose();
    _reportedDateController.dispose();
    _reportedTimeController.dispose();
    _vehicleIssueController.dispose();
    _commentsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors["Ghost"],
      appBar: AppBar(
        backgroundColor: colors["RichDimmBlue"],
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: colors["FloralWhite"],
            size: 24,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Job\'s Details',
          style: GoogleFonts.urbanist(
            color: colors["FloralWhite"],
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
        elevation: 0,
      ),
      body: SafeArea(
        child: Container(
          color: colors["Ghost"],
          child: Padding(
            padding: EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Vehicle Information Section
                  _buildSection(
                    children: [
                      Text(
                        'Registered Vehicle Model',
                        style: GoogleFonts.urbanist(
                          color: colors["CharcoalNavy"],
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      TextFormField(
                        controller: _vehicleModelController,
                        readOnly: true,
                        decoration: InputDecoration(
                          hintText: 'Honda Civic',
                          filled: true,
                          fillColor: colors["CulturedWhite2"],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: colors["GrayBlue"]!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: colors["GrayBlue"]!),
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Car Plate',
                        style: GoogleFonts.urbanist(
                          color: colors["CharcoalNavy"],
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      TextFormField(
                        controller: _carPlateController,
                        readOnly: true,
                        decoration: InputDecoration(
                          hintText: 'XYZ5678',
                          filled: true,
                          fillColor: colors["CulturedWhite2"],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: colors["GrayBlue"]!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: colors["GrayBlue"]!),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  // Reported Date and Time Section
                  _buildSection(
                    children: [
                      Text(
                        'Reported Date',
                        style: GoogleFonts.urbanist(
                          color: colors["CharcoalNavy"],
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      TextFormField(
                        controller: _reportedDateController,
                        readOnly: true,
                        decoration: InputDecoration(
                          hintText: '25 July 2025',
                          filled: true,
                          fillColor: colors["CulturedWhite2"],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: colors["GrayBlue"]!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: colors["GrayBlue"]!),
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Reported Time',
                        style: GoogleFonts.urbanist(
                          color: colors["CharcoalNavy"],
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      TextFormField(
                        controller: _reportedTimeController,
                        readOnly: true,
                        decoration: InputDecoration(
                          hintText: '9:00 AM',
                          filled: true,
                          fillColor: colors["CulturedWhite2"],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: colors["GrayBlue"]!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: colors["GrayBlue"]!),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  // Vehicle Issue Section
                  _buildSection(
                    children: [
                      Text(
                        'Vehicle Issue',
                        style: GoogleFonts.urbanist(
                          color: colors["CharcoalNavy"],
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      TextFormField(
                        controller: _vehicleIssueController,
                        readOnly: true,
                        decoration: InputDecoration(
                          hintText: 'Engine Oil required exchange',
                          filled: true,
                          fillColor: colors["CulturedWhite2"],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: colors["GrayBlue"]!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: colors["GrayBlue"]!),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  // Comments Section
                  _buildSection(
                    children: [
                      Text(
                        'Comments',
                        style: GoogleFonts.urbanist(
                          color: colors["CharcoalNavy"],
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      TextFormField(
                        controller: _commentsController,
                        readOnly: true,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText:
                              'The engine will be always overheat, please help to do further investigation too.',
                          filled: true,
                          fillColor: colors["CulturedWhite2"],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: colors["GrayBlue"]!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: colors["GrayBlue"]!),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  // Action Buttons
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  //   children: [
                  //     ElevatedButton(
                  //       onPressed: () {
                  //         // Edit action
                  //       },
                  //       style: ElevatedButton.styleFrom(
                  //         backgroundColor: colors["ImperialRed"],
                  //         padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  //         shape: RoundedRectangleBorder(
                  //           borderRadius: BorderRadius.circular(8),
                  //         ),
                  //       ),
                  //       child: Text(
                  //         'Edit',
                  //         style: GoogleFonts.notoSans(
                  //           color: Colors.white,
                  //           fontWeight: FontWeight.w600,
                  //         ),
                  //       ),
                  //     ),
                  //     ElevatedButton(
                  //       onPressed: () {
                  //         // Delete action
                  //       },
                  //       style: ElevatedButton.styleFrom(
                  //         backgroundColor: colors["MediumGrey"],
                  //         padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  //         shape: RoundedRectangleBorder(
                  //           borderRadius: BorderRadius.circular(8),
                  //         ),
                  //       ),
                  //       child: Text(
                  //         'Delete',
                  //         style: GoogleFonts.notoSans(
                  //           color: Colors.white,
                  //           fontWeight: FontWeight.w600,
                  //         ),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: colors["FloralWhite"],
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            blurRadius: 4,
            color: Color(0x33000000),
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
