import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../Controller/mechanics_controller.dart';
import '../../Model/jobs_model.dart';
import '../../Model/mechanics_model.dart';
import '../cms/cus_profile.dart';
import '../invoice/inv_createInvoice.dart';
import '../vehicle/vehicle_detail.dart';
import 'colouring.dart';
import 'emailService.dart';

class WSJobLogWidget extends StatefulWidget {
  final Jobs job;

  const WSJobLogWidget({super.key, required this.job});

  @override
  State<WSJobLogWidget> createState() => _WSJobLogWidgetState();
}

class _WSJobLogWidgetState extends State<WSJobLogWidget> {
  final TextEditingController _notesController = TextEditingController();
  int _mechanicCount = 1;
  List<String?> _selectedMechanics = [null];
  List<String> _mechanicNames = [];
  List<Mechanics> _mechanicsList = [];
  String _existingReassignNotes = '';
  bool _loadingNotes = true;

  // final TextEditingController _jobDescController = TextEditingController();
  String? _vehicleId;
  String? _customerId;
  bool _linking = true;

  @override
  void initState() {
    super.initState();
    _fetchMechanicNames();
    _fetchReassignNotes();
    // _fetchJobDescription();
    _initializeTimelineStages();
    _resolveIds();
    MechanicsController().getAllMechanics().then((list) {
      setState(() {
        _mechanicsList = list;
      });
    });
  }

