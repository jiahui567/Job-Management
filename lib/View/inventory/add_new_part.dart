import 'dart:convert';
import 'dart:ui' show File;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Model/spare_part_model.dart';
import '../../Controller/spare_part_controller.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_storage/firebase_storage.dart';

class IVAddNewPartsWidget extends StatefulWidget {
  const IVAddNewPartsWidget({super.key});

  @override
  State<IVAddNewPartsWidget> createState() => _IVAddNewPartsWidgetState();
}

class _IVAddNewPartsWidgetState extends State<IVAddNewPartsWidget> {
  List<Map<String, dynamic>> _parts = [];
  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool _submitting = false;
  final TextEditingController _partName = TextEditingController();
  final TextEditingController _partId = TextEditingController();
  final TextEditingController _desc = TextEditingController();
  final TextEditingController _qty = TextEditingController();
  final TextEditingController _reason = TextEditingController();
  final TextEditingController _price = TextEditingController();
  final TextEditingController _sellPrice = TextEditingController();
  String? _base64Image;
  final ImagePicker _picker = ImagePicker();
  XFile? _pickedImage;
  Uint8List? _pickedBytes; // for web preview/upload
  bool _uploadingImage = false;
  String? _imageUrl;
  String? _requesterName;
  String? _requesterDepartment;
  String? _category;
  final List<String> _categories = const [
    'Electrical',
    'Mechanical',
    'Tools',
    'Safety Equipment',
    'Consumables',
  ];
  String? _unitType;
  final List<String> _unitTypes = const [
    'Pieces (pcs)',
    'Boxes',
    'Liters',
    'Meters',
    'Kilograms',
  ];
  DateTime? _expectedDate;
  final DateFormat _dateFormat = DateFormat('MMM d, yyyy');
  String? _urgency;
  Future<void> _loadRequesterInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _requesterName = prefs.getString('email') ?? 'Unknown User';
      _requesterDepartment = prefs.getString('department') ?? 'N/A';
    });
  }

  @override
  void initState() {
    super.initState();
    _loadRequesterInfo();
    _addPart();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _addPart() {
    setState(() {
      _parts.add({
        "name": TextEditingController(),
        "id": TextEditingController(),
        "desc": TextEditingController(),
        "qty": TextEditingController(),
        "price": TextEditingController(),
        "sellPrice": TextEditingController(),
        "category": null,
        "unitType": null,
        "expectedDate": null,
        "base64Image": null,
        "bytes":null,
      });
    });
  }

  void _resetForm() {
    _partName.clear();
    _partId.clear();
    _desc.clear();
    _qty.clear();
    _reason.clear();
    _price.clear();
    _sellPrice.clear();
    setState(() {
      _category = null;
      _unitType = null;
      _expectedDate = null;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Form reset')));
  }

  String _generateRequestId() {
    final now = DateTime.now();
    return 'REQ-${now.year.toString().padLeft(4, '0')}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-'
        '${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
  }

  Future<void> _submitRequest() async {
    if (_submitting) return;
    setState(() => _submitting = true);

    // Collect validation errors and the valid payloads
    final List<String> errors = [];
    final List<SparePart> payload = [];

    // Normalized "today" without time for date comparison
    final DateTime today = DateTime.now();
    final DateTime todayDateOnly = DateTime(today.year, today.month, today.day);

    for (int i = 0; i < _parts.length; i++) {
      final part = _parts[i];

      // Pull raw values from your controllers/maps
      final String name      = (part["name"]?.text ?? "").trim();
      final String id        = (part["id"]?.text ?? "").trim();
      final String desc      = (part["desc"]?.text ?? "").trim();
      final String unitType  = (part["unitType"] ?? "pcs").toString();
      final String category  = (part["category"] ?? "General").toString();
      final String qtyStr    = (part["qty"]?.text ?? "").trim();
      final String costStr   = (part["price"]?.text ?? "").trim();
      final String sellStr   = (part["sellPrice"]?.text ?? "").trim();
      final String imgBase64 = (part["base64Image"] ?? "").toString();

      // Try parses
      final int?    qty       = int.tryParse(qtyStr);
      final double? cost      = double.tryParse(costStr);
      final double? sellPrice = double.tryParse(sellStr);

      // expected date (nullable)
      DateTime? expected = part["expectedDate"];
      if (expected != null) {
        expected = DateTime(expected.year, expected.month, expected.day);
      }

      // Row label for errors
      String row = "Error";

      // --- Validations ---
      if (name.isEmpty) {
        errors.add("$row: Part name is required.");
      }
      if (qty == null || qty <= 0) {
        errors.add("$row: Quantity must be a positive whole number.");
      }
      if (cost == null || cost < 0) {
        errors.add("$row: Cost must be a number ≥ 0.");
      }
      if (sellPrice == null || sellPrice < 0) {
        errors.add("$row: Selling price must be a number ≥ 0.");
      }
      if (expected != null && expected.isBefore(todayDateOnly)) {
        errors.add("$row: Expected date cannot be in the past.");
      }
      // Soft warning (doesn't block submission)
      final bool warnBelowCost = (cost != null && sellPrice != null && sellPrice < cost);

      // If this row failed any hard validations, skip building payload
      final bool rowHasError = errors.any((e) => e.startsWith(row));
      if (rowHasError) continue;

      // Build SparePart model for valid row
      payload.add(
        SparePart(
          partName: name,
          partId: id.isEmpty ? null : id,
          category: category,
          unitType: unitType,
          quantity: qty!, // safe—validated above
          description: desc,
          expectedDateNeeded: expected ?? today, // fallback to today
          requesterName: _requesterName ?? "Unknown User",
          department: _requesterDepartment ?? "N/A",
          cost: cost!,           // safe—validated above
          sellPrice: sellPrice!, // safe—validated above
          requestedDate: DateTime.now(),
          requestId: _generateRequestId(),
          imagePath: imgBase64,
          urgency: _urgency ?? "Medium",
        ),
      );

      // You can optionally surface non-blocking warnings per row
      if (warnBelowCost) {
        // Collect as info (do not add to `errors` so it won't block)
        debugPrint("$row: Warning – selling price is below cost.");
      }
    }

    // Guard: at least one valid item to submit
    if (payload.isEmpty) {
      // If there are errors, show them; otherwise generic message
      final String msg = errors.isNotEmpty
          ? errors.take(6).join("\n") + (errors.length > 6 ? "\n…more" : "")
          : "Please fill at least one row with valid values.";
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Fix the following"),
          content: Text(msg),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK")),
          ],
        ),
      );
      if (mounted) setState(() => _submitting = false);
      return;
    }

    try {
      // Persist all valid rows
      final ctrl = SparePartController();
      for (final sp in payload) {
        await ctrl.addSparePart(sp);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errors.isEmpty
                ? "Submitted ${payload.length} part(s) successfully."
                : "Submitted ${payload.length} valid part(s). Some rows were skipped.",
          ),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error while submitting: $e")),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }



  Future<void> _pickDate(int index) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _parts[index]["expectedDate"] ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() => _parts[index]["expectedDate"] = picked);
    }
  }

  Future<void> _pickImage(int index) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _parts[index]["bytes"] = bytes;
        _parts[index]["base64Image"] = base64Encode(bytes);
      });
    }
  }

  Widget _urgencyOption(String label) {
    return InkWell(
      onTap: () => setState(() => _urgency = label),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Radio<String>(
            value: label,
            groupValue: _urgency,
            onChanged: (v) => setState(() => _urgency = v),
            activeColor: const Color(0xFF2797FF), // match your accent
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: const VisualDensity(horizontal: -2, vertical: -2),
          ),
          Text(
            label,
            style: GoogleFonts.urbanist(
              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                letterSpacing: 0.0,
                color: const Color(0xFF161c24),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: Color(0xFFefecec),
        appBar: AppBar(
          backgroundColor: Color(0xFF021036),
          automaticallyImplyLeading: false,
          leading: IconButton(
            iconSize: 60,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFFFAF6F4),
              size: 30,
            ),
            onPressed: () async {
              Navigator.pop(context);
            },
          ),
          title: Text(
            'Request New Part',
            style: GoogleFonts.urbanist(
              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                letterSpacing: 0.0,
                color: Color(0xFFf1f4f8),
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          actions: [],
          centerTitle: false,
          elevation: 2,
        ),
        body: SafeArea(
          top: true,
          child: Container(
            decoration: BoxDecoration(),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Padding(
                    padding: EdgeInsets.all(8),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 4,
                            color: Color(0x33000000),
                            offset: Offset(0, 2),
                          ),
                        ],
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Color(0xFFE0E3E7),
                          width: 1.4,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(22),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: List.generate(_parts.length, (index) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Color(0xFFE0E3E7),
                                    width: 1.4,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text("Part Information ${index + 1}",
                                              style: GoogleFonts.urbanist(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              )),
                                          if (_parts.length > 1)
                                            IconButton(
                                              icon: Icon(Icons.close, color: Colors.red),
                                              onPressed: () => setState(() => _parts.removeAt(index)),
                                            ),
                                        ],
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.max,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Part Name *',
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Color(
                                                            0xFF161c24,
                                                          ),
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                  ),
                                                ),
                                                SizedBox(height: 8),
                                                TextFormField(
                                                  controller: _parts[index]["name"],
                                                  autofocus: false,
                                                  obscureText: false,
                                                  decoration: InputDecoration(
                                                    hintText:
                                                        'Enter full part name',
                                                    enabledBorder:
                                                        OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                color: Color(
                                                                  0xFF021036,
                                                                ),
                                                                width: 1.4,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                    focusedBorder:
                                                        OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                color: Color(
                                                                  0xFF2797FF,
                                                                ),
                                                                width: 1.4,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                    errorBorder: OutlineInputBorder(
                                                      borderSide: BorderSide(
                                                        color: Color(
                                                          0xFFEE4444,
                                                        ),
                                                        width: 1.4,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                    focusedErrorBorder:
                                                        OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                color: Color(
                                                                  0xFFEE4444,
                                                                ),
                                                                width: 1.4,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                    filled: true,
                                                    fillColor: Color(
                                                      0xFFF0F5F9,
                                                    ),
                                                  ),
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Colors.black,
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                  ),
                                                ),
                                                SizedBox(height: 8),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.max,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Part ID (Optional)',
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Color(
                                                            0xFF161c24,
                                                          ),
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                TextFormField(
                                                  controller: _parts[index]["id"],
                                                  autofocus: false,
                                                  obscureText: false,
                                                  decoration: InputDecoration(
                                                    hintText: 'If known',
                                                    enabledBorder:
                                                        OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                color: Color(
                                                                  0xFF021036,
                                                                ),
                                                                width: 1.4,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                    focusedBorder:
                                                        OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                color: Color(
                                                                  0xFF2797FF,
                                                                ),
                                                                width: 1.4,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                    errorBorder: OutlineInputBorder(
                                                      borderSide: BorderSide(
                                                        color: Color(
                                                          0xFFEE4444,
                                                        ),
                                                        width: 1.4,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                    focusedErrorBorder:
                                                        OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                color: Color(
                                                                  0xFFEE4444,
                                                                ),
                                                                width: 1.4,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                    filled: true,
                                                    fillColor: Color(
                                                      0xFFF0F5F9,
                                                    ),
                                                  ),
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Colors.black,
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                        ],
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.max,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Category *',
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Color(
                                                            0xFF161c24,
                                                          ),
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                SizedBox(
                                                  height: 50,
                                                  child: DropdownButtonFormField<String>(
                                                    value: _parts[index]["category"],
                                                    decoration: const InputDecoration(
                                                      hintText:
                                                          'Select category',
                                                      isDense: true,
                                                      contentPadding:
                                                          EdgeInsets.symmetric(
                                                            horizontal: 12,
                                                            vertical: 14,
                                                          ),
                                                      filled: true,
                                                      fillColor: Color(
                                                        0xFFF0F5F9,
                                                      ),
                                                      enabledBorder:
                                                          OutlineInputBorder(
                                                            borderSide:
                                                                BorderSide(
                                                                  color: Color(
                                                                    0xFF021036,
                                                                  ),
                                                                  width: 1.4,
                                                                ),
                                                            borderRadius:
                                                                BorderRadius.all(
                                                                  Radius.circular(
                                                                    8,
                                                                  ),
                                                                ),
                                                          ),
                                                      focusedBorder:
                                                          OutlineInputBorder(
                                                            borderSide:
                                                                BorderSide(
                                                                  color: Color(
                                                                    0xFF2797FF,
                                                                  ),
                                                                  width: 1.4,
                                                                ),
                                                            borderRadius:
                                                                BorderRadius.all(
                                                                  Radius.circular(
                                                                    8,
                                                                  ),
                                                                ),
                                                          ),
                                                    ),
                                                    icon:
                                                        const SizedBox.shrink(),
                                                    items: _categories
                                                        .map(
                                                          (
                                                            e,
                                                          ) => DropdownMenuItem<String>(
                                                            value: e,
                                                            child: Text(
                                                              e,
                                                              style: GoogleFonts.urbanist(
                                                                textStyle: Theme.of(context)
                                                                    .textTheme
                                                                    .headlineMedium
                                                                    ?.copyWith(
                                                                      letterSpacing:
                                                                          0.0,
                                                                      color: const Color(
                                                                        0xFF161C24,
                                                                      ),
                                                                      fontSize:
                                                                          14,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500,
                                                                    ),
                                                              ),
                                                            ),
                                                          ),
                                                        )
                                                        .toList(),
                                                    onChanged: (val) =>
                                                        setState(
                                                          () => _category = val,
                                                        ),
                                                  ),
                                                ),

                                                const SizedBox(height: 8),
                                              ],
                                            ),
                                          ),
                                          SizedBox(width: 16),
                                          Expanded(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.max,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Unit Type *',
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Color(
                                                            0xFF161c24,
                                                          ),
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                  ),
                                                ),
                                                SizedBox(height: 8),
                                                SizedBox(
                                                  height:
                                                      48, // keep height similar to your other fields
                                                  child: DropdownButtonFormField<String>(
                                                    value: _unitType,
                                                    decoration: InputDecoration(
                                                      hintText: 'Select unit',
                                                      hintStyle: GoogleFonts.urbanist(
                                                        textStyle:
                                                            Theme.of(context)
                                                                .textTheme
                                                                .headlineMedium
                                                                ?.copyWith(
                                                                  letterSpacing:
                                                                      0.0,
                                                                  color: Color(
                                                                    0xFFa7b1b5,
                                                                  ),
                                                                  fontSize: 14,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                ),
                                                      ),
                                                      isDense: true,
                                                      contentPadding:
                                                          EdgeInsets.symmetric(
                                                            horizontal: 12,
                                                            vertical: 14,
                                                          ),
                                                      filled: true,
                                                      fillColor: Color(
                                                        0xFFF0F5F9,
                                                      ),
                                                      enabledBorder:
                                                          OutlineInputBorder(
                                                            borderSide:
                                                                BorderSide(
                                                                  color: Color(
                                                                    0xFF021036,
                                                                  ),
                                                                  width: 1.4,
                                                                ),
                                                            borderRadius:
                                                                BorderRadius.all(
                                                                  Radius.circular(
                                                                    8,
                                                                  ),
                                                                ),
                                                          ),
                                                      focusedBorder:
                                                          OutlineInputBorder(
                                                            borderSide:
                                                                BorderSide(
                                                                  color: Color(
                                                                    0xFF2797FF,
                                                                  ),
                                                                  width: 1.4,
                                                                ),
                                                            borderRadius:
                                                                BorderRadius.all(
                                                                  Radius.circular(
                                                                    8,
                                                                  ),
                                                                ),
                                                          ),
                                                      errorBorder:
                                                          OutlineInputBorder(
                                                            borderSide:
                                                                BorderSide(
                                                                  color: Color(
                                                                    0xFFEE4444,
                                                                  ),
                                                                  width: 1.4,
                                                                ),
                                                            borderRadius:
                                                                BorderRadius.all(
                                                                  Radius.circular(
                                                                    8,
                                                                  ),
                                                                ),
                                                          ),
                                                      focusedErrorBorder:
                                                          OutlineInputBorder(
                                                            borderSide:
                                                                BorderSide(
                                                                  color: Color(
                                                                    0xFFEE4444,
                                                                  ),
                                                                  width: 1.4,
                                                                ),
                                                            borderRadius:
                                                                BorderRadius.all(
                                                                  Radius.circular(
                                                                    8,
                                                                  ),
                                                                ),
                                                          ),
                                                    ),
                                                    items: _unitTypes
                                                        .map(
                                                          (
                                                            e,
                                                          ) => DropdownMenuItem<String>(
                                                            value: e,
                                                            child: Text(
                                                              e,
                                                              style: GoogleFonts.urbanist(
                                                                textStyle: Theme.of(context)
                                                                    .textTheme
                                                                    .headlineMedium
                                                                    ?.copyWith(
                                                                      letterSpacing:
                                                                          0.0,
                                                                      color: const Color(
                                                                        0xFF161C24,
                                                                      ),
                                                                      fontSize:
                                                                          14,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500,
                                                                    ),
                                                              ),
                                                            ),
                                                          ),
                                                        )
                                                        .toList(),
                                                    onChanged: (val) =>
                                                        setState(
                                                          () => _unitType = val,
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                        ],
                                      ),
                                      const SizedBox(height: 20),
                                      Column(
                                        mainAxisSize: MainAxisSize.max,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Description *',
                                            style: GoogleFonts.urbanist(
                                              textStyle: Theme.of(context)
                                                  .textTheme
                                                  .headlineMedium
                                                  ?.copyWith(
                                                    letterSpacing: 0.0,
                                                    color: Color(0xFF161c24),
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          TextFormField(
                                            controller: _parts[index]["desc"],
                                            autofocus: false,
                                            obscureText: false,
                                            decoration: InputDecoration(
                                              hintText:
                                                  'Describe the part and its purpose',
                                              enabledBorder: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color(0xFF021036),
                                                  width: 1.4,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color(0xFF2797FF),
                                                  width: 1.4,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              errorBorder: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color(0xFFEE4444),
                                                  width: 1,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              focusedErrorBorder:
                                                  OutlineInputBorder(
                                                    borderSide: BorderSide(
                                                      color: Color(0xFFEE4444),
                                                      width: 1.4,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                              filled: true,
                                              fillColor: Color(0xFFF0F5F9),
                                            ),
                                            style: GoogleFonts.urbanist(
                                              textStyle: Theme.of(context)
                                                  .textTheme
                                                  .headlineMedium
                                                  ?.copyWith(
                                                    letterSpacing: 0.0,
                                                    color: Colors.black,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                            ),
                                            maxLines: 4,
                                            minLines: 4,
                                          ),
                                          const SizedBox(height: 8),
                                        ],
                                      ),
                                      const SizedBox(height: 20),

                                      Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.max,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Estimated Quantity *',
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Color(
                                                            0xFF161c24,
                                                          ),
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                TextFormField(
                                                  controller: _parts[index]["qty"],
                                                  autofocus: false,
                                                  obscureText: false,
                                                  decoration: InputDecoration(
                                                    hintText: 'Enter quantity',
                                                    enabledBorder:
                                                        OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                color: Color(
                                                                  0xFF021036,
                                                                ),
                                                                width: 1.4,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                    focusedBorder:
                                                        OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                color: Color(
                                                                  0xFF2797FF,
                                                                ),
                                                                width: 1.4,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                    errorBorder: OutlineInputBorder(
                                                      borderSide: BorderSide(
                                                        color: Color(
                                                          0xFFEE4444,
                                                        ),
                                                        width: 1.4,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                    focusedErrorBorder:
                                                        OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                color: Color(
                                                                  0xFFEE4444,
                                                                ),
                                                                width: 1.4,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                    filled: true,
                                                    fillColor: Color(
                                                      0xFFF0F5F9,
                                                    ),
                                                  ),
                                                  style: GoogleFonts.manrope(
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Colors.black,
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                  ),
                                                  keyboardType:
                                                      TextInputType.number,
                                                ),
                                                const SizedBox(height: 8),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 16),

                                          Expanded(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.max,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Expected Date *',
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Color(
                                                            0xFF161c24,
                                                          ),
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(height: 8),

                                                InkWell(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  onTap:()=> _pickDate(index),
                                                  child: Container(
                                                    height: 48,
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                        0xFFF0F5F9,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                      border: Border.all(
                                                        color: const Color(
                                                          0xFF021036,
                                                        ),
                                                        width: 1.4,
                                                      ),
                                                    ),
                                                    padding:
                                                        const EdgeInsetsDirectional.fromSTEB(
                                                          16,
                                                          0,
                                                          16,
                                                          0,
                                                        ),
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        // label that switches between hint and picked date
                                                        Text(
                                                          _parts[index]["expectedDate"] == null
                                                              ? 'Select date'
                                                              : _dateFormat.format(_parts[index]["expectedDate"]),
                                                          style: GoogleFonts.manrope(
                                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                              letterSpacing: 0.0,
                                                              color: _parts[index]["expectedDate"] == null
                                                                  ? const Color(0xFF636F81) // hint color
                                                                  : const Color(0xFF161C24), // selected color
                                                              fontSize: 14,
                                                              fontWeight: FontWeight.w500,
                                                            ),
                                                          ),
                                                        ),
                                                        const Icon(
                                                          Icons
                                                              .calendar_today_rounded,
                                                          color: Color(
                                                            0xFF636F81,
                                                          ),
                                                          size: 20,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                        ],
                                      ),
                                      const SizedBox(height: 20),
                                      Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.max,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Cost',
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Color(
                                                            0xFF161c24,
                                                          ),
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                TextFormField(
                                                  controller: _parts[index]["price"],
                                                  autofocus: false,
                                                  obscureText: false,
                                                  decoration: InputDecoration(
                                                    hintText: 'Enter Price',
                                                    enabledBorder:
                                                        OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                color: Color(
                                                                  0xFF021036,
                                                                ),
                                                                width: 1.4,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                    focusedBorder:
                                                        OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                color: Color(
                                                                  0xFF2797FF,
                                                                ),
                                                                width: 1.4,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                    errorBorder: OutlineInputBorder(
                                                      borderSide: BorderSide(
                                                        color: Color(
                                                          0xFFEE4444,
                                                        ),
                                                        width: 1.4,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                    focusedErrorBorder:
                                                        OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                color: Color(
                                                                  0xFFEE4444,
                                                                ),
                                                                width: 1.4,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                    filled: true,
                                                    fillColor: Color(
                                                      0xFFF0F5F9,
                                                    ),
                                                  ),
                                                  style: GoogleFonts.manrope(
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Colors.black,
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                  ),
                                                  keyboardType:
                                                      TextInputType.number,
                                                ),
                                                const SizedBox(height: 8),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                        ],
                                      ),
                                      SizedBox(height: 8),
                                      Row(
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.max,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Selling Price',
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Color(
                                                            0xFF161c24,
                                                          ),
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                TextFormField(
                                                  controller: _parts[index]["sellPrice"],
                                                  autofocus: false,
                                                  obscureText: false,
                                                  decoration: InputDecoration(
                                                    hintText: 'Enter Price',
                                                    enabledBorder:
                                                        OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                color: Color(
                                                                  0xFF021036,
                                                                ),
                                                                width: 1.4,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                    focusedBorder:
                                                        OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                color: Color(
                                                                  0xFF2797FF,
                                                                ),
                                                                width: 1.4,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                    errorBorder: OutlineInputBorder(
                                                      borderSide: BorderSide(
                                                        color: Color(
                                                          0xFFEE4444,
                                                        ),
                                                        width: 1.4,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                    focusedErrorBorder:
                                                        OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                color: Color(
                                                                  0xFFEE4444,
                                                                ),
                                                                width: 1.4,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                    filled: true,
                                                    fillColor: Color(
                                                      0xFFF0F5F9,
                                                    ),
                                                  ),
                                                  style: GoogleFonts.manrope(
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Colors.black,
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                  ),
                                                  keyboardType:
                                                      TextInputType.number,
                                                ),
                                                const SizedBox(height: 8),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                        ],
                                      ),
                                      Column(
                                        mainAxisSize: MainAxisSize.max,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Upload Reference Image (Optional)',
                                            style: GoogleFonts.manrope(
                                              textStyle: Theme.of(context)
                                                  .textTheme
                                                  .headlineMedium
                                                  ?.copyWith(
                                                letterSpacing: 0.0,
                                                color: Color(0xFF161c24),
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          SizedBox(height: 8),
                                          InkWell(
                                            onTap: ()=>_pickImage(index),
                                            child: Container(
                                              width: double.infinity,
                                              constraints: const BoxConstraints(
                                                minHeight: 96,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0x4C2797FF),
                                                borderRadius: BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: const Color(0xFF2797FF),
                                                  width: 2,
                                                ),
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                mainAxisAlignment:
                                                MainAxisAlignment.center,
                                                children: [
                                                  if (_parts[index]["bytes"] == null) ...[
                                                    const Icon(
                                                      Icons.cloud_upload_outlined,
                                                      color: Color(0xFF2797FF),
                                                      size: 32,
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Text(
                                                      "Click to upload or drag and drop",
                                                      style: GoogleFonts.manrope(
                                                        color: Color(0xFF2797ff),
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Text(
                                                      "PNG, JPG up to 1MB",
                                                      style: GoogleFonts.manrope(
                                                        color: Color(0xFF636f81),
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                    ),
                                                  ] else ...[
                                                    ClipRRect(
                                                      borderRadius: BorderRadius.circular(
                                                        8,
                                                      ),
                                                      child: Image.memory(
                                                        _parts[index]["bytes"],
                                                        height: 120,
                                                        fit: BoxFit.cover,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Text(
                                                      "Image selected",
                                                      style: GoogleFonts.manrope(
                                                        color: Color(0xFF2797ff),
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ),
                                          SizedBox(height: 8),
                                        ],
                                      ),
                                      TextButton.icon(
                                        onPressed: _addPart,
                                        icon: const Icon(
                                          Icons.add,
                                          color: Colors.blue,
                                        ),
                                        label: const Text("Add Another Part"),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),
                  Padding(
                    padding: EdgeInsets.all(8),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 4,
                            color: Color(0x33000000),
                            offset: Offset(0, 2),
                          ),
                        ],
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Color(0xFFE0E3E7),
                          width: 1.4,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(14),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                SizedBox(width: 8),
                                Icon(
                                  Icons.priority_high_rounded,
                                  color: Color(0xFF780c28),
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Request Details',
                                  style: GoogleFonts.urbanist(
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Color(0xFF174b64),
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12),
                            Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Urgency Level *',
                                  style: GoogleFonts.urbanist(
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Color(0xFF161c24),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                                SizedBox(height: 12),
                              ],
                            ),
                            Wrap(
                              spacing: 24,
                              runSpacing: 8,
                              children: [
                                _urgencyOption('Low'),
                                _urgencyOption('Medium'),
                                _urgencyOption('High'),
                              ],
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Reason for Request *',
                                  style: GoogleFonts.manrope(
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Color(0xFF161c24),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                                SizedBox(height: 8),

                                TextFormField(
                                  controller: _reason,
                                  autofocus: false,
                                  obscureText: false,
                                  decoration: InputDecoration(
                                    hintText: 'Explain why this part is needed',
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFF021036),
                                        width: 1.4,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFF2797FF),
                                        width: 1.4,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    errorBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFFEE4444),
                                        width: 1.4,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    focusedErrorBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0xFFEE4444),
                                        width: 1.4,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    filled: true,
                                    fillColor: Color(0xFFF0F5F9),
                                  ),
                                  style: GoogleFonts.manrope(
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Colors.black,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                  maxLines: 3,
                                  minLines: 3,
                                ),
                                SizedBox(height: 8),
                              ],
                            ),

                            SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  Padding(
                    padding: EdgeInsets.all(8),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 4,
                            color: Color(0x33000000),
                            offset: Offset(0, 2),
                          ),
                        ],
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Color(0xFFE0E3E7),
                          width: 1.4,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(14),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Icon(
                                  Icons.person_outline_rounded,
                                  color: Color(0xFF780c28),
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Requester Information',
                                  style: GoogleFonts.urbanist(
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Color(0xFF08415a),
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                                SizedBox(width: 8),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.max,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Requested By',
                                        style: GoogleFonts.urbanist(
                                          textStyle: Theme.of(context)
                                              .textTheme
                                              .headlineMedium
                                              ?.copyWith(
                                                letterSpacing: 0.0,
                                                color: Color(0xFF161c24),
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      Container(
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: Color(0xFFE0E3E7),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                16,
                                                0,
                                                16,
                                                0,
                                              ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.max,
                                            children: [
                                              Align(
                                                alignment: AlignmentDirectional(
                                                  -1,
                                                  0,
                                                ),
                                                child: Text(
                                                  _requesterName ?? "-",
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Color(
                                                            0xFF161c24,
                                                          ),
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),

                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.max,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Department",
                                        style: GoogleFonts.urbanist(
                                          textStyle: Theme.of(context)
                                              .textTheme
                                              .headlineMedium
                                              ?.copyWith(
                                                letterSpacing: 0.0,
                                                color: Color(0xFF161c24),
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      Container(
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: Color(0xFFE0E3E7),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                16,
                                                0,
                                                16,
                                                0,
                                              ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.max,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  _requesterDepartment ?? '-',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Color(
                                                            0xFF161c24,
                                                          ),
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 16),
                              ],
                            ),

                            Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.max,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Date of Request',
                                        style: GoogleFonts.manrope(
                                          textStyle: Theme.of(context)
                                              .textTheme
                                              .headlineMedium
                                              ?.copyWith(
                                                letterSpacing: 0.0,
                                                color: Color(0xFF161c24),
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Container(
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: Color(0xFFE0E3E7),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                16,
                                                0,
                                                16,
                                                0,
                                              ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.max,
                                            children: [
                                              Align(
                                                alignment: AlignmentDirectional(
                                                  -1,
                                                  0,
                                                ),
                                                child: Text(
                                                  'March 15, 2024',
                                                  style: GoogleFonts.manrope(
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Color(
                                                            0xFF161c24,
                                                          ),
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.max,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(height: 8),
                                      Text(
                                        'Request ID',
                                        style: GoogleFonts.manrope(
                                          textStyle: Theme.of(context)
                                              .textTheme
                                              .headlineMedium
                                              ?.copyWith(
                                                letterSpacing: 0.0,
                                                color: Color(0xFF161c24),
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      Container(
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: Color(0xFFE0E3E7),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Padding(
                                          padding:
                                              EdgeInsetsDirectional.fromSTEB(
                                                16,
                                                0,
                                                16,
                                                0,
                                              ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.max,
                                            children: [
                                              Align(
                                                alignment: AlignmentDirectional(
                                                  -1,
                                                  0,
                                                ),
                                                child: Text(
                                                  'REQ-2024-0315',
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Color(
                                                            0xFF161c24,
                                                          ),
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                              ],
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(24, 0, 24, 0),
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _submitting ? null : _resetForm,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              side: const BorderSide(
                                color: Color(0xFFE0E3E7),
                                width: 1,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              backgroundColor: const Color(
                                0xFF9AA4B2,
                              ), // medium grey (tweak to your theme)
                              foregroundColor: Colors.white,
                            ),
                            child: Text(
                              'Reset Form',
                              style: GoogleFonts.notoSans(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                letterSpacing: 0.0,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _submitting ? null : _submitRequest,
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              backgroundColor: const Color(
                                0xFF22C55E,
                              ), // vibrant green (tweak to your theme)
                              foregroundColor: Colors.white,
                              elevation: 0,
                            ),
                            child: _submitting
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    'Submit Request',
                                    style: GoogleFonts.notoSans(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      letterSpacing: 0.0,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
