import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../Model/jobs_model.dart';
import 'colouring.dart';

class WSPendingLogWidget extends StatefulWidget {
  final Jobs job;
  const WSPendingLogWidget({super.key, required this.job});

  @override
  State<WSPendingLogWidget> createState() => _WSPendingLogWidgetState();
}

class _WSPendingLogWidgetState extends State<WSPendingLogWidget> {
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String? _selectedMechanic;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors["CulturedWhite2"],
      appBar: AppBar(
        backgroundColor: colors["RichDimmBlue"],
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors["FloralWhite"]),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Job Log & Update',
          style: GoogleFonts.urbanist(
            color: colors["FloralWhite"],
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Job Progress Timeline
            _buildTimelineCard(),
            const SizedBox(height: 16),
            // Job Details Card
            _buildJobDetailsCard(),
            const SizedBox(height: 16),
            // Reassign Job Card
            _buildReassignCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Job Progress Timeline',
              style: GoogleFonts.urbanist(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colors["CharcoalNavy"],
              ),
            ),
            const Divider(height: 24, thickness: 1),
            _buildTimelineItem(
              icon: Icons.checklist_rounded,
              title: 'Overview Checking',
              status: 'Pending',
            ),
            _buildTimelineItem(
              icon: Icons.insights,
              title: 'Deep Inspection',
              status: 'Pending',
            ),
            _buildTimelineItem(
              icon: Icons.build,
              title: 'Repairing and Fixing',
              status: 'Pending',
            ),
            _buildTimelineItem(
              icon: Icons.access_time_filled_outlined,
              title: 'Completion',
              status: 'Pending',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem({
    required IconData icon,
    required String title,
    required String status,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: colors["VibrantRed"],
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.urbanist(
                    fontWeight: FontWeight.w500,
                    color: colors["CharcoalNavy"],
                  ),
                ),
                Text(
                  status,
                  style: GoogleFonts.urbanist(
                    color: colors["VibrantRed"],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobDetailsCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Job #C3',
                  style: GoogleFonts.urbanist(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colors["CharcoalNavy"],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors["VibrantRed"],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Pending',
                    style: GoogleFonts.urbanist(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24, thickness: 1),
            _buildInfoSection(
              title: 'Vehicle Information',
              icon: Icons.directions_car,
              buttonText: 'View Vehicle',
            ),
            _buildInfoSection(
              title: 'Customer Details',
              icon: Icons.person,
              buttonText: 'View Profile',
            ),
            _buildJobDetailsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection({
    required String title,
    required IconData icon,
    required String buttonText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.urbanist(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: colors["CharcoalNavy"],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(icon, color: colors["DarkCyanBlue"], size: 20),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: colors["MediumGrey"],
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                buttonText,
                style: GoogleFonts.urbanist(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildJobDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Job Details',
          style: GoogleFonts.urbanist(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: colors["CharcoalNavy"],
          ),
        ),
        const SizedBox(height: 8),
        _buildDetailRow(Icons.build, 'Engine Oil Change'),
        _buildDetailRow(Icons.engineering, 'Assigned to: John'),
        _buildDetailRow(
          Icons.calendar_month,
          'Date & Time Assigned: 24 July 2025, 4:00 PM',
        ),
      ],
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: colors["DarkCyanBlue"], size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.urbanist(
                color: colors["DarkDimmRed"],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReassignCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reassign Job',
              style: GoogleFonts.urbanist(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colors["CharcoalNavy"],
              ),
            ),
            const Divider(height: 24, thickness: 1),
            _buildReassignMechanic(),
            const SizedBox(height: 16),
            _buildDateTimeFields(),
            const SizedBox(height: 16),
            _buildNotesField(),
            const SizedBox(height: 16),
            _buildUpdateButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildReassignMechanic() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Reassign Mechanic',
          style: GoogleFonts.urbanist(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: colors["CharcoalNavy"],
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedMechanic,
          items: const [
            DropdownMenuItem(value: 'Mechanic 1', child: Text('Mechanic 1')),
            DropdownMenuItem(value: 'Mechanic 2', child: Text('Mechanic 2')),
            DropdownMenuItem(value: 'Mechanic 3', child: Text('Mechanic 3')),
          ],
          onChanged: (value) {
            setState(() {
              _selectedMechanic = value;
            });
          },
          decoration: InputDecoration(
            hintText: 'Select Mechanic',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ],
    );
  }

  Widget _buildDateTimeFields() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'New Job Date',
                style: GoogleFonts.urbanist(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: colors["CharcoalNavy"],
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _dateController,
                decoration: InputDecoration(
                  hintText: 'Select date',
                  suffixIcon: Icon(
                    Icons.calendar_today,
                    color: colors["DarkCyanBlue"],
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'New Job Time',
                style: GoogleFonts.urbanist(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: colors["CharcoalNavy"],
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _timeController,
                decoration: InputDecoration(
                  hintText: 'Select time',
                  suffixIcon: Icon(
                    Icons.access_time,
                    color: colors["DarkCyanBlue"],
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNotesField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Notes',
          style: GoogleFonts.urbanist(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: colors["CharcoalNavy"],
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _notesController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Add internal notes or references here...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ],
    );
  }

  Widget _buildUpdateButton() {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: colors["ImperialRed"],
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        'Update & Notify',
        style: GoogleFonts.urbanist(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
