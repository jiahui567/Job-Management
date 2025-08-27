import 'package:cloud_firestore/cloud_firestore.dart';

class VehicleService {
  final String partName;
  final String partId;
  final int quantity;
  final double unitPrice;
  final double lineTotal;
  final String? sparePartDocId;
  final int? stockAtService;

  const VehicleService({
    required this.partName,
    required this.partId,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    this.sparePartDocId,
    this.stockAtService,
  });

  Map<String, dynamic> toJson() => {
    'partName': partName,
    'partId': partId,
    'quantity': quantity,
    'unitPrice': unitPrice,
    'lineTotal': lineTotal,
    'sparePartDocId': sparePartDocId,
    'stockAtService': stockAtService,
  };

  factory VehicleService.fromMap(Map<String, dynamic> m) => VehicleService(
    partName: m['partName'] ?? '',
    partId: m['partId'] ?? '',
    quantity: (m['quantity'] ?? 0) is int
        ? m['quantity']
        : int.tryParse(m['quantity'].toString()) ?? 0,
    unitPrice: (m['unitPrice'] ?? 0.0) is num
        ? (m['unitPrice'] as num).toDouble()
        : double.tryParse(m['unitPrice'].toString()) ?? 0.0,
    lineTotal: (m['lineTotal'] ?? 0.0) is num
        ? (m['lineTotal'] as num).toDouble()
        : double.tryParse(m['lineTotal'].toString()) ?? 0.0,
    sparePartDocId: m['sparePartDocId'],
    stockAtService: m['stockAtService'],
  );
}

class Service {
  final String vehicleId;
  final String serviceType;
  final DateTime serviceDate;
  final int mileage;
  final String remarks;
  final List<VehicleService> parts;
  final String mechanical;

  final double partsTotal;
  final double taxRate;
  final double taxAmount;
  final double grandTotal;

  final String? attachmentUrl; // set by controller if you pass a file

  const Service({
    required this.vehicleId,
    required this.serviceType,
    required this.serviceDate,
    required this.mileage,
    required this.remarks,
    required this.parts,
    required this.partsTotal,
    required this.taxRate,
    required this.taxAmount,
    required this.grandTotal,
    required this.mechanical,
    this.attachmentUrl,
  });

  Map<String, dynamic> toJson() => {
    'vehicleId': vehicleId,
    'serviceType': serviceType,
    'serviceDate': Timestamp.fromDate(serviceDate),
    'mileage': mileage,
    'remarks': remarks,
    'parts': parts.map((e) => e.toJson()).toList(),
    'partsTotal': partsTotal,
    'taxRate': taxRate,
    'taxAmount': taxAmount,
    'grandTotal': grandTotal,
    'attachmentUrl': attachmentUrl,
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };

  Service copyWith({
    String? attachmentUrl,
  }) {
    return Service(
      vehicleId: vehicleId,
      serviceType: serviceType,
      serviceDate: serviceDate,
      mileage: mileage,
      remarks: remarks,
      parts: parts,
      partsTotal: partsTotal,
      taxRate: taxRate,
      taxAmount: taxAmount,
      grandTotal: grandTotal,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      mechanical: mechanical
    );
  }
}