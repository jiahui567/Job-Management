// vehicleService_controller.dart
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import '../Model/vehicleService_model.dart' as vm;
import 'package:mime/mime.dart';
import 'dart:typed_data';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'dart:convert';
class VehicleServiceController {
  final _db = FirebaseFirestore.instance;
  final _services = FirebaseFirestore.instance.collection('services');
  final _spares   = FirebaseFirestore.instance.collection('spare_parts');
  final _jobs = FirebaseFirestore.instance.collection('jobs');
  Future<Uint8List> _readBytes(File file) async {
    return await file.readAsBytes();
  }

  Future<void> addService(
      vm.Service service, {
        String? attachmentB64,
        String? attachmentMime,
        bool decrementStock = false,
      }) async {
    final docRef = _services.doc();
    final jobRef = _jobs.doc();

    // Build service data
    final toSave = service.copyWith();

    final data = toSave.toJson()
      ..remove('attachmentUrl')
      ..['attachmentB64'] = attachmentB64 // nullable
      ..['attachmentMime'] = attachmentMime;

    // Create a job record along with service
    final jobPayload = <String, dynamic>{
      'serviceId': docRef.id,
      'mechanicsId': [],
      'jobStatus': 'Pending',
      'vehArrivalCheck': false,
      'assignDateTime': FieldValue.serverTimestamp(),
      'reassignNotes': '',
    };

    // Batch commit both service and job
    final batch = _db.batch();
    batch.set(docRef, data);
    batch.set(jobRef, jobPayload);

    if (decrementStock) {
      for (final p in service.parts) {
        if (p.sparePartDocId == null) continue;
        final pRef = _spares.doc(p.sparePartDocId);
        batch.update(pRef, {
          'quantity': FieldValue.increment(-p.quantity),
          'totalUsed': FieldValue.increment(p.quantity),
          'lastUsedAt': FieldValue.serverTimestamp(),
        });
      }
    }

    await batch.commit();
  }


  Future<Map<String, dynamic>> fetchServiceBundle(String serviceId) async {
    final svcSnap = await _db.collection('services').doc(serviceId).get();
    if (!svcSnap.exists) {
      throw 'Service not found';
    }

    final service = Map<String, dynamic>.from(svcSnap.data()!);
    Map<String, dynamic>? vehicle;
    Map<String, dynamic>? customer;

    final String? vehicleId = service['vehicleId'] as String?;
    if (vehicleId != null && vehicleId.isNotEmpty) {
      final vehSnap = await _db.collection('vehicles').doc(vehicleId).get();
      if (vehSnap.exists) {
        vehicle = Map<String, dynamic>.from(vehSnap.data()!);

        final String? customerId = vehicle['customerId'] as String?;
        if (customerId != null && customerId.isNotEmpty) {
          final custSnap = await _db.collection('customers').doc(customerId).get();
          if (custSnap.exists) {
            customer = Map<String, dynamic>.from(custSnap.data()!);
          }
        }
      }
    }

    return {
      'serviceId': svcSnap.id,
      'service': service,
      'vehicle': vehicle,
      'customer': customer,
    };
  }
}
