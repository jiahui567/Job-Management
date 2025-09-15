import 'package:cloud_firestore/cloud_firestore.dart';

class Jobs {
  final String id;
  final DateTime assignDateTime;
  final String jobNotes;
  final String jobStatus;
  final String? mechanicsId;
  final String serviceId;

  final String? vehicleModel;
  final String? carPlate;
  final String? jobType;
  final String? jobDescription;
  final String title; // vehicle/service title
  final String? imageUrl;

  Jobs({
    required this.id,
    required this.assignDateTime,
    required this.jobNotes,
    required this.jobStatus,
    this.mechanicsId,
    required this.serviceId,
    required this.title,
    this.imageUrl,
    this.carPlate,
    this.jobType,
    this.jobDescription,
    this.vehicleModel,
  });

  factory Jobs.fromFirestore(Map<String, dynamic> data, String documentId, {String? title, String? imageUrl}) {
    return Jobs(
      id: documentId,
      assignDateTime: data['assignDateTime'] != null
          ? (data['assignDateTime'] as Timestamp).toDate()
          : DateTime.now(),
      jobNotes: data['jobNotes'] ?? '',
      jobStatus: data['jobStatus'] ?? '',
      mechanicsId: data['mechanicsId'],
      serviceId: data['serviceId'] ?? '',
      title: title ?? '-',
      imageUrl: imageUrl,
    );
  }

  Jobs copyWith({
    String? title,
    String? imageUrl,
    String? vehicleModel,
    String? carPlate,
    String? jobType,
    String? jobDescription,
  }) {
    return Jobs(
      id: id,
      assignDateTime: assignDateTime,
      jobNotes: jobNotes,
      jobStatus: jobStatus,
      mechanicsId: mechanicsId,
      serviceId: serviceId,
      title: title ?? this.title,
      imageUrl: imageUrl ?? this.imageUrl,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      carPlate: carPlate ?? this.carPlate,
      jobType: jobType ?? this.jobType,
      jobDescription: jobDescription ?? this.jobDescription,
    );
  }
}