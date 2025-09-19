class SparePart {
  final String partName;
  final String? partId;
  final String category;
  final String unitType;
  final String description;
  final int quantity;
  final int minStock;
  final DateTime expectedDateNeeded,requestedDate;
  final String requesterName;
  final String department;
  final String urgency; // 'Low' | 'Medium' | 'High'
  final String? requestId; // server can return this
  final String? imagePath; // optional local path or URL
  final double cost;
  final double sellPrice;


  SparePart({
    required this.partName,
    this.partId,
    required this.category,
    required this.unitType,
    required this.description,
    required this.quantity,
    required this.minStock,
    required this.expectedDateNeeded,
    required this.requestedDate,
    required this.requesterName,
    required this.department,
    required this.urgency,
    required this.cost,
    required this.sellPrice,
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
    'minStock': minStock,
    'expectedDateNeeded': expectedDateNeeded.toIso8601String(),
    'requesterName': requesterName,
    'department': department,
    'urgency': urgency,
    'requestId': requestId,
    'imagePath': imagePath,
    'cost': cost,
    'sellPrice':sellPrice,
    'requestedDate':requestedDate,
  };
}

class CategoryStat {
  final String name;

  final int skuCount;
  final int totalUnits;

  // Values
  final double totalCost;      // Σ (qty * cost)
  final double totalSales;     // Σ (qty * sellingPrice)
  final double grossProfit;    // totalSales - totalCost
  final double marginPct;      // (grossProfit / totalSales) * 100 (0 if sales==0)

  // Weighted averages by units
  final double avgCostWeighted;       // totalCost / totalUnits
  final double avgSellWeighted;       // totalSales / totalUnits
  final double avgSellUnit;
  const CategoryStat({
    required this.name,
    required this.skuCount,
    required this.totalUnits,
    required this.totalCost,
    required this.totalSales,
    required this.grossProfit,
    required this.marginPct,
    required this.avgCostWeighted,
    required this.avgSellWeighted,
    required this.avgSellUnit,
  });
}

class StockValueMetrics {
  final int totalSkus;
  final int totalUnits;

  final double totalCost;      // inventory value at cost
  final double totalSales;     // potential sales value
  final double grossProfit;    // totalSales - totalCost
  final double marginPct;      // (grossProfit / totalSales) * 100

  final List<CategoryStat> categories;
  final CategoryStat? highestCostCategory;    // by totalCost
  final CategoryStat? highestSalesCategory;   // by totalSales
  final CategoryStat? highestMarginCategory;  // by marginPct
  final CategoryStat? lowestCostCategory;  // by marginPct

  const StockValueMetrics({
    required this.totalSkus,
    required this.totalUnits,
    required this.totalCost,
    required this.totalSales,
    required this.grossProfit,
    required this.marginPct,
    required this.categories,
    required this.highestCostCategory,
    required this.highestSalesCategory,
    required this.highestMarginCategory,
    required this.lowestCostCategory,

  });
}
