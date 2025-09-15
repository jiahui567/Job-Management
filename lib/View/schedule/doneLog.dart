import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../Model/jobs_model.dart';
import 'colouring.dart';

class WSDoneLogWidget extends StatefulWidget {
  final Jobs job;
  const WSDoneLogWidget({super.key, required this.job});

  @override
  State<WSDoneLogWidget> createState() => _WSDoneLogWidgetState();
}

class _WSDoneLogWidgetState extends State<WSDoneLogWidget> {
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
          'Job Log & Update',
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
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Job Progress Timeline Section
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: colors["FloralWhite"],
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 4,
                          color: Color(0x1A000000),
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Job Progress Timeline',
                            style: GoogleFonts.urbanist(
                              color: colors["CharcoalNavy"],
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Divider(
                            height: 24,
                            thickness: 1,
                            color: colors["GrayBlue"],
                          ),
                          // Timeline Items
                          _buildTimelineItem(
                            icon: Icons.check,
                            title: 'Overview Checking',
                            time: 'Dec 26, 2025 - 9:00 AM',
                          ),
                          SizedBox(height: 12),
                          _buildTimelineItem(
                            icon: Icons.done,
                            title: 'Deep Inspection',
                            time: 'Dec 26, 2025 - 12:00 PM',
                          ),
                          SizedBox(height: 12),
                          _buildTimelineItem(
                            icon: Icons.done,
                            title: 'Repairing and Fixing',
                            time: 'Dec 26, 2025 - 3:00 PM',
                          ),
                          SizedBox(height: 12),
                          _buildTimelineItem(
                            icon: Icons.done,
                            title: 'Completion',
                            time: 'Dec 26, 2025 - 6:00 PM',
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Job Details Section
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: colors["FloralWhite"],
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 4,
                          color: Color(0x1A000000),
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header with Job ID and Status
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Job #C1',
                                style: GoogleFonts.urbanist(
                                  color: colors["CharcoalNavy"],
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      // Create invoice action
                                    },
                                    icon: Icon(
                                      Icons.post_add_rounded,
                                      size: 20,
                                    ),
                                    style: IconButton.styleFrom(
                                      backgroundColor: colors["ImperialRed"],
                                      foregroundColor: Colors.white,
                                      shape: CircleBorder(),
                                      padding: EdgeInsets.all(8),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors["VibrantGreen"],
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Text(
                                      'Done',
                                      style: GoogleFonts.urbanist(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Divider(
                            height: 24,
                            thickness: 1,
                            color: colors["GrayBlue"],
                          ),
                          // Vehicle Information
                          _buildInfoSection(
                            title: 'Vehicle Information',
                            icon: Icons.directions_car,
                            buttonText: 'View Vehicle',
                            onPressed: () {
                              print('View Vehicle pressed');
                            },
                          ),
                          SizedBox(height: 16),
                          // Customer Details
                          _buildInfoSection(
                            title: 'Customer Details',
                            icon: Icons.person,
                            buttonText: 'View Profile',
                            onPressed: () {
                              print('View Profile pressed');
                            },
                          ),
                          SizedBox(height: 16),
                          // Job Details
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Job Details',
                                style: GoogleFonts.urbanist(
                                  color: colors["CharcoalNavy"],
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 8),
                              _buildDetailRow(
                                icon: Icons.build,
                                text: 'Engine Repair Services',
                              ),
                              SizedBox(height: 8),
                              _buildDetailRow(
                                icon: Icons.engineering,
                                text: 'Assigned to: Mike',
                              ),
                              SizedBox(height: 8),
                              _buildDetailRow(
                                icon: Icons.calendar_month,
                                text:
                                    'Date & Time Assigned: 24 July 2025, 4:00 PM',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineItem({
    required IconData icon,
    required String title,
    required String time,
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: colors["VibrantGreen"],
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 16),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.urbanist(
                  color: colors["CharcoalNavy"],
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                time,
                style: GoogleFonts.urbanist(
                  color: colors["VibrantGreen"],
                  fontSize: 12,
                ),
              ),
              if (!isLast) SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection({
    required String title,
    required IconData icon,
    required String buttonText,
    required VoidCallback onPressed,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.urbanist(
            color: colors["CharcoalNavy"],
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8),
        Row(
          children: [
            Icon(icon, color: colors["DarkCyanBlue"], size: 20),
            SizedBox(width: 8),
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors["MediumGrey"],
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                minimumSize: Size(110, 25),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                buttonText,
                style: GoogleFonts.notoSans(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailRow({required IconData icon, required String text}) {
    return Row(
      children: [
        Icon(icon, color: colors["DarkCyanBlue"], size: 20),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.urbanist(
              color: colors["DarkDimmRed"],
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
