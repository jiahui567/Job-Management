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
  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool _submitting = false;
  final TextEditingController _partName = TextEditingController();
  final TextEditingController _partId = TextEditingController();
  final TextEditingController _desc = TextEditingController();
  final TextEditingController _qty = TextEditingController();
  final TextEditingController _reason = TextEditingController();
  final TextEditingController _price = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  XFile? _pickedImage;
  Uint8List? _pickedBytes;   // for web preview/upload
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
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _resetForm() {
    _partName.clear();
    _partId.clear();
    _desc.clear();
    _qty.clear();
    _reason.clear();
    _price.clear();
    setState(() {
      _category = null;
      _unitType = null;
      _expectedDate = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Form reset')),
    );
  }

  String _generateRequestId() {
    final now = DateTime.now();
    return 'REQ-${now.year.toString().padLeft(4,'0')}${now.month.toString().padLeft(2,'0')}${now.day.toString().padLeft(2,'0')}-'
        '${now.hour.toString().padLeft(2,'0')}${now.minute.toString().padLeft(2,'0')}${now.second.toString().padLeft(2,'0')}';
  }



  Future<void> _submitRequest() async {

    final qty = int.tryParse(_qty.text.trim() == '' ? '-1' : _qty.text.trim()) ?? -1;
    final price = double.tryParse(_price.text.trim() == '' ? '-1' : _price.text.trim()) ?? -1;
    if (_category == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }
    if (_unitType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a unit type')),
      );
      return;
    }
    if (_expectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose the expected date')),
      );
      return;
    }
    if (qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quantity must be a positive number')),
      );
      return;
    }

    final sparePart = SparePart(
      partName: _partName.text.trim(),
      partId: _partId.text.trim().isEmpty ? null : _partId.text.trim(),
      category: _category!,
      unitType: _unitType!,
      quantity: qty,
      description: _desc.text.trim(),
      expectedDateNeeded: _expectedDate!,
      requesterName: "will smith",
      department: "mechanic",
      price:price,
      requestedDate: DateTime.now(),
      requestId: _generateRequestId(),
      imagePath: "",
      urgency: ''
    );

    setState(() => _submitting = true);
    try {
      final id = await SparePartController().addSparePart(sparePart);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Spare part created')),
      );
      // Optionally clear or pop:
      // _resetForm();
      // Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create spare part: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expectedDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day), // today onward
      lastDate: DateTime(now.year + 5),
      // (optional) customize the calendar theme
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF2797FF),   // header/bg buttons
            onPrimary: Colors.white,
            onSurface: Color(0xFF021036), // day text
          ),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      setState(() => _expectedDate = picked);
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
          leading:IconButton(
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
                        border: Border.all(color: Color(0xFFE0E3E7), width: 1.4),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(22),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Icon(
                                  Icons.inventory_2_outlined,
                                  color: Color(0xFF780c28),
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Part Information',
                                  style: GoogleFonts.urbanist(
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Color(0xFF08415a),
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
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
                                                color: Color(0xFF161c24),
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      TextFormField(
                                        controller: _partName,
                                        autofocus: false,
                                        obscureText: false,
                                        decoration: InputDecoration(
                                          hintText: 'Enter full part name',
                                          enabledBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Color(0xFF021036),
                                              width: 1.4,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Color(0xFF2797FF),
                                              width: 1.4,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          errorBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Color(0xFFEE4444),
                                              width: 1.4,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          focusedErrorBorder:
                                              OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color(0xFFEE4444),
                                                  width: 1.4,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(8),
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
                                      ),
                                      SizedBox(height: 8),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16,),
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
                                                color: Color(0xFF161c24),
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      TextFormField(
                                        controller:_partId,
                                        autofocus: false,
                                        obscureText: false,
                                        decoration: InputDecoration(
                                          hintText: 'If known',
                                          enabledBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Color(0xFF021036),
                                              width: 1.4,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Color(0xFF2797FF),
                                              width: 1.4,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          errorBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Color(0xFFEE4444),
                                              width: 1.4,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          focusedErrorBorder:
                                              OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color(0xFFEE4444),
                                                  width: 1.4,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(8),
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
                                                color: Color(0xFF161c24),
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      SizedBox(
                                        height: 50,
                                        child: DropdownButtonFormField<String>(
                                          value: _category,
                                          decoration: const InputDecoration(
                                            hintText: 'Select category',
                                            isDense: true,
                                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                            filled: true,
                                            fillColor: Color(0xFFF0F5F9),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(color: Color(0xFF021036), width: 1.4),
                                              borderRadius: BorderRadius.all(Radius.circular(8)),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(color: Color(0xFF2797FF), width: 1.4),
                                              borderRadius: BorderRadius.all(Radius.circular(8)),
                                            ),
                                          ),
                                          icon: const SizedBox.shrink(),
                                          items: _categories.map((e) => DropdownMenuItem<String>(
                                            value: e,
                                            child: Text(
                                              e,
                                              style: GoogleFonts.urbanist(
                                                textStyle: Theme.of(context)
                                                    .textTheme
                                                    .headlineMedium
                                                    ?.copyWith(
                                                  letterSpacing: 0.0,
                                                  color: const Color(0xFF161C24),
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ))
                                              .toList(),
                                          onChanged: (val) => setState(() => _category = val),
                                        ),
                                      ),

                                      const SizedBox(height: 8),
                                    ],
                                  ),
                                ),
                                SizedBox(width:16),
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
                                                color: Color(0xFF161c24),
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      SizedBox(height:8),
                                      SizedBox(
                                        height: 48, // keep height similar to your other fields
                                        child: DropdownButtonFormField<String>(
                                          value: _unitType,
                                          decoration: InputDecoration(
                                            hintText: 'Select unit',
                                            hintStyle: GoogleFonts.urbanist(
                                              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                letterSpacing: 0.0,
                                                color: Color(0xFFa7b1b5),
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            isDense: true,
                                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                            filled: true,
                                            fillColor: Color(0xFFF0F5F9),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(color: Color(0xFF021036), width: 1.4),
                                              borderRadius: BorderRadius.all(Radius.circular(8)),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(color: Color(0xFF2797FF), width: 1.4),
                                              borderRadius: BorderRadius.all(Radius.circular(8)),
                                            ),
                                            errorBorder: OutlineInputBorder(
                                              borderSide: BorderSide(color: Color(0xFFEE4444), width: 1.4),
                                              borderRadius: BorderRadius.all(Radius.circular(8)),
                                            ),
                                            focusedErrorBorder: OutlineInputBorder(
                                              borderSide: BorderSide(color: Color(0xFFEE4444), width: 1.4),
                                              borderRadius: BorderRadius.all(Radius.circular(8)),
                                            ),
                                          ),
                                          items: _unitTypes
                                              .map((e) => DropdownMenuItem<String>(
                                            value: e,
                                            child: Text(
                                              e,
                                              style: GoogleFonts.urbanist(
                                                textStyle: Theme.of(context)
                                                    .textTheme
                                                    .headlineMedium
                                                    ?.copyWith(
                                                  letterSpacing: 0.0,
                                                  color: const Color(0xFF161C24),
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ))
                                              .toList(),
                                          onChanged: (val) => setState(() => _unitType = val),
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
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                                  controller: _desc,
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
                                        width: 1,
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
                                                color: Color(0xFF161c24),
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      TextFormField(
                                        controller: _qty,
                                        autofocus: false,
                                        obscureText: false,
                                        decoration: InputDecoration(
                                          hintText: 'Enter quantity',
                                          enabledBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Color(0xFF021036),
                                              width: 1.4,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Color(0xFF2797FF),
                                              width: 1.4,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          errorBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Color(0xFFEE4444),
                                              width: 1.4,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          focusedErrorBorder:
                                              OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color(0xFFEE4444),
                                                  width: 1.4,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(8),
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
                                        keyboardType: TextInputType.number,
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
                                        'Expected Date Needed *',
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

                                      InkWell(
                                        borderRadius: BorderRadius.circular(8),
                                        onTap: _pickDate,
                                        child: Container(
                                          height: 48,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF0F5F9),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: const Color(0xFF021036), width: 1.4),
                                          ),
                                          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              // label that switches between hint and picked date
                                              Text(
                                                _expectedDate == null
                                                    ? 'Select date'
                                                    : _dateFormat.format(_expectedDate!),
                                                style: GoogleFonts.manrope(
                                                  textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                    letterSpacing: 0.0,
                                                    color: _expectedDate == null
                                                        ? const Color(0xFF636F81) // hint color
                                                        : const Color(0xFF161C24), // selected color
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                              const Icon(Icons.calendar_today_rounded,
                                                  color: Color(0xFF636F81), size: 20),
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
                                        'Price ',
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
                                        controller: _price,
                                        autofocus: false,
                                        obscureText: false,
                                        decoration: InputDecoration(
                                          hintText: 'Enter Price',
                                          enabledBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Color(0xFF021036),
                                              width: 1.4,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Color(0xFF2797FF),
                                              width: 1.4,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          errorBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Color(0xFFEE4444),
                                              width: 1.4,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          focusedErrorBorder:
                                          OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Color(0xFFEE4444),
                                              width: 1.4,
                                            ),
                                            borderRadius:
                                            BorderRadius.circular(8),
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
                                        keyboardType: TextInputType.number,
                                      ),
                                      const SizedBox(height: 8),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),


                              ],
                            ),
                          ],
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
                        border: Border.all(color: Color(0xFFE0E3E7), width: 1.4),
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
                                SizedBox(height:8),
                                InkWell(
                                  child: Container(
                                    width: double.infinity,
                                    constraints: const BoxConstraints(minHeight: 96),
                                    decoration: BoxDecoration(
                                      color: Color(0x4C2797FF),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: Color(0xFF2797FF),
                                        width: 2,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.cloud_upload_outlined,
                                          color: Color(0xFF2797FF),
                                          size: 32,
                                        ),
                                        SizedBox(height: 8),
                                        Text(
                                          'Click to upload or drag and drop',
                                          style: GoogleFonts.manrope(
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .headlineMedium
                                                ?.copyWith(
                                                  letterSpacing: 0.0,
                                                  color: Color(0xFF2797ff),
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                        ),
                                        SizedBox(height: 8),
                                        Text(
                                          'PNG, JPG, PDF up to 10MB',
                                          style: GoogleFonts.manrope(
                                            textStyle: Theme.of(context)
                                                .textTheme
                                                .headlineMedium
                                                ?.copyWith(
                                                  letterSpacing: 0.0,
                                                  color: Color(0xFF636f81),
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                        ),
                                        SizedBox(height:8),
                                      ],
                                    ),
                                  ),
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
                        border: Border.all(color: Color(0xFFE0E3E7), width: 1.4),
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
                                                  _requesterName??"-",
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
                                              EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0,),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.max,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  _requesterDepartment ?? '-',
                                                  maxLines:1,
                                                  overflow: TextOverflow.ellipsis,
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
                                              EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0,),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.max,
                                            children: [
                                              Align(
                                                alignment: AlignmentDirectional(-1, 0,),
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
                                      SizedBox(height:8),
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
                              side: const BorderSide(color: Color(0xFFE0E3E7), width: 1),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              backgroundColor: const Color(0xFF9AA4B2), // medium grey (tweak to your theme)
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
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              backgroundColor: const Color(0xFF22C55E), // vibrant green (tweak to your theme)
                              foregroundColor: Colors.white,
                              elevation: 0,
                            ),
                            child: _submitting
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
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
