import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_flow/View/schedule/doneLog.dart';
import 'package:flutter_flow/View/schedule/pendingLog.dart';
import 'package:flutter_flow/View/schedule/progressingLog.dart';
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
  final List<int> years = [for (var y = 2023; y <= DateTime.now().year; y++) y];
  DateTime _currentDate = DateTime.now();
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

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: mechanics.map((mechanic) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedMechanic =
                                  mechanic; // set the selected mechanic
                            });
                          },
                          child: _buildMechanicProfile(
                            mechanic.profileImg,
                            mechanic.mechanicName,
                          ),
                        ),
                      );
                    }).toList(),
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
                        return Container(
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
                                    color: Colors.grey.withOpacity(0.2),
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
                Container(
                  width: 100,
                  height: 32,
                  child: GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (context) {
                          return Container(
                            height: 200,
                            child: Stack(
                              children: [
                                ListWheelScrollView.useDelegate(
                                  itemExtent: 40,
                                  physics: FixedExtentScrollPhysics(),
                                  onSelectedItemChanged: (index) {
                                    setState(() {
                                      _selectedYear =
                                          years[index]; // <--- store selection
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
                                    initialItem: _selectedYear != null
                                        ? years.indexOf(_selectedYear!)
                                        : years.length -
                                              1, // defaults to latest year
                                  ),
                                ),
                                Positioned(
                                  top: 80,
                                  left: 0,
                                  right: 0,
                                  height: 40,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withOpacity(0.2),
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
                  onPressed: () {
                    // Determine which date to show in calendar
                    final selectedMonth =
                        _selectedMonth ?? DateTime.now().month - 1;
                    final selectedYear = _selectedYear ?? DateTime.now().year;

                    // Create a DateTime object for the first day of the selected month/year
                    final initialDate = DateTime(
                      selectedYear,
                      selectedMonth + 1,
                      1,
                    );

                    // Show calendar bottom sheet with the chosen month/year
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (context) => Container(
                        height: 550,
                        child: CalendarWidget(currentDate: initialDate),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors["ImperialRed"],
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Filter',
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
                    value: _selectedStatus,
                    items: const [
                      DropdownMenuItem(
                        value: 'Pending',
                        child: Text('Pending'),
                      ),
                      DropdownMenuItem(
                        value: 'In Progress',
                        child: Text('In Progress'),
                      ),
                      DropdownMenuItem(value: 'Done', child: Text('Done')),
                    ],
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
                      if (jobs.isEmpty)
                        return const Center(child: Text('No jobs found'));

                      return Column(
                        children: jobs
                            .map((job) => _buildTaskItem(job))
                            .toList(),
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

  Widget _buildTaskItem(Jobs job) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _serviceController.fetchServiceBundle(job.serviceId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        }

        final serviceData = snapshot.data?['service'] ?? {};
        final serviceType = serviceData['serviceType'] ?? 'Unknown Service';

        final status = job.jobStatus;
        final time =
            "${job.assignDateTime.hour}:${job.assignDateTime.minute.toString().padLeft(2, '0')}";

        Color statusColor = Colors.grey;
        Color backgroundColor = Colors.grey.shade200;
        Color borderColor = Colors.grey.shade400;

        switch (status) {
          case 'Pending':
            statusColor = Colors.red;
            backgroundColor = Color(0xFFFFF2F2);
            borderColor = Color(0xFFEA9CA1);
            break;
          case 'In Progress':
            statusColor = Colors.orange;
            backgroundColor = Color(0xFFFFFCF0);
            borderColor = Color(0xFFFFD966);
            break;
          case 'Done':
            statusColor = Colors.green;
            backgroundColor = Color(0xFFF0FFED);
            borderColor = Color(0xFF93DDB3);
            break;
        }

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Display full assigned date and time
                  Text(
                    DateFormat(
                      'EEE, dd MMM yyyy – HH:mm',
                    ).format(job.assignDateTime),
                    style: GoogleFonts.urbanist(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: colors["CharcoalNavy"],
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Display service type
                  Text(
                    serviceType,
                    style: GoogleFonts.urbanist(
                      fontSize: 14,
                      color: colors["CharcoalNavy"],
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () {
                  if (status == 'In Progress') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WSProgressingLogWidget(job: job),
                      ),
                    );
                  } else if (status == 'Done') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WSDoneLogWidget(job: job),
                      ),
                    );
                  } else if (status == 'Pending') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WSPendingLogWidget(job: job),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: statusColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  status,
                  style: GoogleFonts.notoSans(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Calendar Widget
class CalendarWidget extends StatefulWidget {
  final DateTime currentDate;

  const CalendarWidget({super.key, required this.currentDate});

  @override
  State<CalendarWidget> createState() => _CalendarWidgetState();
}

class _CalendarWidgetState extends State<CalendarWidget> {
  late DateTime _currentDate;

  @override
  void initState() {
    super.initState();
    _currentDate = widget.currentDate;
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
                'Mike\'s Working Log',
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                  fontSize: 18,
                  shadows: [
                    Shadow(
                      color: Colors.grey.withOpacity(0.5),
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
    // Calculate the day based on the index
    final firstDayOfMonth = DateTime(_currentDate.year, _currentDate.month, 1);
    final firstWeekday = firstDayOfMonth.weekday;
    final dayOffset = index - firstWeekday + 1;
    final day = DateTime(_currentDate.year, _currentDate.month, dayOffset);

    // Check if this day is in the current month
    final isCurrentMonth = day.month == _currentDate.month;

    // Special styling for specific days (28th and 29th)
    Color backgroundColor = Colors.transparent;
    Color textColor = isCurrentMonth
        ? const Color(0xFF233D4A)
        : const Color(0xFFA7B1B5);
    BoxDecoration decoration = BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(16),
    );

    // if (isCurrentMonth) {
    //   if (day.day == 28) {
    //     decoration = BoxDecoration(
    //       color: colors["VibrantOrange"],
    //       shape: BoxShape.circle,
    //     );
    //     textColor = Colors.white;
    //   } else if (day.day == 29) {
    //     decoration = BoxDecoration(
    //       color: colors["VibrantRed"],
    //       shape: BoxShape.circle,
    //     );
    //     textColor = Colors.white;
    //   }
    // }

    return Container(
      decoration: decoration,
      child: Align(
        alignment: Alignment.center,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            '${day.day}',
            textAlign: TextAlign.center,
            style: GoogleFonts.urbanist(color: textColor, fontSize: 14),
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
