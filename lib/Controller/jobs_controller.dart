import 'package:cloud_firestore/cloud_firestore.dart';
import '../Model/jobs_model.dart';

class JobsController {
  final CollectionReference _jobsCollection = FirebaseFirestore.instance
      .collection('jobs');

  // All jobs
  Stream<List<Jobs>> getJobsStream() {
    return _jobsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Jobs.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // Jobs assigned to a specific mechanic for a specific month/year
  Stream<List<Jobs>> getJobsByMechanic({
    required String mechanicId,
    required int month,
    required int year,
  }) {
    return _jobsCollection.snapshots().map((snapshot) {
      return snapshot.docs
          .map(
            (doc) =>
                Jobs.fromFirestore(doc.data() as Map<String, dynamic>, doc.id),
          )
          .where(
            (job) =>
                job.mechanicsId.contains(mechanicId) &&
                job.assignDateTime.month == month &&
                job.assignDateTime.year == year,
          )
          .toList();
    });
  }

  // Jobs without any mechanic assigned (pending)
  Stream<List<Jobs>> getPendingJobs() {
    return FirebaseFirestore.instance
        .collection('jobs')
        .where('jobStatus', isEqualTo: 'Pending')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) {
                final data = doc.data();
                return Jobs.fromFirestore(data, doc.id);
              })
              .where((job) {
                return job.mechanicsId.isEmpty ||
                    job.mechanicsId.every((e) => e.trim().isEmpty);
              })
              .toList();
        });
  }

  Future<List<Jobs>> getJobsByMechanicOnce({
    required String mechanicId,
    required int month,
    required int year,
  }) async {
    final snapshot = await _jobsCollection.get(); // get all jobs once
    final jobs = snapshot.docs
        .map(
          (doc) =>
              Jobs.fromFirestore(doc.data() as Map<String, dynamic>, doc.id),
        )
        .where(
          (job) =>
              job.mechanicsId.contains(mechanicId) &&
              job.assignDateTime.month == month &&
              job.assignDateTime.year == year,
        )
        .toList();
    return jobs;
  }
}
