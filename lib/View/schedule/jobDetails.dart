import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../Model/jobs_model.dart';
import 'colouring.dart';
import 'package:intl/intl.dart';

class WSJobDetailsWidget extends StatefulWidget {
  final Jobs job;

  const WSJobDetailsWidget({super.key, required this.job});

  @override
  State<WSJobDetailsWidget> createState() => _WSJobDetailsWidgetState();
}

class _WSJobDetailsWidgetState extends State<WSJobDetailsWidget> {
  final TextEditingController _vehicleModelController = TextEditingController();
  final TextEditingController _carPlateController = TextEditingController();
  final TextEditingController _reportedController = TextEditingController();
  final TextEditingController _vehicleIssueController = TextEditingController();
  final TextEditingController _commentsController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _vehicleModelController.text = widget.job.vehicleModel ?? 'N/A';
    _carPlateController.text = widget.job.carPlate ?? 'N/A';
    _vehicleIssueController.text = widget.job.jobType ?? 'N/A';

    // Initially set from widget.job.reportedDateTime
    String initialReported = widget.job.reportedDateTime != null
        ? DateFormat(
            'EEEE, dd MMMM yyyy, hh:mm a',
          ).format(widget.job.reportedDateTime!)
        : 'N/A';
    _reportedController.text = initialReported;

    FirebaseFirestore.instance
        .collection('services')
        .doc(widget.job.serviceId)
        .get()
        .then((doc) {
          if (doc.exists) {
            final data = doc.data()!;
            final createdAt = (data['created_at'] as Timestamp?)?.toDate();
            final remarks = data['remarks']?.toString().trim() ?? 'N/A';

            setState(() {
              // Only overwrite if createdAt exists, otherwise keep initialReported
              if (createdAt != null) {
                _reportedController.text = DateFormat(
                  'EEEE, dd MMMM yyyy, hh:mm a',
                ).format(createdAt);
              }
              String formattedRemarks = remarks.isEmpty ? 'N/A' : remarks;
              formattedRemarks =
                  formattedRemarks[0].toUpperCase() +
                  (formattedRemarks.length > 1
                      ? formattedRemarks.substring(1)
                      : '');
              _commentsController.text = formattedRemarks;
            });
          } else {
            setState(() {
              // Keep the initialReported, don't overwrite with 'N/A'
              _commentsController.text = 'N/A';
            });
          }
        });
  }

  @override
  void dispose() {
    _vehicleModelController.dispose();
    _carPlateController.dispose();
    _reportedController.dispose();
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
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Job\'s Details',
          style: GoogleFonts.urbanist(
            color: colors["FloralWhite"],
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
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
                        decoration: _inputDecoration('N/A'),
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
                        decoration: _inputDecoration('N/A'),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  _buildSection(
                    children: [
                      Text(
                        'Reported Date and Time',
                        style: GoogleFonts.urbanist(
                          color: colors["CharcoalNavy"],
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      TextFormField(
                        controller: _reportedController,
                        readOnly: true,
                        decoration: _inputDecoration('N/A'),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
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
                        decoration: _inputDecoration('N/A'),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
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
                        decoration: _inputDecoration('N/A'),
                      ),
                    ],
                  ),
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

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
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
    );
  }
}