  Future<void> _resolveIds() async {
    try {
      // 1) service → vehicleId
      final service = await FirebaseFirestore.instance
          .collection('services')
          .doc(widget.job.serviceId)
          .get();

      final vId = service.data()?['vehicleId'] as String?;
      String? cId;

      // 2) vehicle → customerId
      if (vId != null && vId.isNotEmpty) {
        final vehicle = await FirebaseFirestore.instance
            .collection('vehicles')
            .doc(vId)
            .get();
        cId = vehicle.data()?['customerId'] as String?;
      }

      if (!mounted) return;
      setState(() {
        _vehicleId = vId;
        _customerId = cId;
        _linking = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _linking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load linked records')),
      );
    }
  }

  void _initializeTimelineStages() {
    final stageTitles = [
      'Overview Checking',
      'Deep Inspection',
      'Repairing and Fixing',
      'Final Review and Checking',
    ];

    timelineStages = stageTitles.map((title) {
      final done = widget.job.stageChecked?[title]?['Done'] ?? false;
      final progressing =
          widget.job.stageChecked?[title]?['Progressing'] ?? false;

      String status;
      if (done) {
        status = 'Done';
      } else if (progressing) {
        status = 'Progressing';
      } else {
        status = 'Pending';
      }

      // Use assignDateTime / keep previous timestamp if needed
      final timestamp = widget.job.assignDateTime;

      return {
        'title': title,
        'icon': _getStageIcon(title),
        'status': status,
        'timestamp': timestamp,
      };
    }).toList();
  }

  IconData _getStageIcon(String title) {
    switch (title) {
      case 'Overview Checking':
        return Icons.checklist_rounded;
      case 'Deep Inspection':
        return Icons.insights;
      case 'Repairing and Fixing':
        return Icons.build;
      case 'Final Review and Checking':
        return Icons.access_time_filled_outlined;
      default:
        return Icons.task_alt;
    }
  }

  // Future<void> _fetchJobDescription() async {
  //   if (widget.job.serviceId.isEmpty) {
  //     _jobDescController.text = 'N/A';
  //     return;
  //   }
  //
  //   final doc = await FirebaseFirestore.instance
  //       .collection('services')
  //       .doc(widget.job.serviceId)
  //       .get();
  //
  //   if (doc.exists) {
  //     final remarks = doc.data()?['remarks']?.toString().trim() ?? 'N/A';
  //     final formatted = remarks.isEmpty
  //         ? 'N/A'
  //         : remarks[0].toUpperCase() +
  //               (remarks.length > 1 ? remarks.substring(1) : '');
  //     setState(() {
  //       _jobDescController.text = formatted;
  //     });
  //   } else {
  //     setState(() {
  //       _jobDescController.text = 'N/A';
  //     });
  //   }
  // }

  Future<void> _updateStageChecked(
    String stageTitle,
    String key,
    bool value,
  ) async {
    final docRef = FirebaseFirestore.instance
        .collection('jobs')
        .doc(widget.job.id);

    // Use dot notation to update nested map keys
    await docRef.update({'stageChecked.$stageTitle.$key': value});

    // Also update local state
    setState(() {
      widget.job.stageChecked?[stageTitle]?[key] = value;
    });
  }

  String getTimelineLabel(int index, Map<String, dynamic> stage) {
    DateTime? ts = stage['timestamp'];

    if (stage['status'] == 'Pending') {
      // If no timestamp, check previous stage
      if (ts == null && index > 0) {
        ts = timelineStages[index - 1]['timestamp'];
      }

      return ts != null
          ? 'Pending from ${DateFormat('dd MMM yyyy, hh:mm a').format(ts)}'
          : 'Pending';
    } else {
      // For Progressing / Done
      return ts != null ? DateFormat('dd MMM yyyy, hh:mm a').format(ts) : '';
    }
  }

  Future<void> _fetchMechanicNames() async {
    if (widget.job.mechanicsId.isNotEmpty) {
      final names = await Future.wait(
        widget.job.mechanicsId.map((id) async {
          final mechanic = await MechanicsController().getMechanicById(id);
          return mechanic?.mechanicName ?? 'Unknown';
        }),
      );
      setState(() {
        _mechanicNames = names;
      });
    }
  }

  Future<void> _fetchReassignNotes() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('jobs')
          .doc(widget.job.id)
          .get();

      setState(() {
        _existingReassignNotes = doc.data()?['reassignNotes'] ?? '';
        _loadingNotes = false;
      });
    } catch (e) {
      setState(() {
        _existingReassignNotes = 'Failed to load notes';
        _loadingNotes = false;
      });
    }
  }

  List<Map<String, dynamic>> timelineStages = [
    {
      'title': 'Overview Checking',
      'icon': Icons.checklist_rounded,
      'status': 'Pending',
      'timestamp': Timestamp,
    },
    {
      'title': 'Deep Inspection',
      'icon': Icons.insights,
      'status': 'Pending',
      'timestamp': Timestamp,
    },
    {
      'title': 'Repairing and Fixing',
      'icon': Icons.build,
      'status': 'Pending',
      'timestamp': Timestamp,
    },
    {
      'title': 'Final Review and Checking',
      'icon': Icons.access_time_filled_outlined,
      'status': 'Pending',
      'timestamp': Timestamp,
    },
  ];

  Map<String, dynamic> getJobStatus() {
    bool allPending = timelineStages.every(
      (stage) => stage['status'] == 'Pending',
    );
    bool allDone = timelineStages.every((stage) => stage['status'] == 'Done');
    bool anyProgressing = timelineStages.any(
      (stage) => stage['status'] == 'Progressing',
    );

    if (allDone) {
      return {'text': 'Done', 'color': colors["VibrantGreen"]};
    } else if (anyProgressing) {
      return {'text': 'Progressing', 'color': colors["VibrantOrange"]};
    } else if (allPending) {
      return {'text': 'Pending', 'color': colors["VibrantRed"]};
    } else {
      // In case  have mixed states
      return {'text': 'Progressing', 'color': colors["VibrantOrange"]};
    }
  }

  String toTitleCase(String text) {
    if (text.isEmpty) return text;
    return text
        .split(' ')
        .map(
          (word) => word.isNotEmpty
              ? '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}'
              : '',
        )
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final jobStatus = getJobStatus();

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
            if (jobStatus['text'] != 'Done') ...[
              _buildReassignNotesCard(),
              const SizedBox(height: 16),
              _buildReassignCard(),
            ],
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
            // Headings above checkboxes
            Row(
              children: [
                Expanded(flex: 2, child: Container()),
                // empty space for icon + title column
                Expanded(
                  flex: 1,
                  child: Center(
                    child: Text(
                      'Progressing',
                      style: GoogleFonts.urbanist(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colors["VibrantOrange"],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 0,
                  child: Center(
                    child: Text(
                      'Done',
                      style: GoogleFonts.urbanist(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colors["VibrantGreen"],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            // Horizontal line under headings
            Row(
              children: [
                Expanded(flex: 3, child: Container()),
                // empty space for icon/title
                Expanded(
                  flex: 1,
                  child: Divider(color: colors["CharcoalNavy"], thickness: 1),
                ),
                Expanded(
                  flex: 1,
                  child: Divider(color: colors["CharcoalNavy"], thickness: 1),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Timeline items
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: timelineStages.length,
              itemBuilder: (context, index) {
                return _buildTimelineItem(timelineStages[index], index);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(Map<String, dynamic> stage, int index) {
    Color? getStatusColor() {
      if (stage['status'] == 'Done') return colors["VibrantGreen"];
      if (stage['status'] == 'Progressing') return colors["VibrantOrange"];
      return colors["VibrantRed"];
    }

    // Sequential rules
    bool canProgress =
        stage['status'] != 'Done' &&
        (index == 0 || timelineStages[index - 1]['status'] == 'Done');
    bool canDone = stage['status'] == 'Progressing';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon + title column
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: getStatusColor(),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(stage['icon'], color: Colors.white, size: 16),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stage['title'],
                        style: GoogleFonts.urbanist(
                          fontWeight: FontWeight.w500,
                          color: colors["CharcoalNavy"],
                        ),
                      ),
                      Text(
                        getTimelineLabel(index, stage),
                        style: GoogleFonts.urbanist(
                          color: getStatusColor(),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Vertical line separator
          Container(
            width: 1,
            height: 40,
            color: colors["CharcoalNavy"]?.withValues(alpha: 0.5),
            margin: const EdgeInsets.symmetric(horizontal: 8),
          ),
          // Progressing checkbox
          Expanded(
            flex: 1,
            child: Checkbox(
              value: stage['status'] == 'Progressing',
              activeColor: colors["VibrantOrange"],
              onChanged: canProgress
                  ? (value) {
                      setState(() {
                        if (value!) {
                          stage['status'] = 'Progressing';
                          stage['timestamp'] = DateTime.now();
                          _updateStageChecked(
                            stage['title'],
                            'Progressing',
                            true,
                          );
                          _updateStageChecked(stage['title'], 'Done', false);
                        } else {
                          stage['status'] = 'Pending';
                          // Don't set timestamp to null, preserve previous timestamp or assignDateTime
                          if (index == 0) {
                            stage['timestamp'] = widget.job.assignDateTime;
                          } else {
                            stage['timestamp'] =
                                timelineStages[index - 1]['timestamp'] ??
                                widget.job.assignDateTime;
                          }
                          _updateStageChecked(
                            stage['title'],
                            'Progressing',
                            false,
                          );
                        }
                        _updateOverallJobStatus();
                      });
                    }
                  // disabled if Done or previous task not done
                  : null,
            ),
          ),
          // Done checkbox
          Expanded(
            flex: 1,
            child: Checkbox(
              value: stage['status'] == 'Done',
              activeColor: colors["VibrantGreen"],
              onChanged: canDone
                  ? (value) {
                      setState(() {
                        if (value!) {
                          stage['status'] = 'Done';
                          stage['timestamp'] = DateTime.now();
                          _updateStageChecked(stage['title'], 'Done', true);
                          _updateStageChecked(
                            stage['title'],
                            'Progressing',
                            false,
                          );
                          // Activate next stage if exists
                          if (index + 1 < timelineStages.length) {
                            timelineStages[index + 1]['status'] = 'Pending';
                            timelineStages[index + 1]['timestamp'] =
                                stage['timestamp']; // keep timeline continuity
                          }
                          _updateOverallJobStatus();
                        } else {
                          stage['status'] = 'Progressing';
                          // Preserve timestamp instead of null
                          stage['timestamp'] =
                              stage['timestamp'] ?? DateTime.now();
                          _updateStageChecked(stage['title'], 'Done', false);
                          _updateStageChecked(
                            stage['title'],
                            'Progressing',
                            true,
                          );
                        }
                        _updateOverallJobStatus();
                      });
                    }
                  // disabled unless Progressing
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  void _updateOverallJobStatus() {
    String newStatus;
    if (timelineStages.every((s) => s['status'] == 'Done')) {
      newStatus = 'Done';
    } else if (timelineStages.any(
      (s) => s['status'] == 'Done' || s['status'] == 'Progressing',
    )) {
      newStatus = 'Progressing';
    } else {
      newStatus = 'Pending';
    }

    FirebaseFirestore.instance.collection('jobs').doc(widget.job.id).update({
      'jobStatus': newStatus,
    });
  }

  Widget _buildJobDetailsCard() {
    final jobStatus = getJobStatus();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row with title + button + badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Job's Details",
                  style: GoogleFonts.urbanist(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colors["CharcoalNavy"],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Add Invoice button
                    if (jobStatus['text'] == 'Done')
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  const INVCreateNewInvWidget(),
                            ),
                          );
                        },
                        child: Container(
                          width: 32,
                          height: 32,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            color: Colors.pinkAccent,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.note_add,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),

                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: jobStatus['color'],
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        jobStatus['text'],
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

            const SizedBox(height: 4), // space between row and divider
            const Divider(height: 24, thickness: 1),

            // Info sections
            _buildInfoSection(
              title: 'Vehicle Information',
              icon: Icons.directions_car,
              buttonText: 'View Vehicle',
              onPressed: (!_linking && _vehicleId != null)
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              VMVehicleDetailWidget(docId: _vehicleId!),
                        ),
                      );
                    }
                  : null,
            ),
            _buildInfoSection(
              title: 'Customer Details',
              icon: Icons.person,
              buttonText: 'View Profile',
              onPressed: (!_linking && _customerId != null)
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CRMCustomerProfilePage(customerId: _customerId!),
                        ),
                      );
                    }
                  : null,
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
    VoidCallback? onPressed,
  }) {
    final bool enabled = onPressed != null;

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
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: enabled
                    ? colors["CharcoalNavy"]
                    : colors["MediumGrey"],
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
    // Get current overall job status color
    final jobStatus = getJobStatus();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Job Scope',
          style: GoogleFonts.urbanist(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: colors["CharcoalNavy"],
          ),
        ),
        const SizedBox(height: 8),
        // Service Type
        _buildDetailRow(
          Icons.build,
          widget.job.jobType != null ? toTitleCase(widget.job.jobType!) : 'N/A',
          jobStatus['color'],
        ),
        // Job Description
        _buildDetailRow(
          Icons.description,
          widget.job.jobDescription != null &&
                  widget.job.jobDescription!.isNotEmpty
              ? toTitleCase(widget.job.jobDescription!)
              : 'No remarks',
          jobStatus['color'],
        ),
        // Assigned Mechanic
        _buildDetailRow(
          Icons.engineering,
          _mechanicNames.isNotEmpty
              ? 'Assigned to: ${_mechanicNames.join(', ')}'
              : 'Assigned to: N/A',
          jobStatus['color'],
        ),
        // Reported Date
        _buildDetailRow(
          Icons.report,
          widget.job.reportedDateTime != null
              ? 'Reported on: ${DateFormat('dd MMM yyyy, hh:mm a').format(widget.job.reportedDateTime!)}'
              : 'Reported on: N/A',
          jobStatus['color'],
        ),
        // Date & Time Assigned
        _buildDetailRow(
          Icons.calendar_month,
          'Date & Time Assigned: ${DateFormat('dd MMM yyyy, hh:mm a').format(widget.job.assignDateTime)}',
          jobStatus['color'],
        ),
      ],
    );
  }

  // Accept dynamic text color
  Widget _buildDetailRow(IconData icon, String text, Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colors["DarkCyanBlue"], size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.urbanist(
                  color: textColor,
                  fontWeight: FontWeight.w400,
                ),
                children: [
                  TextSpan(
                    text: text.contains(':') ? '${text.split(':')[0]}:' : text,
                    style: GoogleFonts.urbanist(
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  TextSpan(
                    text: text.contains(':')
                        ? text.substring(text.indexOf(':') + 1)
                        : '',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReassignNotesCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reassign Notes History',
              style: GoogleFonts.urbanist(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colors["CharcoalNavy"],
              ),
            ),
            const Divider(height: 24, thickness: 1),
            _loadingNotes
                ? Center(child: CircularProgressIndicator())
                : Text(
                    _existingReassignNotes.isNotEmpty
                        ? _existingReassignNotes
                        : 'No notes available',
                    style: GoogleFonts.urbanist(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: colors["CharcoalNavy"],
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildReassignCard() {
    // make sure _selectedMechanics length matches _mechanicCount
    while (_selectedMechanics.length < _mechanicCount) {
      _selectedMechanics.add(null);
    }
    while (_selectedMechanics.length > _mechanicCount) {
      _selectedMechanics.removeLast();
    }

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

            // Mechanic Count Selector
            _buildMechanicCountSelector(),
            const SizedBox(height: 12),

            // Reassign Mechanic dropdowns
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(_mechanicCount, (index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Reassign Mechanic ${index + 1}',
                        style: GoogleFonts.urbanist(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colors["CharcoalNavy"],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: colors["CulturedWhite2"],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: colors["GrayBlue"]!),
                        ),
                        child: FutureBuilder<List<Mechanics>>(
                          future: MechanicsController().getAllMechanics(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return Center(child: CircularProgressIndicator());
                            }
                            final mechanicsList = snapshot.data!
                                .where(
                                  (m) =>
                                      // exclude already assigned
                                      !widget.job.mechanicsId.contains(m.id) &&
                                      // exclude already chosen in other dropdowns
                                      !_selectedMechanics.contains(m.id),
                                )
                                .toList();

                            // make sure is a validId and keep the current selection visible in the  dropdown
                            if (_selectedMechanics[index] != null) {
                              Mechanics? currentMech;
                              try {
                                currentMech = snapshot.data!.firstWhere(
                                  (m) => m.id == _selectedMechanics[index],
                                );
                              } catch (e) {
                                currentMech = null;
                              }

                              if (currentMech != null &&
                                  !mechanicsList.contains(currentMech)) {
                                mechanicsList.add(currentMech);
                              }
                            }

                            return DropdownButtonFormField<String>(
                              value: _selectedMechanics[index],
                              // should match a mech.id
                              items: mechanicsList.map((mech) {
                                return DropdownMenuItem(
                                  value: mech.id, // ID, not name
                                  child: Text(mech.mechanicName),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedMechanics[index] = value; // store ID
                                });
                              },
                              decoration: InputDecoration(
                                hintText: 'Select mechanic',
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                              ),
                              icon: Icon(
                                Icons.keyboard_arrow_down,
                                color: colors["DarkCyanBlue"],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),

            const SizedBox(height: 16),

            // New Reassign Notes Input
            Text(
              'New Reassign Notes',
              style: GoogleFonts.urbanist(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: colors["CharcoalNavy"],
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Enter notes here...',
                filled: true,
                fillColor: colors["CulturedWhite2"],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: colors["GrayBlue"]!),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
            ),

            const SizedBox(height: 16),

            Text(
              'New Assign Date & Time',
              style: GoogleFonts.urbanist(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: colors["CharcoalNavy"],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 40,
              decoration: BoxDecoration(
                color: colors["CulturedWhite2"],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colors["GrayBlue"]!),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.centerLeft,
              child: Text(
                DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now()),
                style: GoogleFonts.urbanist(color: colors["CharcoalNavy"]),
              ),
            ),
            const SizedBox(height: 16),
            _buildUpdateButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildMechanicCountSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Number of Mechanics',
          style: GoogleFonts.urbanist(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: colors["CharcoalNavy"],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 120,
          height: 30,
          decoration: BoxDecoration(
            color: colors["Ghost"],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors["GrayBlue"]!),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: Icon(
                  Icons.remove,
                  size: 14,
                  color: colors["DarkCyanBlue"],
                ),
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
                constraints: const BoxConstraints(),
              ),
              Text(
                _mechanicCount.toString(),
                style: GoogleFonts.urbanist(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colors["CharcoalNavy"],
                ),
              ),
              IconButton(
                icon: Icon(Icons.add, size: 14, color: colors["DarkCyanBlue"]),
                onPressed:
                    _mechanicCount <
                        (_mechanicsList.length - widget.job.mechanicsId.length)
                    ? () {
                        setState(() {
                          _mechanicCount++;
                          _selectedMechanics.add(null);
                        });
                      }
                    : null,

                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUpdateButton() {
    return ElevatedButton(
      onPressed: () async {
        // Check mechanic selection
        if (!_selectedMechanics.any((m) => m != null)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please select at least one mechanic.'),
            ),
          );
          return;
        }

        // Check notes input
        if (_notesController.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please enter notes before updating.'),
            ),
          );
          return;
        }

        // Both mechanic and notes are valid
        try {
          // Get mechanic details for email
          final List<Mechanics> assignedMechanics = [];
          for (final mechanicId in _selectedMechanics.whereType<String>()) {
            final mechanic = _mechanicsList.firstWhere((m) => m.id == mechanicId);
            assignedMechanics.add(mechanic);
          }

          final updatedNotes = _existingReassignNotes.isNotEmpty
              ? '$_existingReassignNotes\n- ${_notesController.text.trim()} (${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now())})'
              : '- ${_notesController.text.trim()} (${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now())})';
          // Update Firebase
          await FirebaseFirestore.instance
              .collection('jobs')
              .doc(widget.job.id)
              .update({
                'mechanicsId': _selectedMechanics.whereType<String>().toList(),
                'assignDateTime': Timestamp.fromDate(DateTime.now()),
                'reassignNotes': updatedNotes,
              });

          // Send reassignment emails
          final List<String> successfulEmails = [];
          final List<String> failedEmails = [];

          for (final mechanic in assignedMechanics) {
            final emailSent = await EmailService.sendJobAssignmentEmail(
              toEmail: mechanic.email,
              mechanicName: mechanic.mechanicName,
              jobType: widget.job.jobType ?? 'N/A',
              jobDescription: widget.job.jobDescription ?? 'No description',
              mechanicNames: assignedMechanics.map((m) => m.mechanicName).toList(),
              assignDateTime: DateTime.now(),
              isReassign: true,
            );

            if (emailSent) {
              successfulEmails.add(mechanic.mechanicName);
            } else {
              failedEmails.add(mechanic.mechanicName);
            }
          }

          setState(() {
            _existingReassignNotes = updatedNotes;
          });

          // Show success message with email status
          String message = 'Job reassigned successfully!';
          if (successfulEmails.isNotEmpty) {
            message += '\nEmail sent to: ${successfulEmails.join(', ')}';
          }
          if (failedEmails.isNotEmpty) {
            message += '\nFailed to send email to: ${failedEmails.join(', ')}';
          }

          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(message), duration: Duration(seconds: 5))
          );

          _notesController.clear();
          Navigator.of(context).pop();
        } catch (e) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Failed to update job: $e')));
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: colors["ImperialRed"],
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        'Update and Notify',
        style: GoogleFonts.urbanist(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
