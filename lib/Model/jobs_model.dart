import 'package:cloud_firestore/cloud_firestore.dart';

class Jobs {
  late final Map<String, Map<String, bool>>? stageChecked;

  final String id;
  final DateTime assignDateTime;
  final String jobStatus;
  final List<String> mechanicsId;
  final String serviceId;
  final String reassignNotes;

  final String? vehicleModel;
  final String? carPlate;
  final String? jobType;
  final String? jobDescription;
  final DateTime? reportedDateTime;
  final String title; // vehicle/service type
  final String? imageUrl;
  final bool vehArrivalCheck;


  Jobs({
    required this.id,
    required this.assignDateTime,
    required this.jobStatus,
    required this.mechanicsId,
    required this.serviceId,
    required this.title,
    required this.reassignNotes,
    this.imageUrl,
    this.carPlate,
    this.jobType,
    this.jobDescription,
    this.vehicleModel,
    this.reportedDateTime,
    this.stageChecked,
    this.vehArrivalCheck = false,
  });

  factory Jobs.fromFirestore(
    Map<String, dynamic> data,
    String documentId, {
    String? title,
    String? imageUrl,
  }) {
    DateTime? reportedDateTime;

    // If the service info exists inside the job snapshot
    if (data['service'] != null && data['service']['created_at'] != null) {
      reportedDateTime = (data['service']['created_at'] as Timestamp).toDate();
    }

    Map<String, Map<String, bool>>? stageCheckedMap;
    if (data['stageChecked'] != null) {
      stageCheckedMap = (data['stageChecked'] as Map<String, dynamic>).map((
        stageName,
        stageData,
      ) {
        final map = (stageData as Map<String, dynamic>).map((key, value) {
          // Convert string "True"/"False" to bool
          if (value is String) {
            return MapEntry(key, value.toLowerCase() == 'true');
          } else if (value is bool) {
            return MapEntry(key, value);
          } else {
            return MapEntry(key, false);
          }
        });
        return MapEntry(stageName, map);
      });

    }

    return Jobs(
      id: documentId,
      assignDateTime: data['assignDateTime'] != null
          ? (data['assignDateTime'] as Timestamp).toDate()
          : DateTime.now(),
      jobStatus: data['jobStatus'] ?? '',
      mechanicsId: data['mechanicsId'] is Iterable
          ? List<String>.from(data['mechanicsId'])
          : data['mechanicsId'] != null
          ? [data['mechanicsId'].toString()]
          : <String>[],
      serviceId: data['serviceId'] ?? '',
      // vehicleModel: data['vehicleModel'],
      // carPlate: data['carPlate'],
      // jobType: data['jobType'],
      // jobDescription: null,
      reportedDateTime: reportedDateTime,
      title: title ?? '-',
      imageUrl: imageUrl,
      reassignNotes: data['reassignNotes'],
      stageChecked: stageCheckedMap,
      vehArrivalCheck: data['vehArrivalCheck'] ?? false,
    );
  }

  // Create new instance, passing value
  Jobs copyWith({
    String? title,
    String? imageUrl,
    String? vehicleModel,
    String? carPlate,
    String? jobType,
    String? jobDescription,
    DateTime? reportedDateTime,
    String? id,
    DateTime? assignDateTime,
    String? jobStatus,
    String? serviceId,
    List<String>? mechanicsId,
    String? reassignNotes,
    Map<String, Map<String, bool>>? stageChecked,
    bool? vehArrivalCheck,
  }) {
    return Jobs(
      id: id ?? this.id,
      assignDateTime: assignDateTime ?? this.assignDateTime,
      jobStatus: jobStatus ?? this.jobStatus,
      jobType: jobType ?? this.jobType,
      jobDescription: jobDescription ?? this.jobDescription,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      carPlate: carPlate ?? this.carPlate,
      serviceId: serviceId ?? this.serviceId,
      mechanicsId: mechanicsId ?? this.mechanicsId,
      reportedDateTime: reportedDateTime ?? this.reportedDateTime,
      title: title ?? this.title,
      imageUrl: imageUrl ?? this.imageUrl,
      reassignNotes: reassignNotes ?? this.reassignNotes,
      stageChecked: stageChecked ?? this.stageChecked,
      vehArrivalCheck: vehArrivalCheck ?? this.vehArrivalCheck,
    );
  }
}
