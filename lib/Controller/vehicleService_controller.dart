// vehicleService_controller.dart
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../Model/vehicleService_model.dart' as vm;

class VehicleServiceController {
  final _db = FirebaseFirestore.instance;
  final _services = FirebaseFirestore.instance.collection('services');
  final _spares   = FirebaseFirestore.instance.collection('spare_parts');

  Future<void> addService(
      vm.Service service, {
        File? attachment,
        bool decrementStock = false,
      }) async {

    final docRef = _services.doc();


    String? url;
    if (attachment != null) {
      if (!await attachment.exists()) {
        throw Exception('Attachment file not found: ${attachment.path}');
      }

      final ext = attachment.path.split('.').last.toLowerCase();
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('service_attachments/${service.vehicleId}/${docRef.id}.$ext');

      final metadata = SettableMetadata(contentType: 'image/$ext');

      final taskSnapshot = await storageRef.putFile(attachment, metadata);
      url = await taskSnapshot.ref.getDownloadURL();
    }

    final toSave = (url != null) ? service.copyWith(attachmentUrl: url) : service;

    final batch = _db.batch();

    batch.set(docRef, toSave.toJson());

    if (decrementStock) {
      for (final p in service.parts) {
        if (p.sparePartDocId == null) continue;
        final pRef = _spares.doc(p.sparePartDocId);
        batch.update(pRef, {'quantity': FieldValue.increment(-p.quantity)});
      }
    }

    await batch.commit();
  }
}
