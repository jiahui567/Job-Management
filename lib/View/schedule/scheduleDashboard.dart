import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../Controller/jobs_controller.dart';
import '../../Model/jobs_model.dart';
import 'assignJob.dart';
import 'colouring.dart';
import 'jobDetails.dart';
import 'jobLogs.dart';
import 'scheduleWorkload.dart';

class ScheduleDashboard extends StatefulWidget {
  const ScheduleDashboard({super.key});

  @override
  State<ScheduleDashboard> createState() => _ScheduleDashboardState();
}

class _ScheduleDashboardState extends State<ScheduleDashboard> {
  String selectedStatus = 'All';
  final List<String> statusOptions = ['All', 'Pending', 'Progressing', 'Done'];
  DateTime? selectedDate;

  String toTitleCase(String text) {
    if (text.isEmpty) return '';
    return text
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? ''
              : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  Future<List<Map<String, dynamic>>> _getServicesDataForJobs(
    List<Jobs> jobs,
  ) async {
    List<Map<String, dynamic>> servicesData = [];

    for (var job in jobs) {
      if (job.serviceId.isNotEmpty) {
        try {
          final serviceDoc = await FirebaseFirestore.instance
              .collection('services')
              .doc(job.serviceId)
              .get();

          if (serviceDoc.exists) {
            servicesData.add({
              'serviceId': job.serviceId,
              'serviceDate': serviceDoc.data()?['serviceDate'],
            });
          }
        } catch (e) {
          print('Error fetching service data for job ${job.id}: $e');
        }
      }
    }

    return servicesData;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors["Ghost"],
      appBar: AppBar(
        backgroundColor: colors["RichDimmBlue"],
        automaticallyImplyLeading: false,
        title: Text(
          'Work Scheduler',
          style: GoogleFonts.notoSans(
            color: colors["FloralWhite"],
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Mechanics Workload Section
              Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Mechanics Workload',
                          style: GoogleFonts.notoSans(
                            color: Colors.black,
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ScheduleWorkloadWidget(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors["CharcoalNavy"],
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'Manage',
                            style: GoogleFonts.notoSans(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),

                    // Pending Assign Job section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Pending Assign Jobs',
                          style: GoogleFonts.notoSans(
                            color: Colors.black,
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          children: [
                            if (selectedDate != null)
                              IconButton(
                                icon: Icon(
                                  Icons.clear,
                                  color: colors['CharcoalNavy'],
                                ),
                                onPressed: () {
                                  setState(() {
                                    selectedDate = null;
                                  });
                                },
                              ),
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colors['GrayBlue']!.withAlpha(
                                  204,
                                ), // alpha: 0.8
                              ),
                              child: IconButton(
                                icon: Icon(
                                  Icons.filter_alt,
                                  color: colors['CharcoalNavy'],
                                ),
                                onPressed: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime(2000),
                                    lastDate: DateTime(2100),
                                  );
                                  if (picked != null) {
                                    setState(() {
                                      selectedDate = picked;
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    SizedBox(height: 16),

                    // Pending Job
                    // Pending Job
                    StreamBuilder<List<Jobs>>(
                      stream: JobsController().getPendingJobs(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return Text('Error loading pending jobs');
                        }
                        if (!snapshot.hasData) {
                          return Center(child: CircularProgressIndicator());
                        }

                        List<Jobs> pendingJobs = snapshot.data!;

                        return FutureBuilder<List<Map<String, dynamic>>>(
                          future: _getServicesDataForJobs(pendingJobs),
                          builder: (context, servicesSnapshot) {
                            if (!servicesSnapshot.hasData) {
                              return Center(child: CircularProgressIndicator());
                            }

                            List<Jobs> jobsWithServiceData = [];
                            final servicesData = servicesSnapshot.data!;

                            for (var job in pendingJobs) {
                              final serviceData = servicesData.firstWhere(
                                (data) => data['serviceId'] == job.serviceId,
                                orElse: () => {},
                              );

                              if (serviceData.isNotEmpty) {
                                final serviceDate =
                                    (serviceData['serviceDate'] as Timestamp?)
                                        ?.toDate();
                                jobsWithServiceData.add(
                                  job.copyWith(reportedDateTime: serviceDate),
                                );
                              } else {
                                jobsWithServiceData.add(job);
                              }
                            }

                            // Filter by selected date if one is selected
                            if (selectedDate != null) {
                              jobsWithServiceData = jobsWithServiceData.where((
                                job,
                              ) {
                                if (job.reportedDateTime == null) return false;

                                final jobDate = DateTime(
                                  job.reportedDateTime!.year,
                                  job.reportedDateTime!.month,
                                  job.reportedDateTime!.day,
                                );

                                final selected = DateTime(
                                  selectedDate!.year,
                                  selectedDate!.month,
                                  selectedDate!.day,
                                );

                                return jobDate.isAtSameMomentAs(selected);
                              }).toList();
                            }

                            if (jobsWithServiceData.isEmpty) {
                              return Center(
                                child: Text(
                                  selectedDate != null
                                      ? 'No pending jobs on ${DateFormat('dd/MM/yyyy').format(selectedDate!)}'
                                      : 'No pending jobs',
                                  style: TextStyle(fontSize: 16),
                                ),
                              );
                            }

                            return Column(
                              children: jobsWithServiceData.map((job) {
                                final serviceId = job.serviceId;
                                if (serviceId.toString().isEmpty) {
                                  return SizedBox(); // skip this
                                }
                                return FutureBuilder<DocumentSnapshot>(
                                  future: FirebaseFirestore.instance
                                      .collection('services')
                                      .doc(job.serviceId)
                                      .get(),
                                  builder: (context, serviceSnapshot) {
                                    if (!serviceSnapshot.hasData) {
                                      return SizedBox(
                                        height: 100,
                                        child: Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      );
                                    }

                                    final serviceData =
                                        serviceSnapshot.data!.data()
                                            as Map<String, dynamic>?;
                                    final serviceType = toTitleCase(
                                      serviceData?['serviceType'] ?? '-',
                                    );
                                    final vehicleId =
                                        serviceData?['vehicleId'] ?? '';
                                    final remarks =
                                        serviceData?['remarks'] ?? '';

                                    return FutureBuilder<DocumentSnapshot>(
                                      future: FirebaseFirestore.instance
                                          .collection('vehicles')
                                          .doc(vehicleId)
                                          .get(),
                                      builder: (context, vehicleSnapshot) {
                                        if (!vehicleSnapshot.hasData) {
                                          return SizedBox(
                                            height: 100,
                                            child: Center(
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                          );
                                        }

                                        final vehicleData =
                                            vehicleSnapshot.data!.data()
                                                as Map<String, dynamic>?;
                                        final plateNumber =
                                            vehicleData?['plateNumber'] ?? '-';
                                        final brand = toTitleCase(
                                          vehicleData?['brand'] ?? '-',
                                        );
                                        final model = toTitleCase(
                                          vehicleData?['model'] ?? '-',
                                        );

                                        final serviceDate =
                                            (serviceData?['serviceDate']
                                                    as Timestamp?)
                                                ?.toDate();

                                        final vehicleDisplay = '$brand $model';
                                        final jobWithDetails = job.copyWith(
                                          title: serviceType,
                                          vehicleModel: vehicleDisplay,
                                          carPlate: plateNumber,
                                          jobType: serviceType,
                                          jobDescription: remarks,
                                          reportedDateTime:
                                              serviceDate ??
                                              job.reportedDateTime,
                                        );

                                        final formattedDate =
                                            jobWithDetails.reportedDateTime !=
                                                null
                                            ? DateFormat(
                                                'dd/MM/yyyy || hh:mm a',
                                              ).format(
                                                jobWithDetails
                                                    .reportedDateTime!,
                                              )
                                            : 'N/A';

                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 12.0,
                                          ),
                                          child: _buildJobCard(
                                            title: jobWithDetails.title,
                                            vehicle:
                                                '${jobWithDetails.vehicleModel} - ${jobWithDetails.carPlate}',
                                            mechanic: 'Not Assigned',
                                            date: formattedDate,
                                            job: jobWithDetails,
                                          ),
                                        );
                                      },
                                    );
                                  },
                                );
                              }).toList(),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Job Logs Section
              Container(
                color: colors["Ghost"],
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Job Logs',
                          style: GoogleFonts.notoSans(
                            color: Colors.black,
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 180,
                              height: 40,
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: colors["CulturedWhite2"],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: colors["GrayBlue"]!,
                                  width: 1,
                                ),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: selectedStatus,
                                  isExpanded: true,
                                  items: statusOptions.map((status) {
                                    return DropdownMenuItem(
                                      value: status,
                                      child: Text(status),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      selectedStatus = value!;
                                    });
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 20),

                    // Dynamic Job Logs
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('jobs')
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return Text('Error loading jobs');
                        }
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return Center(
                            child: Text(
                              'No jobs found',
                              style: TextStyle(fontSize: 16),
                            ),
                          );
                        }

                        final jobDocs = snapshot.data!.docs.where((jobDoc) {
                          final jobData = jobDoc.data() as Map<String, dynamic>;
                          final mechanics = List<String>.from(
                            jobData['mechanicsId'] ?? [],
                          );
                          final hasMechanics =
                              mechanics.isNotEmpty &&
                              mechanics.any((e) => e.trim().isNotEmpty);

                          if (!hasMechanics)
                            return false; // skip if no mechanic assigned

                          if (selectedStatus == 'All') return true;
                          return jobData['jobStatus'] == selectedStatus;
                        }).toList();

                        return Column(
                          children: jobDocs.map((jobDoc) {
                            final jobData =
                                jobDoc.data() as Map<String, dynamic>;
                            final jobId = jobDoc.id;

                            final serviceId = (jobData['serviceId'] ?? '')
                                .toString()
                                .trim();
                            if (serviceId.isEmpty) {
                              return SizedBox();
                            }

                            // Fetch Service data for each job
                            return FutureBuilder<DocumentSnapshot>(
                              future: FirebaseFirestore.instance
                                  .collection('services')
                                  .doc(serviceId)
                                  .get(),
                              builder: (context, serviceSnapshot) {
                                if (!serviceSnapshot.hasData) {
                                  return SizedBox(
                                    height: 100,
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                }

                                final serviceData =
                                    serviceSnapshot.data!.data()
                                        as Map<String, dynamic>?;

                                final baseJob = Jobs.fromFirestore(
                                  jobData,
                                  jobId,
                                );

                                final job = baseJob.copyWith(
                                  title: serviceData != null
                                      ? toTitleCase(
                                          serviceData['serviceType'] ?? '-',
                                        )
                                      : '-',
                                  jobType: serviceData != null
                                      ? toTitleCase(
                                          serviceData['serviceType'] ?? '-',
                                        )
                                      : null,
                                );

                                Color statusColor;
                                if (job.jobStatus == 'Pending') {
                                  statusColor = colors["PureRed"]!;
                                } else if (job.jobStatus == 'Progressing') {
                                  statusColor = colors["VibrantOrange"]!;
                                } else {
                                  statusColor = colors["VibrantGreen"]!;
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16.0),
                                  child: _buildLogCard(
                                    job: job,
                                    statusColor: statusColor,
                                  ),
                                );
                              },
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJobCard({
    required Jobs job,
    required String title,
    required String vehicle,
    required String mechanic,
    required String date,
  }) {
    bool isVehicleArrived = job.vehArrivalCheck;

    // Check if the reported date is today or in the past
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final reportedDate = job.reportedDateTime != null
        ? DateTime(
            job.reportedDateTime!.year,
            job.reportedDateTime!.month,
            job.reportedDateTime!.day,
          )
        : null;

    final canCheckVehicleArrival =
        reportedDate != null &&
        (reportedDate.isBefore(today) || reportedDate.isAtSameMomentAs(today));

    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: colors["FloralWhite"],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors["CharcoalNavy"]!, width: 1),
        ),
        padding: EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.notoSans(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Vehicle ID: $vehicle',
                    style: GoogleFonts.notoSans(
                      color: colors["CharcoalNavy"],
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Mechanic: $mechanic',
                    style: GoogleFonts.notoSans(
                      color: colors["PureRed"],
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Reported (Service Date) on: $date',
                    style: GoogleFonts.notoSans(
                      color: colors["CharcoalNavy"],
                      fontSize: 12,
                    ),
                  ),
                  SizedBox(height: 4),

                  StatefulBuilder(
                    builder: (context, setStateCheckbox) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 0),
                        child: Row(
                          children: [
                            Transform.scale(
                              scale: 0.8,
                              child: Checkbox(
                                value: isVehicleArrived,
                                onChanged: canCheckVehicleArrival
                                    ? (value) async {
                                        if (value == true) {
                                          await FirebaseFirestore.instance
                                              .collection('jobs')
                                              .doc(job.id)
                                              .update({
                                                'vehArrivalCheck': true,
                                              });

                                          setStateCheckbox(() {
                                            isVehicleArrived = true;
                                          });
                                        }
                                      }
                                    : null,
                                // Disable if not today or past date
                                activeColor: colors["VibrantGreen"],
                                visualDensity: VisualDensity(horizontal: -4),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                            SizedBox(width: 4),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Vehicle arrival',
                                  style: GoogleFonts.notoSans(
                                    color: isVehicleArrived
                                        ? colors["VibrantGreen"]
                                        : colors["CharcoalNavy"],
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (!canCheckVehicleArrival &&
                                    reportedDate != null)
                                  Text(
                                    'Only Available on ${DateFormat('dd/MM/yyyy').format(reportedDate)}',
                                    style: GoogleFonts.notoSans(
                                      color: colors["VibrantOrange"],
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: isVehicleArrived
                      ? () async {
                          final serviceDoc = await FirebaseFirestore.instance
                              .collection('services')
                              .doc(job.serviceId)
                              .get();
                          final remarks = serviceDoc.exists
                              ? serviceDoc['remarks'] ?? ''
                              : '';
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => WSAssignJobWidget(
                                jobId: job.id,
                                vehicleModel: job.vehicleModel,
                                carPlate: job.carPlate,
                                jobType: job.jobType,
                                jobDescription: remarks,
                              ),
                            ),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isVehicleArrived
                        ? colors["ImperialRed"]
                        : colors["MediumGrey"],
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: Size(78, 32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: Text(
                    'Assign',
                    style: GoogleFonts.notoSans(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WSJobDetailsWidget(job: job),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors["MediumGrey"],
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: Size(78, 32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: Text(
                    'See More',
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
        ),
      ),
    );
  }

  Widget _buildLogCard({required Jobs job, required Color? statusColor}) {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: colors["FloralWhite"],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors["CharcoalNavy"]!, width: 1),
        ),
        child: Row(
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/images/defaultJob.jpeg',
                  width: 90,
                  height: 90,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: colors["MediumGrey"],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.image_not_supported,
                        color: Colors.white,
                        size: 40,
                      ),
                    );
                  },
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      style: GoogleFonts.notoSans(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4),

                    // Vehicle
                    FutureBuilder<DocumentSnapshot>(
                      future: FirebaseFirestore.instance
                          .collection('services')
                          .doc(job.serviceId)
                          .get(),
                      builder: (context, serviceSnapshot) {
                        if (!serviceSnapshot.hasData) {
                          return Text('Vehicle: Loading...');
                        }

                        final serviceData =
                            serviceSnapshot.data!.data()
                                as Map<String, dynamic>?;
                        final vehicleId = serviceData?['vehicleId'] ?? '';

                        if (vehicleId.isEmpty) {
                          return Text('Vehicle: Not Available');
                        }

                        return FutureBuilder<DocumentSnapshot>(
                          future: FirebaseFirestore.instance
                              .collection('vehicles')
                              .doc(vehicleId)
                              .get(),
                          builder: (context, vehicleSnapshot) {
                            if (!vehicleSnapshot.hasData) {
                              return Text('Vehicle: Loading...');
                            }

                            final vehicleData =
                                vehicleSnapshot.data!.data()
                                    as Map<String, dynamic>?;
                            final brand = toTitleCase(
                              vehicleData?['brand'] ?? 'Unknown',
                            );
                            final model = toTitleCase(
                              vehicleData?['model'] ?? 'Unknown',
                            );
                            final plateNumber =
                                vehicleData?['plateNumber'] ?? 'Unknown';

                            return Text(
                              '$brand $model - $plateNumber',
                              style: GoogleFonts.notoSans(
                                color: colors["RichTealBlue"],
                                fontSize: 14,
                              ),
                            );
                          },
                        );
                      },
                    ),
                    SizedBox(height: 8),

                    // Mechanics section (handle multiple)
                    if (job.mechanicsId.isEmpty)
                      Text('Mechanic: Not Assigned')
                    else
                      FutureBuilder<List<DocumentSnapshot>>(
                        future: Future.wait(
                          job.mechanicsId.map(
                            (id) => FirebaseFirestore.instance
                                .collection('mechanics')
                                .doc(id)
                                .get(),
                          ),
                        ),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return Text('Mechanic: Loading...');
                          }
                          final docs = snapshot.data!;
                          final names = docs
                              .map((doc) {
                                final data =
                                    doc.data() as Map<String, dynamic>?;
                                return toTitleCase(
                                  data?['mechanicName'] ?? 'Unknown',
                                );
                              })
                              .join(", ");
                          return Text(
                            'Mechanic: $names',
                            style: GoogleFonts.notoSans(
                              color: colors["DarkDimmRed"],
                              fontSize: 14,
                            ),
                          );
                        },
                      ),

                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(
                          Icons.radio_button_checked,
                          color: statusColor,
                          size: 24,
                        ),
                        SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () {
                            if (job.jobStatus == 'Pending' ||
                                job.jobStatus == 'Progressing' ||
                                job.jobStatus == 'Done') {
                              // Fetch service data to get complete job information
                              FirebaseFirestore.instance
                                  .collection('services')
                                  .doc(job.serviceId)
                                  .get()
                                  .then((serviceDoc) {
                                    final serviceData =
                                        serviceDoc.data()
                                            as Map<String, dynamic>?;
                                    final remarks =
                                        serviceData?['remarks'] ?? '';
                                    final serviceDate =
                                        (serviceData?['serviceDate']
                                                as Timestamp?)
                                            ?.toDate();

                                    // Create updated job with complete information
                                    final updatedJob = job.copyWith(
                                      jobDescription: remarks,
                                      reportedDateTime: serviceDate,
                                    );

                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            WSJobLogWidget(job: updatedJob),
                                      ),
                                    );
                                  });
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors["MediumGrey"],
                            padding: EdgeInsets.all(8),
                            minimumSize: Size(100, 35),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'View Details',
                            style: GoogleFonts.notoSans(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
