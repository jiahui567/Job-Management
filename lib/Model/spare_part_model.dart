class SparePart {
  final String partName;
  final String? partId;
  final String category;
  final String unitType;
  final String description;
  final int quantity;
  final DateTime expectedDateNeeded,requestedDate;
  final String requesterName;
  final String department;
  final String urgency; // 'Low' | 'Medium' | 'High'
  final String? requestId; // server can return this
  final String? imagePath; // optional local path or URL
  final double price;


  SparePart({
    required this.partName,
    this.partId,
    required this.category,
    required this.unitType,
    required this.description,
    required this.quantity,
    required this.expectedDateNeeded,
    required this.requestedDate,
    required this.requesterName,
    required this.department,
    required this.urgency,
    required this.price,
    this.requestId,
    this.imagePath,
  });

  Map<String, dynamic> toJson() => {
    'partName': partName,
    'partId': partId,
    'category': category,
    'unitType': unitType,
    'description': description,
    'quantity': quantity,
    'expectedDateNeeded': expectedDateNeeded.toIso8601String(),
    'requesterName': requesterName,
    'department': department,
    'urgency': urgency,
    'requestId': requestId,
    'imagePath': imagePath,
    'price': price,
    'requestedDate':requestedDate,
  };
}
