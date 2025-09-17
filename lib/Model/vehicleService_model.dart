import 'package:cloud_firestore/cloud_firestore.dart';

class VehicleService {
  final String partName;
  final String partId;
  final int quantity;
  final double unitPrice;
  final double grandTotal;
  final String? sparePartDocId;
  final int? stockAtService;

  const VehicleService({
    required this.partName,
    required this.partId,
    required this.quantity,
    required this.unitPrice,
    required this.grandTotal,
    this.sparePartDocId,
    this.stockAtService,
  });

  Map<String, dynamic> toJson() => {
    'partName': partName,
    'partId': partId,
    'quantity': quantity,
    'unitPrice': unitPrice,
    'grandTotal': grandTotal,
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
    grandTotal: (m['grandTotal'] ?? 0.0) is num
        ? (m['grandTotal'] as num).toDouble()
        : double.tryParse(m['grandTotal'].toString()) ?? 0.0,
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
  final int nextService;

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
    required this.nextService,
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
    'nextService':nextService,
    'mechanical':mechanical,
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
      mechanical: mechanical,
      nextService: nextService,
    );
  }
}