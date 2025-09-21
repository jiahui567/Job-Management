import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import '../Model/spare_part_model.dart';

class SparePartController {
  final CollectionReference sparePartsCollection =
  FirebaseFirestore.instance.collection('spare_parts');

  Future<void> addSparePart(SparePart sparePart) async {
    try {
      await sparePartsCollection.add(sparePart.toJson());
    } catch (e) {
      print("Error adding spare part: $e");
    }
  }

  Future<void> updateSparePart(String docId, SparePart sparePart) async {
    try {
      await sparePartsCollection.doc(docId).update(sparePart.toJson());
    } catch (e) {
      print("Error updating spare part: $e");
    }
  }

  Future<void> deleteSparePart(String docId) async {
    try {
      await sparePartsCollection.doc(docId).delete();
    } catch (e) {
      print("Error deleting spare part: $e");
    }
  }

  Stream<List<SparePart>> getSpareParts() {
    return sparePartsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return SparePart(
          partName: data['partName'] ?? '',
          partId: data['partId'],
          category: data['category'] ?? '',
          description: data['description'] ?? '',
          quantity: data['quantity'] ?? 0,
          minStock: data['minStock'] is int
              ? data['minStock'] as int
              : int.tryParse('${data['minStock']}') ?? 0,
          expectedDateNeeded: DateTime.parse(data['expectedDateNeeded']),
          requesterName: data['requesterName'] ?? '',
          department: data['department'] ?? '',
          urgency: data['urgency'] ?? 'Low',
          requestId: data['requestId'],
          imagePath: data['imagePath'],
          requestedDate: data['requestedDate'],
          cost: data['cost'],
          sellPrice: data['sellPrice'],
        );
      }).toList();
    });
  }

  Future<List<Map<String, dynamic>>> fetchSpareParts() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('spare_parts') // make sure this EXACT name exists
          .limit(100)
          .get();

      debugPrint('[fetchSpareParts] docs: ${snap.size}');
      for (final d in snap.docs) {
        debugPrint('→ ${d.id}  ${d.data()}');
      }

      return snap.docs.map((d) {
        final data = d.data();
        return {
          'id': d.id,
          'partName': data['partName'] ?? '',
          'partId': data['partId'] ?? '',
          'quantity': (data['quantity'] ?? 0),
          'minStock': data['minStock'] is int
              ? data['minStock'] as int
              : int.tryParse('${data['minStock']}') ?? 0,
          'sellPrice': (data['sellPrice'] ?? 0).toDouble(),
          'category':data['category'] ?? '',
          'department':data['department']??'',
          'imagePath': data['imagePath'],
          'cost':(data['cost']??0).toDouble(),

        };
      }).toList();
    } catch (e, st) {
      debugPrint('[fetchSpareParts] ERROR: $e\n$st');
      rethrow; // so the UI can show error
    }
  }

  Future<Map<String, dynamic>?> fetchSparePartDetail(sparePartId) async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('spare_parts')
          .doc(sparePartId)
          .get();

      if (!snap.exists) return null;
      return snap.data();
    } catch (e, st) {
      debugPrint('[fetchSparePart] ERROR: $e\n$st');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchLowStockParts() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('spare_parts')
          .get();

      debugPrint('[fetchLowStockParts] docs: ${snap.size}');

      final List<Map<String, dynamic>> results = [];
      for (final d in snap.docs) {
        final data = d.data();
        final qty = (data['quantity'] is int)
            ? data['quantity'] as int
            : int.tryParse('${data['quantity']}') ?? 0;
        final minStock = (data['minStock'] is int)
            ? data['minStock'] as int
            : int.tryParse('${data['minStock']}') ?? 0;

        if (qty <= 0 || minStock <= 0 || qty >= minStock) {
          continue;
        }

        results.add({
          'id': d.id,
          'partName': data['partName'] ?? '',
          'partId': data['partId'] ?? '',
          'quantity': qty,
          'minStock': minStock,
          'sellPrice': (data['sellPrice'] ?? 0).toDouble(),
          'category': data['category'] ?? '',
          'department': data['department'] ?? '',
          'imageUrl': data['imageUrl'] ?? '',
          'cost': (data['cost'] ?? 0).toDouble(),
        });
      }

      return results;
    } catch (e, st) {
      debugPrint('[fetchLowStockParts] ERROR: $e\n$st');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> fetchOutOfStockParts() async {
    final snap = await FirebaseFirestore.instance
        .collection('spare_parts')
        .where('quantity', isLessThanOrEqualTo: 0) // ✅ includes 0 and negatives
        .get();

    return snap.docs.map((d) {
      final data = d.data();
      final qty = data['quantity'] is int
          ? data['quantity'] as int
          : int.tryParse('${data['quantity']}') ?? 0;

      return {
        'id': d.id,
        'partName': data['partName'] ?? '',
        'partId': data['partId'] ?? '',
        'quantity': qty, // ✅ keep real value (could be negative)
        'minStock': data['minStock'] is int
            ? data['minStock'] as int
            : int.tryParse('${data['minStock']}') ?? 0,
        'sellPrice': (data['sellPrice'] is num)
            ? (data['sellPrice'] as num).toDouble()
            : double.tryParse('${data['sellPrice']}') ?? 0.0,
        'category': data['category'] ?? '',
        'department': data['department'] ?? '',
        'imageUrl': data['imageUrl'] ?? '',
        'cost': (data['cost'] is num)
            ? (data['cost'] as num).toDouble()
            : double.tryParse('${data['cost']}') ?? 0.0,
      };
    }).toList();
  }


  Future<bool> partExists({required String partName}) async {
    try {
      final collection = FirebaseFirestore.instance.collection('spare_parts');


      final nameSnap = await collection
          .where('partName', isEqualTo: partName.trim())
          .limit(1)
          .get();
      return nameSnap.docs.isNotEmpty;
    } catch (e, st) {
      debugPrint('[partExists] ERROR: $e\n$st');
      return false;
    }
  }

  Future<void> restockSparePart({
    required String docId,
    required int quantityToAdd,
    String? warehouse,
    String? notes,
    String? requiredDate,
  }) async {
    try {
      await FirebaseFirestore.instance.runTransaction((tx) async {
        final docRef = FirebaseFirestore.instance.collection('spare_parts').doc(docId);
        final snapshot = await tx.get(docRef);

        if (!snapshot.exists) {
          throw Exception("Spare part not found");
        }

        final currentQty = (snapshot['quantity'] ?? 0) as int;

        tx.update(docRef, {
          'quantity': currentQty + quantityToAdd,
          'lastRestocked': DateTime.now().toIso8601String(),
          'requiredDate': requiredDate,
          if (warehouse != null) 'lastWarehouse': warehouse,
          if (notes != null && notes.isNotEmpty) 'lastNotes': notes,
        });
      });

      debugPrint("✅ Restock success for $docId (+$quantityToAdd)");
    } catch (e, st) {
      debugPrint("❌ Restock failed: $e\n$st");
      rethrow;
    }
  }


  Future<StockValueMetrics> fetchStockValueMetrics() async {
    final _col = FirebaseFirestore.instance.collection('spare_parts');
    final snap = await _col.get();

    final totalSkus = snap.docs.length;

    // If you want to keep seeing the *real* total units (can be negative), keep this:
    int totalUnits = 0; // (raw, can be negative)
    // If you want “on-hand” units (never negative), use this instead in your UI:
    int totalUnitsOnHand = 0; // CHANGED: positive-only units

    double totalCost = 0.0;   // CHANGED: will use clamped qty
    double totalSales = 0.0;  // CHANGED: will use clamped qty

    final Map<String, int>    skuByCat = {};
    final Map<String, int>    unitsByCat = {};     // CHANGED: positive-only units per cat
    final Map<String, double> costByCat = {};      // CHANGED: with clamped qty
    final Map<String, double> salesByCat = {};     // CHANGED: with clamped qty
    final Map<String, double> sellUnitPriceSumByCat = {};

    for (final d in snap.docs) {
      final data = d.data();

      final qty  = _asInt(data['quantity']);
      final cost = _asDouble(data['cost']);       // unit cost
      final sell = _asDouble(data['sellPrice']);  // unit selling price
      final cat  = (data['category'] ?? 'Uncategorized').toString();

      final safeQty = qty > 0 ? qty : 0;          // CHANGED: clamp negatives to 0 for value

      // Raw units (can be negative) if you still want to track it
      totalUnits += qty;

      // Positive-only “on-hand” units
      totalUnitsOnHand += safeQty;                // CHANGED

      // Use clamped qty for value math
      final itemCost  = safeQty * cost;           // CHANGED
      final itemSales = safeQty * sell;           // CHANGED

      totalCost  += itemCost;                     // CHANGED
      totalSales += itemSales;                    // CHANGED

      skuByCat.update(cat,   (v) => v + 1,    ifAbsent: () => 1);
      unitsByCat.update(cat, (v) => v + safeQty,  ifAbsent: () => safeQty);   // CHANGED
      costByCat.update(cat,  (v) => v + itemCost,  ifAbsent: () => itemCost); // CHANGED
      salesByCat.update(cat, (v) => v + itemSales, ifAbsent: () => itemSales);// CHANGED
      sellUnitPriceSumByCat.update(cat, (v) => v + sell, ifAbsent: () => sell);
    }

    final categories = <CategoryStat>[];
    for (final cat in {...skuByCat.keys, ...unitsByCat.keys, ...costByCat.keys, ...salesByCat.keys}) {
      final skus   = skuByCat[cat] ?? 0;
      final units  = unitsByCat[cat] ?? 0;    // CHANGED: positive-only
      final cost   = costByCat[cat] ?? 0.0;   // CHANGED: value uses clamped qty
      final sales  = salesByCat[cat] ?? 0.0;  // CHANGED
      final gp     = sales - cost;
      final margin = sales > 0 ? (gp / sales) * 100.0 : 0.0;

      final avgCost = units > 0 ? (cost / units) : 0.0; // CHANGED: weight by positive units
      final avgSell = units > 0 ? (sales / units) : 0.0; // CHANGED
      final sumSellUnit = sellUnitPriceSumByCat[cat] ?? 0.0;
      final avgSellUnit = skus > 0 ? (sumSellUnit / skus) : 0.0;

      categories.add(CategoryStat(
        name: cat,
        skuCount: skus,
        totalUnits: units,          // CHANGED: positive-only units in category
        totalCost: cost,            // CHANGED
        totalSales: sales,          // CHANGED
        grossProfit: gp,
        marginPct: margin,
        avgCostWeighted: avgCost,   // CHANGED
        avgSellWeighted: avgSell,   // CHANGED
        avgSellUnit: avgSellUnit,
      ));
    }

    CategoryStat? highestCostCategory;
    CategoryStat? lowestCostCategory;
    CategoryStat? highestSalesCategory;
    CategoryStat? highestMarginCategory;

    if (categories.isNotEmpty) {
      final byCost   = [...categories]..sort((a, b) => b.totalCost.compareTo(a.totalCost));
      highestCostCategory = byCost.first;
      lowestCostCategory  = byCost.last;

      final bySales  = [...categories]..sort((a, b) => b.totalSales.compareTo(a.totalSales));
      highestSalesCategory = bySales.first;

      final byMargin = [...categories]..sort((a, b) => b.marginPct.compareTo(a.marginPct));
      highestMarginCategory = byMargin.first;
    }

    final grossProfit = totalSales - totalCost;
    final marginPct   = totalSales > 0 ? (grossProfit / totalSales) * 100.0 : 0.0;

    return StockValueMetrics(
      totalSkus: totalSkus,
      totalUnits: totalUnitsOnHand, // CHANGED: show on-hand units so UI is consistent
      totalCost: totalCost,
      totalSales: totalSales,
      grossProfit: grossProfit,
      marginPct: marginPct,
      categories: categories,
      highestCostCategory: highestCostCategory,
      highestSalesCategory: highestSalesCategory,
      highestMarginCategory: highestMarginCategory,
      lowestCostCategory: lowestCostCategory,
    );
  }

  int _asInt(dynamic v) {
    if (v is int) return v;
    return int.tryParse('$v') ?? 0;
  }
  double _asDouble(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse('$v') ?? 0.0;
  }

}
