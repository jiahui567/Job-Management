class Vehicle {
  final String id;
  final String brand;
  final String plateNumber;
  final String color;
  final String model;
  final String engine;
  final String fuelType;
  final String mileage;
  final String remark;
  final String year;
  final String vin;
  final String customerId;
  final String imageUrl;

  Vehicle({
    required this.id,
    required this.brand,
    required this.plateNumber,
    required this.color,
    required this.model,
    required this.engine,
    required this.fuelType,
    required this.mileage,
    required this.remark,
    required this.year,
    required this.vin,
    required this.customerId,
    required this.imageUrl,
  });

  factory Vehicle.fromFirestore(Map<String, dynamic> data, String documentId) {
    return Vehicle(
      id: documentId,
      brand: data['brand']??'N/A',
      plateNumber: data['plateNumber'] ?? 'N/A',
      color: data['color'] ?? 'N/A',
      model: data['model'] ?? 'N/A',
      engine: data['engine'] ?? 'N/A',
      fuelType: data['fuelType'] ?? 'N/A',
      mileage: data['mileage'] ?? 'N/A',
      remark: data['remark'] ?? 'N/A',
      year: data['year'] ?? 'N/A',
      vin: data['vin'] ?? 'N/A',
      customerId: data['customerId'] ?? 'N/A',
      imageUrl: data['imageUrl'] ?? 'https://via.placeholder.com/80x60',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'brand': brand,
      'plateNumber': plateNumber,
      'color': color,
      'model': model,
      'engine': engine,
      'fuelType': fuelType,
      'mileage': mileage,
      'remark': remark,
      'year': year,
      'vin': vin,
      'customerId': customerId,
      'image': imageUrl,
    };
  }
}