import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_flow/View/schedule/scheduleWorkload.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../Controller/mechanics_controller.dart';
import '../../Model/mechanics_model.dart';
import 'colouring.dart';
import 'emailService.dart';

class WSAssignJobWidget extends StatefulWidget {
  final String jobId;
  final String? vehicleModel;
  final String? carPlate;
  final String? jobType;
  final String? jobDescription;

  const WSAssignJobWidget({
    super.key,
    required this.jobId,
    this.vehicleModel,
    this.carPlate,
    this.jobType,
    this.jobDescription,
  });

  @override
  State<WSAssignJobWidget> createState() => _WSAssignJobWidgetState();
}

class _WSAssignJobWidgetState extends State<WSAssignJobWidget> {
  final TextEditingController _vehicleModelController = TextEditingController();
  final TextEditingController _carPlateController = TextEditingController();
  final TextEditingController _jobTypeController = TextEditingController();
  final TextEditingController _jobDescriptionController =
      TextEditingController();

  int _mechanicCount = 1;
  List<String?> _selectedMechanics = [];
  List<Mechanics> _mechanicsList = [];
  Timer? _timer;
  DateTime _currentDateTime = DateTime.now();

  @override
  void initState() {
    super.initState();

    // Pre-fill job info
    _vehicleModelController.text = widget.vehicleModel ?? '';
    _carPlateController.text = widget.carPlate ?? '';
    _jobTypeController.text = widget.jobType ?? '';
    String desc = widget.jobDescription?.trim() ?? '';
    if (desc.isEmpty) {
      desc = 'No remarks';
    } else {
      desc = desc[0].toUpperCase() + (desc.length > 1 ? desc.substring(1) : '');
    }
    _jobDescriptionController.text = desc;

    MechanicsController().getAllMechanics().then((list) {
      setState(() {
        _mechanicsList = list;
      });
    });

    _timer = Timer.periodic(Duration(seconds: 1), (_) {
      setState(() {
        _currentDateTime = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _vehicleModelController.dispose();
    _carPlateController.dispose();
    _jobTypeController.dispose();
    _jobDescriptionController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Make sure _selectedMechanics length in sync with _mechanicCount ((Havent
    while (_selectedMechanics.length < _mechanicCount) {
      _selectedMechanics.add(null);
    }
    while (_selectedMechanics.length > _mechanicCount) {
      _selectedMechanics.removeLast();
    }

    return Scaffold(
      backgroundColor: colors["CulturedWhite1"],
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
          'Assign Job',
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
                  // Vehicle Info Section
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
                      ),
                    ],
                  ),
                  SizedBox(height: 24),

                  // Job Type & Description Section
                  _buildSection(
                    children: [
                      Text(
                        'Job Type',
                        style: GoogleFonts.urbanist(
                          color: colors["CharcoalNavy"],
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      TextFormField(
                        controller: _jobTypeController,
                        readOnly: true,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Job Description',
                        style: GoogleFonts.urbanist(
                          color: colors["CharcoalNavy"],
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      TextFormField(
                        controller: _jobDescriptionController,
                        readOnly: true,
                      ),
                    ],
                  ),
                  SizedBox(height: 24),

                  // Number of Mechanics Section
                  _buildSection(
                    children: [
                      Text(
                        'Number of mechanics involved',
                        style: GoogleFonts.urbanist(
                          color: colors["CharcoalNavy"],
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            width: 125,
                            height: 30,
                            decoration: BoxDecoration(
                              color: colors["CulturedWhite2"],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: colors["GrayBlue"]!),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.remove, size: 14),
                                  onPressed: () {
                                    if (_mechanicCount > 1) {
                                      setState(() {
                                        _mechanicCount--;
                                        _selectedMechanics = _selectedMechanics
                                            .take(_mechanicCount)
                                            .toList();
                                      });
                                    }
                                  },
                                  padding: EdgeInsets.zero,
                                  constraints: BoxConstraints(),
                                ),
                                Text(
                                  _mechanicCount.toString(),
                                  style: GoogleFonts.urbanist(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.add, size: 14),
                                  onPressed:
                                      _mechanicCount < _mechanicsList.length
                                      ? () {
                                          setState(() {
                                            _mechanicCount++;
                                            _selectedMechanics.add(null);
                                          });
                                        }
                                      : null,
                                  padding: EdgeInsets.zero,
                                  constraints: BoxConstraints(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 24),

                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ScheduleWorkloadWidget(),
                        ),
                      );
                    },
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: colors["FloralWhite"],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: colors["GrayBlue"]!),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'View Schedule Workload',
                            style: GoogleFonts.urbanist(
                              color: colors["CharcoalNavy"],
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: colors["DarkCyanBlue"],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 24),

                  // Assign Mechanics Section
                  _buildSection(
                    children: [
                      Text(
                        'Assign to Mechanic',
                        style: GoogleFonts.urbanist(
                          color: colors["CharcoalNavy"],
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      Column(
                        children: List.generate(_mechanicCount, (index) {
                          // Filter mechanics: exclude those already selected in other dropdowns
                          final availableMechanics = _mechanicsList.where((
                            mech,
                          ) {
                            // Keep the current selection visible
                            final currentSelection = _selectedMechanics[index];
                            return mech.id == currentSelection ||
                                !_selectedMechanics.contains(mech.id);
                          }).toList();

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Container(
                              height: 40,
                              decoration: BoxDecoration(
                                color: colors["CulturedWhite2"],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: colors["GrayBlue"]!),
                              ),
                              child: DropdownButtonFormField<String>(
                                value: _selectedMechanics[index],
                                items: availableMechanics.map((mech) {
                                  return DropdownMenuItem(
                                    value: mech.id,
                                    child: Text(mech.mechanicName),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedMechanics[index] = value;
                                  });
                                },
                                decoration: InputDecoration(
                                  hintText: 'Choose mechanic',
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                ),
                                icon: Icon(Icons.keyboard_arrow_down),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),

                  SizedBox(height: 24),

                  // Date & Time Section
                  _buildSection(
                    children: [
                      Text(
                        'Job Assign Date & Time',
                        style: GoogleFonts.urbanist(
                          color: colors["CharcoalNavy"],
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      _dateTimeContainer(
                        '${_currentDateTime.day}/${_currentDateTime.month}/${_currentDateTime.year} '
                        '${TimeOfDay.fromDateTime(_currentDateTime).format(context)}',
                        Icons.access_time,
                      ),
                    ],
                  ),
                  SizedBox(height: 24),

                  // Assign Button
                  ElevatedButton(
                    onPressed: _assignJob,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors["ImperialRed"],
                      minimumSize: Size(double.infinity, 40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Assign and Notify',
                      style: GoogleFonts.notoSans(
                        color: Colors.white,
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

  Widget _dateTimeContainer(String text, IconData icon) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: colors["CulturedWhite2"],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors["GrayBlue"]!),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(text, style: GoogleFonts.urbanist(color: Colors.black)),
          Icon(icon, color: colors["DarkCyanBlue"]),
        ],
      ),
    );
  }

  Future<void> _assignJob() async {
    if (_selectedMechanics.any((id) => id == null)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Please assign the mechanics')));
      return;
    }

    try {
      // Get mechanic details for email
      final List<Mechanics> assignedMechanics = [];
      for (final mechanicId in _selectedMechanics.whereType<String>()) {
        final mechanic = _mechanicsList.firstWhere((m) => m.id == mechanicId);
        assignedMechanics.add(mechanic);
      }

      await FirebaseFirestore.instance
          .collection('jobs')
          .doc(widget.jobId)
          .update({
            'mechanicsId': FieldValue.arrayUnion(
              _selectedMechanics.whereType<String>().toList(),
            ),
            'assignDateTime': DateTime.now(),
          });

      // Send emails to all assigned mechanics
      final List<String> successfulEmails = [];
      final List<String> failedEmails = [];

      for (final mechanic in assignedMechanics) {
        final emailSent = await EmailService.sendJobAssignmentEmail(
          toEmail: mechanic.email,
          mechanicName: mechanic.mechanicName,
          jobType: widget.jobType ?? 'N/A',
          jobDescription: widget.jobDescription ?? 'No description',
          mechanicNames: assignedMechanics.map((m) => m.mechanicName).toList(),
          assignDateTime: DateTime.now(),
          isReassign: false,
        );

        if (emailSent) {
          successfulEmails.add(mechanic.mechanicName);
        } else {
          failedEmails.add(mechanic.mechanicName);
        }
      }

      // Show success message with email status
      String message = 'Job assigned successfully!';
      if (successfulEmails.isNotEmpty) {
        message += '\nEmail sent to: ${successfulEmails.join(', ')}';
      }
      if (failedEmails.isNotEmpty) {
        message += '\nFailed to send email to: ${failedEmails.join(', ')}';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: Duration(seconds: 5)),
      );

      Navigator.pop(context);
    } catch (e) {
      print('Error assigning job: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to assign job')));
    }
  }
}
