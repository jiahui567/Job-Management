import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_flow/View/schedule/jobLogs.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../Controller/jobs_controller.dart';
import '../../Controller/vehicleService_controller.dart';
import '../../Model/jobs_model.dart';
import 'colouring.dart';
import 'package:flutter_flow/Controller/mechanics_controller.dart';
import 'package:flutter_flow/Model/mechanics_model.dart';

class ScheduleWorkloadWidget extends StatefulWidget {
  const ScheduleWorkloadWidget({super.key});

  @override
  State<ScheduleWorkloadWidget> createState() => _ScheduleWorkloadWidgetState();
}

class _ScheduleWorkloadWidgetState extends State<ScheduleWorkloadWidget> {
  Mechanics? _selectedMechanic;
  String? _selectedStatus;
  int? _selectedMonth = DateTime.now().month - 1;
  int? _selectedYear = DateTime.now().year;
  final List<String> monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  final List<String> statusOptions = ['All', 'Pending', 'Progressing', 'Done'];
  final List<int> years = [for (var y = 2023; y <= DateTime.now().year; y++) y];
  final MechanicsController _mechanicsController = MechanicsController();
  final JobsController _jobsController = JobsController();
  final VehicleServiceController _serviceController =
      VehicleServiceController();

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
          'Workload Management',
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mechanics Section
            Text(
              'Mechanics',
              style: GoogleFonts.urbanist(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: colors["CharcoalNavy"],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: colors["VibrantYellow"],
                borderRadius: BorderRadius.circular(10),
              ),
              child: StreamBuilder<List<Mechanics>>(
                stream: _mechanicsController.getMechanicsStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  final mechanics = snapshot.data ?? [];

                  if (mechanics.isEmpty) {
                    return const Center(child: Text('No mechanics found'));
                  }

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    // make it scrollable horizontally
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: mechanics.map((mechanic) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedMechanic = mechanic;
                              });
                            },
                            child: _buildMechanicProfile(
                              mechanic.profileImg,
                              mechanic.mechanicName,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // Check Back Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Check Back',
                  style: GoogleFonts.urbanist(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: colors["CharcoalNavy"],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                // Month Dropdown
                // Month Picker
                GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (context) {
                        return SizedBox(
                          height: 200,
                          child: Stack(
                            children: [
                              ListWheelScrollView.useDelegate(
                                itemExtent: 40,
                                physics: FixedExtentScrollPhysics(),
                                onSelectedItemChanged: (index) {
                                  setState(() {
                                    _selectedMonth = index;
                                  });
                                },
                                childDelegate: ListWheelChildBuilderDelegate(
                                  builder: (context, index) {
                                    if (index >= 0 &&
                                        index < monthNames.length) {
                                      return Center(
                                        child: Text(
                                          monthNames[index],
                                          style: TextStyle(
                                            fontSize: 18,
                                            color: Colors.black,
                                          ),
                                        ),
                                      );
                                    }
                                    return null;
                                  },
                                ),
                                controller: FixedExtentScrollController(
                                  initialItem:
                                      _selectedMonth ??
                                      DateTime.now().month - 1,
                                ),
                              ),

                              Positioned(
                                top: 80,
                                // adjust to vertically center
                                left: 0,
                                right: 0,
                                height: 40,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  child: Container(
                    width: 130,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: colors["MediumGrey"]!),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 20,
                          color: colors["CharcoalNavy"],
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _selectedMonth != null
                              ? monthNames[_selectedMonth!]
                              : 'Month',
                          style: GoogleFonts.urbanist(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                // Year Dropdown
                SizedBox(
                  width: 75,
                  height: 32,
                  child: GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (context) {
                          return SizedBox(
                            height: 200,
                            child: Stack(
                              children: [
                                ListWheelScrollView.useDelegate(
                                  itemExtent: 40,
                                  physics: FixedExtentScrollPhysics(),
                                  onSelectedItemChanged: (index) {
                                    setState(() {
                                      // store the selection
                                      _selectedYear = years[index];
                                    });
                                  },
                                  childDelegate: ListWheelChildBuilderDelegate(
                                    builder: (context, index) {
                                      if (index >= 0 && index < years.length) {
                                        return Center(
                                          child: Text(
                                            years[index].toString(),
                                            style: TextStyle(
                                              fontSize: 18,
                                              color: Colors.black,
                                            ),
                                          ),
                                        );
                                      }
                                      return null;
                                    },
                                  ),
                                  controller: FixedExtentScrollController(
                                    // defaults to latest year
                                    initialItem: _selectedYear != null
                                        ? years.indexOf(_selectedYear!)
                                        : years.length - 1,
                                  ),
                                ),
                                Positioned(
                                  top: 80,
                                  left: 0,
                                  right: 0,
                                  height: 40,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                    child: Container(
                      width: 100,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: colors["MediumGrey"]!),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 20,
                            color: colors["CharcoalNavy"],
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _selectedYear != null
                                ? _selectedYear.toString()
                                : 'Year',
                            style: GoogleFonts.urbanist(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Filter Button
                ElevatedButton(
                  onPressed: () async {
                    if (_selectedMechanic == null) return;

                    final selectedMonth =
                        _selectedMonth ?? DateTime.now().month - 1;
                    final selectedYear = _selectedYear ?? DateTime.now().year;
                    final initialDate = DateTime(
                      selectedYear,
                      selectedMonth + 1,
                      1,
                    );

                    final mechanicJobs = await _jobsController
                        .getJobsByMechanicOnce(
                          mechanicId: _selectedMechanic!.id,
                          month: selectedMonth + 1,
                          year: selectedYear,
                        );

                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (context) => SizedBox(
                        height: 550,
                        child: CalendarWidget(
                          currentDate: initialDate,
                          jobs: mechanicJobs,
                          buildTaskItem: _buildTaskItem,
                          selectedMechanic: _selectedMechanic!,
                        ),
                      ),
                    );
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors["ImperialRed"],
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    minimumSize: Size(80, 32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'View Now / Filter',
                    style: GoogleFonts.notoSans(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Divider(thickness: 2, color: colors["MediumGrey"]),
            const SizedBox(height: 20),

            // Mechanic's Schedule Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${_selectedMechanic?.mechanicName ?? 'Mechanic'}'s schedule",
                  style: GoogleFonts.urbanist(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: colors["CharcoalNavy"],
                  ),
                ),

                Container(
                  width: 150,
                  height: 35,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors["MediumGrey"]!),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: DropdownButton<String>(
                    value: _selectedStatus ?? 'All',
                    items: statusOptions.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedStatus = value;
                      });
                    },
                    isExpanded: true,
                    underline: const SizedBox(),
                    icon: Icon(
                      Icons.keyboard_arrow_down,
                      color: colors["RichDimmBlue"],
                    ),
                    hint: Text(
                      'Status',
                      style: GoogleFonts.urbanist(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (_selectedMechanic?.contactNum != null)
              Row(
                children: [
                  Icon(Icons.phone, size: 16, color: colors["CharcoalNavy"]),
                  const SizedBox(width: 6),
                  Text(
                    _selectedMechanic!.contactNum,
                    style: GoogleFonts.urbanist(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: colors["CharcoalNavy"]!.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 16),

            if (_selectedMechanic?.email.isNotEmpty ?? false)
              Row(
                children: [
                  Icon(Icons.email, size: 16, color: colors["CharcoalNavy"]),
                  const SizedBox(width: 6),
                  Text(
                    _selectedMechanic!.email,
                    style: GoogleFonts.urbanist(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: colors["CharcoalNavy"]!.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 16),

            _selectedMechanic == null
                ? const Center(
                    child: Text("Select a mechanic to view schedule"),
                  )
                : StreamBuilder<List<Jobs>>(
                    stream: _jobsController.getJobsByMechanic(
                      mechanicId: _selectedMechanic!.id,
                      month: _selectedMonth! + 1,
                      year: _selectedYear!,
                    ),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      }

                      final jobs = snapshot.data ?? [];
                      if (jobs.isEmpty) {
                        return const Center(child: Text('No jobs found'));
                      }

                      final filteredJobs =
                          (_selectedStatus == null || _selectedStatus == 'All')
                          ? jobs
                          : jobs.where((job) {
                              // Normalize status from Firebase
                              String jobStatus = job.jobStatus;
                              if (jobStatus.toLowerCase() == 'in progress') {
                                jobStatus = 'Progressing';
                              }
                              return jobStatus.toLowerCase() ==
                                  _selectedStatus!.toLowerCase();
                            }).toList();

                      if (filteredJobs.isEmpty) {
                        return const Center(child: Text('No jobs found'));
                      }

                      final groupedJobs = _groupJobsByDate(filteredJobs);

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: groupedJobs.entries.map((entry) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Date Header
                              Container(
                                width: double.infinity,
                                color: Colors.grey.shade400,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                child: Text(
                                  entry.key,
                                  style: GoogleFonts.urbanist(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              // Jobs under that date
                              ...entry.value.map(
                                (job) => FutureBuilder<Map<String, dynamic>>(
                                  future: _serviceController.fetchServiceBundle(
                                    job.serviceId,
                                  ),
                                  builder: (context, snapshot) {
                                    if (!snapshot.hasData) {
                                      return SizedBox.shrink();
                                    }
                                    final serviceData =
                                        snapshot.data!['service'] ?? {};
                                    return _buildTaskItem(job, serviceData);
                                  },
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                          );
                        }).toList(),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildMechanicProfile(String profileImg, String name) {
    return Column(
      children: [
        SizedBox(height: 8),
        CircleAvatar(radius: 40, backgroundImage: AssetImage(profileImg)),
        SizedBox(height: 8),
        Text(name),
      ],
    );
  }

  // Group jobs by date
  Map<String, List<Jobs>> _groupJobsByDate(List<Jobs> jobs) {
    final Map<String, List<Jobs>> grouped = {};
    for (var job in jobs) {
      final dateKey = DateFormat(
        'dd MMMM yyyy, EEEE',
      ).format(job.assignDateTime);
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(job);
    }
    return grouped;
  }

  String _toTitleCase(String text) {
    if (text.isEmpty) return text;
    return text
        .split(' ')
        .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }

  Widget _buildTaskItem(Jobs job, Map<String, dynamic> serviceData) {
    final serviceType = _toTitleCase(
      serviceData['serviceType'] ?? 'Unknown Service',
    );
    final timeStr = DateFormat('h:mm a').format(job.assignDateTime);

    // Get the job description from service data
    final jobDescription = serviceData['remarks'] ?? '';
    // Get the reported date from service data
    final serviceDate = (serviceData['serviceDate'] as Timestamp?)?.toDate();

    Color statusColor;
    Color backgroundColor;
    Color borderColor;

    switch (job.jobStatus) {
      case 'Pending':
        statusColor = Colors.red;
        backgroundColor = Color(0xFFFFF2F2);
        borderColor = Color(0xFFEA9CA1);
        break;
      case 'Progressing':
        statusColor = Colors.orange;
        backgroundColor = Color(0xFFFFFCF0);
        borderColor = Color(0xFFFFD966);
        break;
      case 'Done':
        statusColor = Colors.green;
        backgroundColor = Color(0xFFF0FFED);
        borderColor = Color(0xFF93DDB3);
        break;
      default:
        statusColor = Colors.grey;
        backgroundColor = Colors.grey.shade200;
        borderColor = Colors.grey.shade400;
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$timeStr\n$serviceType',
            style: GoogleFonts.urbanist(fontSize: 14, color: Colors.black),
          ),
          GestureDetector(
            onTap: () {
              // Create updated job with complete information
              final updatedJob = job.copyWith(
                jobType: serviceType,
                jobDescription: jobDescription,
                reportedDateTime: serviceDate,
              );

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => WSJobLogWidget(job: updatedJob),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                job.jobStatus,
                style: GoogleFonts.urbanist(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Calendar Widget
class CalendarWidget extends StatefulWidget {
  final DateTime currentDate;
  final List<Jobs> jobs;
  final Widget Function(Jobs, Map<String, dynamic>) buildTaskItem;
  final Mechanics selectedMechanic;

  const CalendarWidget({
    super.key,
    required this.currentDate,
    required this.jobs,
    required this.buildTaskItem,
    required this.selectedMechanic,
  });

  @override
  State<CalendarWidget> createState() => _CalendarWidgetState();
}

class _CalendarWidgetState extends State<CalendarWidget> {
  late DateTime _currentDate;
  late Map<String, String> _dateStatusMap;

  @override
  void initState() {
    super.initState();
    _currentDate = widget.currentDate;

    _dateStatusMap = {};

    for (var job in widget.jobs) {
      final dateKey = DateFormat('yyyy-MM-dd').format(job.assignDateTime);
      // fallback
      final status = job.jobStatus;

      if (_dateStatusMap.containsKey(dateKey)) {
        // Keep higher priority (Pending > Progressing > Done)
        final existing = _dateStatusMap[dateKey];
        if (_priority(status) < _priority(existing!)) {
          _dateStatusMap[dateKey] = status;
        }
      } else {
        _dateStatusMap[dateKey] = status;
      }
    }
  }

  int _priority(String status) {
    switch (status.toLowerCase()) {
      case 'Pending':
        return 1;
      case 'Progressing':
        return 2;
      case 'Done':
        return 3;
      default:
        return 4;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        width: 500,
        height: 500,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: const [
            BoxShadow(
              blurRadius: 8,
              color: Color(0x1A000000),
              offset: Offset(0, 2),
            ),
          ],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text(
                "${widget.selectedMechanic.mechanicName}'s Calendar",
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                  fontSize: 18,
                  shadows: [
                    Shadow(
                      color: Colors.grey.withValues(alpha: 0.5),
                      offset: const Offset(1.0, 1.0),
                      blurRadius: 2.0,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(color: Colors.grey[100]),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left_rounded),
                      color: const Color(0xFF233D4A),
                      onPressed: () {
                        setState(() {
                          _currentDate = DateTime(
                            _currentDate.year,
                            _currentDate.month - 1,
                            1,
                          );
                        });
                      },
                    ),
                    Text(
                      '${_getMonthName(_currentDate.month)} ${_currentDate.year}',
                      style: GoogleFonts.urbanist(
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF233D4A),
                        fontSize: 16,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded),
                      color: const Color(0xFF233D4A),
                      onPressed: () {
                        setState(() {
                          _currentDate = DateTime(
                            _currentDate.year,
                            _currentDate.month + 1,
                            1,
                          );
                        });
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildWeekDay('Mon'),
                  _buildWeekDay('Tue'),
                  _buildWeekDay('Wed'),
                  _buildWeekDay('Thu'),
                  _buildWeekDay('Fri'),
                  _buildWeekDay('Sat'),
                  _buildWeekDay('Sun'),
                ],
              ),
              Expanded(
                child: GridView.builder(
                  padding: EdgeInsets.zero,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 1,
                    childAspectRatio: 0.7,
                  ),
                  itemCount: 42, // 6 weeks * 7 days
                  itemBuilder: (context, index) {
                    return _buildDayItem(index);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeekDay(String day) {
    return Text(
      day,
      textAlign: TextAlign.center,
      style: GoogleFonts.urbanist(
        fontWeight: FontWeight.w500,
        color: const Color(0xFF969A9E),
        fontSize: 12,
      ),
    );
  }

  Widget _buildDayItem(int index) {
    final firstDayOfMonth = DateTime(_currentDate.year, _currentDate.month, 1);
    final firstWeekday = firstDayOfMonth.weekday;
    final dayOffset = index - firstWeekday + 1;
    final day = DateTime(_currentDate.year, _currentDate.month, dayOffset);

    final isCurrentMonth = day.month == _currentDate.month;
    final dateKey = DateFormat('yyyy-MM-dd').format(day);

    Color? circleColor;

    if (_dateStatusMap.containsKey(dateKey)) {
      switch (_dateStatusMap[dateKey]?.toLowerCase()) {
        case 'pending':
          circleColor = colors["VibrantRed"];
          break;
        case 'progressing':
        case 'in progress':
          circleColor = colors["VibrantOrange"];
          break;
        case 'done':
          circleColor = colors["VibrantGreen"];
          break;
      }
    }

    return GestureDetector(
      onTap: () {
        // Only respond if the date is in current month
        if (!isCurrentMonth) return;

        // Filter jobs for this day
        final jobsOnThisDay = widget.jobs
            .where(
              (job) =>
                  DateFormat('yyyy-MM-dd').format(job.assignDateTime) ==
                  dateKey,
            )
            .toList();

        if (jobsOnThisDay.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("No jobs on this day"),
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.only(
                bottom:
                    MediaQuery.of(context).size.height * 0.6, // raise snackbar
              ),
              duration: Duration(seconds: 2),
            ),
          );
          return;
        }

        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (context) {
            return Container(
              height: 550,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    DateFormat('dd MMMM yyyy, EEEE').format(day),
                    style: GoogleFonts.urbanist(
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount: jobsOnThisDay.length,
                      itemBuilder: (context, index) {
                        final job = jobsOnThisDay[index];
                        return FutureBuilder<Map<String, dynamic>>(
                          future: VehicleServiceController().fetchServiceBundle(
                            job.serviceId,
                          ),
                          builder: (context, snapshot) {
                            final serviceData = Map<String, dynamic>.from(
                              snapshot.data?['service'] ?? {},
                            );

                            // Get service data for complete job information
                            final serviceType =
                                serviceData['serviceType'] ?? 'Unknown Service';
                            final jobDescription = serviceData['remarks'] ?? '';
                            final serviceDate =
                                (serviceData['serviceDate'] as Timestamp?)
                                    ?.toDate();

                            // Create updated job with complete information
                            final updatedJob = job.copyWith(
                              jobType: serviceType,
                              jobDescription: jobDescription,
                              reportedDateTime: serviceDate,
                            );

                            return widget.buildTaskItem(
                              updatedJob,
                              serviceData,
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: circleColor ?? Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Align(
          alignment: Alignment.center,
          child: Text(
            '${day.day}',
            textAlign: TextAlign.center,
            style: GoogleFonts.urbanist(
              color: circleColor != null
                  ? Colors.white
                  : (isCurrentMonth ? Colors.black : Colors.grey),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    switch (month) {
      case 1:
        return 'January';
      case 2:
        return 'February';
      case 3:
        return 'March';
      case 4:
        return 'April';
      case 5:
        return 'May';
      case 6:
        return 'June';
      case 7:
        return 'July';
      case 8:
        return 'August';
      case 9:
        return 'September';
      case 10:
        return 'October';
      case 11:
        return 'November';
      case 12:
        return 'December';
      default:
        return '';
    }
  }
}
