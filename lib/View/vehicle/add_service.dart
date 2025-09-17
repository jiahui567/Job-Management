import 'dart:convert';
import 'dart:ui';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_flow/Controller/spare_part_controller.dart';
import 'package:flutter_flow/Controller/vehicleService_controller.dart';
import 'package:intl/intl.dart';
import 'package:flutter_flow/Model/vehicleService_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VMAddServiceWidget extends StatefulWidget {
  final String vehicleId;
  const VMAddServiceWidget({super.key, required this.vehicleId});


  @override
  State<VMAddServiceWidget> createState() => _VMAddServiceWidgetState();
}

class _VMAddServiceWidgetState extends State<VMAddServiceWidget> {
  final _formKey = GlobalKey<FormState>();

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _serviceTypeController = TextEditingController();
  final TextEditingController _serviceDateController = TextEditingController();
  final TextEditingController _mileageController = TextEditingController();
  final TextEditingController _serviceRemarkController = TextEditingController();
  final TextEditingController _mechanicController = TextEditingController();
  final TextEditingController _nextServiceController = TextEditingController();
  DateTime get _todayDateOnly {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }
  XFile? _pickedImage;
  List<Map<String, dynamic>> selectedItems = [];
  SparePartController sparePartController = SparePartController();
  final double taxRate = 0.06;

  final _currency = NumberFormat.currency(symbol: '\RM');
  double get partsTotal {
    return selectedItems.fold<double>(0.0, (sum, item) {
      final qtyRaw = item['quantity'] ?? 0;
      final priceRaw = item['sellPrice'] ?? 0;

      final qty = qtyRaw is String ? int.tryParse(qtyRaw) ?? 0 : (qtyRaw as num).toInt();
      final price = priceRaw is String ? double.tryParse(priceRaw) ?? 0.0 : (priceRaw as num).toDouble();

      return sum + qty * price;
    });
  }

  double get tax => partsTotal * taxRate;
  double get grandTotal => partsTotal + tax;
  bool _saving = false;
  DateTime? _serviceDate;
  final _serviceController = VehicleServiceController();
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _pickedImage = image;
      });
    }
  }
  @override
  void initState() {
    super.initState();

  }

  @override
  void dispose() {

    super.dispose();
  }

  Future<void> _onSave() async {

    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getString('uid');

    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in to add a record.')),
      );
      return; // stop here
    }
    if (_serviceTypeController.text.trim().isEmpty ||
        _mileageController.text.trim().isEmpty ||
        selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill required fields.')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final parts = selectedItems.map<VehicleService>((m) {
        final qty = (m['quantity'] as num).toInt();
        final price = (m['sellPrice'] as num).toDouble();
        return VehicleService(
          partName: m['partName'] ?? '-',
          partId: m['id'] ?? '-',
          quantity: qty,
          unitPrice: price,
          grandTotal: qty * price,
          sparePartDocId: m['id'],
          stockAtService: m['quantity'],
        );
      }).toList();

      final service = Service(
        vehicleId: widget.vehicleId,
        serviceType: _serviceTypeController.text.trim(),
        serviceDate: _serviceDate!,
        mileage: int.tryParse(_mileageController.text.trim()) ?? 0,
        remarks: _serviceRemarkController.text.trim(),
        parts: parts,
        partsTotal: partsTotal,
        taxRate: taxRate,
        taxAmount: tax,
        grandTotal: grandTotal,
        mechanical:_mechanicController.text.trim(),
        nextService:  int.tryParse(_nextServiceController.text.trim()) ?? 0,
      );

      final file = _pickedImage == null ? null : File(_pickedImage!.path);

      await _serviceController.addService(
        service,
        attachment: file,
        decrementStock: true,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service saved.')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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
        backgroundColor:Color(0xFFEFECEC),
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
            'Add Service',
            style: GoogleFonts.urbanist(
              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                letterSpacing: 0.0,
                color: Color(0xFFFAF6F4),
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          actions: [],
          centerTitle: false,
          elevation: 0,
        ),
        body: SafeArea(
          top: true,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                  child: SingleChildScrollView(
                    child: Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          SizedBox(height:16),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Color(0xFFFAF6F4),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Color(0xFF021036),
                                width:2
                              ),

                            ),
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Service Information',
                                    style: GoogleFonts.urbanist(
                                      textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                        letterSpacing: 0.0,
                                        color: Colors.black,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height:8),
                                  TextFormField(
                                    controller:_serviceTypeController,
                                    autofocus: true,
                                    textCapitalization: TextCapitalization.words,
                                    textInputAction: TextInputAction.next,
                                    obscureText: false,
                                    decoration: InputDecoration(
                                      hintText:
                                      'Service Type (e.g., Oil Change, Brake Service)',
                                      hintStyle: GoogleFonts.urbanist(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Color(0xFFA7B1B5),
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color:Color(0xFFE0E3E7),
                                          width: 2,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: Color(0xFF4B39EF),
                                          width: 2,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderSide: const BorderSide(
                                          color: Color(0xFFEE4444), // visible red
                                          width: 2,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      focusedErrorBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: Color(0x00000000),
                                          width: 2,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      filled: true,
                                      fillColor: Color(0xFFF1F4F8),
                                    ),
                                    style: GoogleFonts.urbanist(
                                      textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                        letterSpacing: 0.0,
                                        color: Colors.black,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Service type is required' : null,
                                    inputFormatters: [
                                      if (!(Platform.isAndroid || Platform.isIOS))
                                        TextInputFormatter.withFunction((oldValue, newValue) {
                                          String capitalized = newValue.text
                                              .split(' ')
                                              .map((word) => word.isEmpty
                                              ? word
                                              : word[0].toUpperCase() + word.substring(1))
                                              .join(' ');
                                          return TextEditingValue(
                                            text: capitalized,
                                            selection: newValue.selection,
                                          );
                                        }),
                                    ],
                                  ),
                                  SizedBox(height:8),
                                  Row(
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          controller: _serviceDateController,
                                          validator: (v) {
                                            if (v == null || v.trim().isEmpty) return 'Service date is required';
                                            if (_serviceDate == null) return 'Please pick a service date';
                                            return null;
                                          },

                                          readOnly: true, // Prevent manual typing
                                          onTap: () async {
                                            final today = _todayDateOnly;
                                            final initial = (_serviceDate != null && !_serviceDate!.isBefore(today))
                                                ? _serviceDate!
                                                : today;

                                            final picked = await showDatePicker(
                                              context: context,
                                              initialDate: initial,
                                              firstDate: today,
                                              lastDate: DateTime(2100),
                                              selectableDayPredicate: (day) {
                                                final d = DateTime(day.year, day.month, day.day);
                                                return !d.isBefore(today);
                                              },
                                            );
                                            if (picked != null) {
                                              _serviceDate = picked;
                                              _serviceDateController.text = DateFormat('dd/MM/yyyy').format(picked);
                                              setState(() {});
                                            }
                                          },
                                          decoration: InputDecoration(
                                            hintText: 'Service Date',
                                            hintStyle: GoogleFonts.urbanist(
                                              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                letterSpacing: 0.0,
                                                color: Color(0xFFA7B1B5),
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0xFFE0E3E7),
                                                width: 1,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0xFF4B39EF),
                                                width: 1,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            filled: true,
                                            fillColor: Color(0xFFF1F4F8),
                                            suffixIcon: Icon(
                                              Icons.calendar_today,
                                              color: Color(0xFF57636C),
                                              size: 20,
                                            ),
                                          ),
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width:8),
                                      Expanded(
                                        child: TextFormField(
                                          controller: _mileageController,
                                          textInputAction: TextInputAction.next,
                                          obscureText: false,
                                          decoration: InputDecoration(
                                            hintText: 'Mileage (KM)',
                                            hintStyle: GoogleFonts.urbanist(
                                              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                letterSpacing: 0.0,
                                                color: Color(0xFFA7B1B5),
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color:Color(0xFFE0E3E7),
                                                width: 2,
                                              ),
                                              borderRadius:
                                              BorderRadius.circular(8),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color:Color(0xFF4B39EF),
                                                width: 2,
                                              ),
                                              borderRadius:
                                              BorderRadius.circular(8),
                                            ),
                                            errorBorder: OutlineInputBorder(
                                              borderSide: const BorderSide(
                                                color: Color(0xFFEE4444), // visible red
                                                width: 2,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            focusedErrorBorder:
                                            OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0x00000000),
                                                width: 1,
                                              ),
                                              borderRadius:
                                              BorderRadius.circular(8),
                                            ),
                                            filled: true,
                                            fillColor:Color(0xFFF1F4F8),
                                          ),
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          validator: (v) {
                                            if (v == null || v.trim().isEmpty) return 'Mileage is required';
                                            final n = int.tryParse(v.trim());
                                            if (n == null || n < 0) return 'Enter a valid non-negative number';
                                            return null;
                                          },

                                          keyboardType: TextInputType.number,
                                          inputFormatters: [
                                            FilteringTextInputFormatter.digitsOnly,
                                          ],
                                        ),
                                      ),
                                      SizedBox(width:8),
                                    ],
                                  ),
                                  SizedBox(height:16),
                                  Row(
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          controller:_mechanicController,
                                          autofocus: true,
                                          textCapitalization: TextCapitalization.words,
                                          textInputAction: TextInputAction.next,
                                          obscureText: false,
                                          decoration: InputDecoration(
                                            hintText:
                                            'Mechanic Name',
                                            hintStyle: GoogleFonts.urbanist(
                                              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                letterSpacing: 0.0,
                                                color: Color(0xFFA7B1B5),
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color:Color(0xFFE0E3E7),
                                                width: 2,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0xFF4B39EF),
                                                width: 2,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            errorBorder: OutlineInputBorder(
                                              borderSide: const BorderSide(
                                                color: Color(0xFFEE4444), // visible red
                                                width: 2,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            focusedErrorBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0x00000000),
                                                width: 1,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            filled: true,
                                            fillColor: Color(0xFFF1F4F8),
                                          ),
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          validator: (value) {
                                            // Your own validator logic
                                            if (value == null || value.isEmpty) {
                                              return 'Please enter text';
                                            }
                                            return null;
                                          },
                                          inputFormatters: [
                                            if (!(Platform.isAndroid || Platform.isIOS))
                                              TextInputFormatter.withFunction((oldValue, newValue) {
                                                String capitalized = newValue.text
                                                    .split(' ')
                                                    .map((word) => word.isEmpty
                                                    ? word
                                                    : word[0].toUpperCase() + word.substring(1))
                                                    .join(' ');
                                                return TextEditingValue(
                                                  text: capitalized,
                                                  selection: newValue.selection,
                                                );
                                              }),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width:8),
                                      Expanded(
                                        child: TextFormField(
                                          controller: _nextServiceController,
                                          textInputAction: TextInputAction.next,
                                          obscureText: false,
                                          decoration: InputDecoration(
                                            hintText: 'Next Service (KM)',
                                            hintStyle: GoogleFonts.urbanist(
                                              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                letterSpacing: 0.0,
                                                color: Color(0xFFA7B1B5),
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color:Color(0xFFE0E3E7),
                                                width: 2,
                                              ),
                                              borderRadius:
                                              BorderRadius.circular(8),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color:Color(0xFF4B39EF),
                                                width: 2,
                                              ),
                                              borderRadius:
                                              BorderRadius.circular(8),
                                            ),
                                            errorBorder: OutlineInputBorder(
                                              borderSide: const BorderSide(
                                                color: Color(0xFFEE4444), // visible red
                                                width: 2,
                                              ),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            focusedErrorBorder:
                                            OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(0x00000000),
                                                width: 1,
                                              ),
                                              borderRadius:
                                              BorderRadius.circular(8),
                                            ),
                                            filled: true,
                                            fillColor:Color(0xFFF1F4F8),
                                          ),
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.black,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          keyboardType: TextInputType.number,
                                          inputFormatters: [
                                            FilteringTextInputFormatter.digitsOnly,
                                          ],
                                          validator: (v) {
                                            if (v == null || v.trim().isEmpty) return 'Next service is required';
                                            final next = int.tryParse(v.trim());
                                            if (next == null || next < 0) return 'Enter a valid non-negative number';

                                            final curText = _mileageController.text.trim();
                                            final cur = int.tryParse(curText);
                                            if (cur == null) return 'Enter a valid current mileage';

                                            if (next <= cur) return 'Next service must be greater than current mileage ($cur KM)';
                                            return null;
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height:12),

                          SizedBox(height:12),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Color(0xFFFAF6F4),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Color(0xFF021036),
                                width:2
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Parts & Services',
                                        style: GoogleFonts.urbanist(
                                          textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                            letterSpacing: 0.0,
                                            color: Colors.black,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      ElevatedButton.icon(
                                        onPressed: () async {
                                          final selectedPart = await showModalBottomSheet<Map<String, dynamic>>(
                                            context: context,
                                            isScrollControlled: true,
                                            builder: (context) {
                                              return FutureBuilder<List<Map<String, dynamic>>>(
                                                future: sparePartController.fetchSpareParts(),
                                                builder: (context, snapshot) {
                                                  if (!snapshot.hasData) {
                                                    return const Center(child: CircularProgressIndicator());
                                                  }
                                                  final parts = snapshot.data!;
                                                  if (parts.isEmpty) {
                                                    return const SizedBox(
                                                      height: 280,
                                                      child: Center(child: Text('No spare parts found.')),
                                                    );
                                                  }

                                                  return DraggableScrollableSheet(
                                                    expand: false,
                                                    initialChildSize: 0.6,
                                                    minChildSize: 0.4,
                                                    maxChildSize: 0.95,
                                                    builder: (_, controller) {
                                                      return Material(
                                                        color: Colors.white,
                                                        child: ListView.builder(
                                                          controller: controller,
                                                          itemCount: parts.length,
                                                          itemBuilder: (context, index) {
                                                            final part = parts[index];
                                                            final qty = (part['quantity'] ?? 0) as int;
                                                            final disabled = qty <= 0;

                                                            return ListTile(
                                                              enabled: !disabled,
                                                              leading: CircleAvatar(
                                                                backgroundColor: const Color(0xFFE0E3E7),
                                                                child: Text(
                                                                  (part['partName'] as String?)?.trim().isNotEmpty == true
                                                                      ? (part['partName'] as String).substring(0, 1).toUpperCase()
                                                                      : '?',
                                                                ),
                                                              ),
                                                              title: Text(part['partName'] ?? 'No Name'),
                                                              subtitle: Text(
                                                                'Part ID: ${part['partId'] ?? '-'} • Stock: $qty • \$${((part['sellPrice'] ?? 0) as num).toStringAsFixed(2)}',
                                                              ),
                                                              trailing: disabled
                                                                  ? const Chip(
                                                                label: Text('Out of stock'),
                                                                backgroundColor: Color(0xFFFFE5E5),
                                                              )
                                                                  : null,
                                                              onTap: disabled ? null : () => Navigator.pop(context, part),
                                                            );
                                                          },
                                                        ),
                                                      );
                                                    },
                                                  );
                                                },
                                              );
                                            },
                                          );

                                          if (selectedPart != null) {
                                            setState(() {
                                              selectedItems.add({
                                                'id': selectedPart['id'],
                                                'partName': selectedPart['partName'],
                                                'partId': selectedPart['partId'],
                                                'quantity': 1,
                                                'stock': selectedPart['quantity'] ?? 0,
                                                'sellPrice': (selectedPart['sellPrice'] ?? 0.0).toDouble(),
                                                // 'imageUrl': selectedPart['imageUrl'],
                                              });
                                            });
                                          }
                                        },
                                        icon: const Icon(
                                          Icons.add_rounded,
                                          size: 16,
                                          color: Color(0xFFFAF6F4), // iconColor
                                        ),
                                        label: Text(
                                          'Add Item',
                                          style: GoogleFonts.notoSans(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: const Color(0xFFFAF6F4),
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          minimumSize: const Size(0, 32), // height: 32
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          backgroundColor: const Color(0xFF2CA212),
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                        ),
                                      )

                                    ],
                                  ),
                                  SizedBox(height:8),
                                  Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F4F8),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: const Color(0xFFE0E3E7), width: 1),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: selectedItems.isEmpty
                                          ? Center(
                                        child: Text(
                                          'No items added yet.',
                                          style: GoogleFonts.urbanist(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: const Color(0xFF57636C),
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      )
                                          : ListView.separated(
                                        shrinkWrap: true,
                                        physics: const NeverScrollableScrollPhysics(),
                                        itemCount: selectedItems.length,
                                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                                        itemBuilder: (context, i) {
                                          final item = selectedItems[i];
                                          final inStock = (item['quantity'] ?? 0) > 0;
                                          final qty = item['quantity'] as int;
                                          final price = (item['sellPrice'] as double);
                                          final lineTotal = price * qty;

                                          return Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [

                                              // if (item['imagePath'] != null)
                                              //   ClipRRect(
                                              //     borderRadius: BorderRadius.circular(8),
                                              //     child: Image.memory(
                                              //       base64Decode(item['imagePath']),
                                              //       width: 56,
                                              //       height: 56,
                                              //       fit: BoxFit.cover,
                                              //     ),
                                              //   )
                                              // else
                                              //   const SizedBox(width: 0, height: 0),
                                              //
                                              // if (item['imageUrl'] != null) const SizedBox(width: 10),

                                              // Details
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      item['partName'] ?? '-',
                                                      style: GoogleFonts.urbanist(
                                                        textStyle: Theme.of(context)
                                                            .textTheme
                                                            .headlineMedium
                                                            ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Colors.black,
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                    Text(
                                                      'Part ID: ${item['partId'] ?? '-'}',
                                                      style: GoogleFonts.urbanist(
                                                        textStyle: Theme.of(context)
                                                            .textTheme
                                                            .headlineMedium
                                                            ?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: const Color(0xFF57636C),
                                                          fontSize: 12,
                                                          fontWeight: FontWeight.w500,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 6),
                                                    Row(
                                                      children: [
                                                        Container(
                                                          decoration: BoxDecoration(
                                                            color: inStock
                                                                ? const Color(0xFF04A24C)
                                                                : const Color(0xFFE21C3D),
                                                            borderRadius: BorderRadius.circular(12),
                                                          ),
                                                          padding:
                                                          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                          child: Text(
                                                            inStock ? 'In Stock' : 'Out of Stock',
                                                            style: GoogleFonts.notoSans(
                                                              textStyle: Theme.of(context)
                                                                  .textTheme
                                                                  .headlineMedium
                                                                  ?.copyWith(
                                                                letterSpacing: 0.0,
                                                                color: Colors.white,
                                                                fontSize: 10,
                                                                fontWeight: FontWeight.w600,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        const SizedBox(width: 10),

                                                        Row(
                                                          children: [
                                                            IconButton(
                                                              visualDensity: VisualDensity.compact,
                                                              onPressed: qty > 1
                                                                  ? () => setState(() {
                                                                item['quantity'] = qty - 1;
                                                              })
                                                                  : null,
                                                              icon: const Icon(Icons.remove, size: 18),
                                                            ),
                                                            Text(
                                                              'Qty: $qty',
                                                              style: GoogleFonts.urbanist(
                                                                textStyle: Theme.of(context)
                                                                    .textTheme
                                                                    .headlineMedium
                                                                    ?.copyWith(
                                                                  letterSpacing: 0.0,
                                                                  color: const Color(0xFF57636C),
                                                                  fontSize: 12,
                                                                  fontWeight: FontWeight.w600,
                                                                ),
                                                              ),
                                                            ),
                                                            IconButton(
                                                              visualDensity: VisualDensity.compact,
                                                              onPressed: () => setState(() {
                                                                // (optional) cap by stock
                                                                final cap = (item['stock'] ?? 999999) as int;
                                                                if (qty < cap) item['quantity'] = qty + 1;
                                                              }),
                                                              icon: const Icon(Icons.add, size: 18),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              // price + remove
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.end,
                                                children: [
                                                  Text(
                                                    '\$${price.toStringAsFixed(2)}',
                                                    style: GoogleFonts.urbanist(
                                                      textStyle: Theme.of(context)
                                                          .textTheme
                                                          .headlineMedium
                                                          ?.copyWith(
                                                        letterSpacing: 0.0,
                                                        color: Colors.black,
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                    'Total: \$${lineTotal.toStringAsFixed(2)}',
                                                    style: GoogleFonts.urbanist(
                                                      textStyle: Theme.of(context)
                                                          .textTheme
                                                          .headlineMedium
                                                          ?.copyWith(
                                                        letterSpacing: 0.0,
                                                        color: const Color(0xFF57636C),
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                  IconButton(
                                                    icon: const Icon(Icons.close_rounded,
                                                        color: Color(0xFFE21C3D), size: 18),
                                                    onPressed: () => setState(() => selectedItems.removeAt(i)),
                                                    iconSize: 24,
                                                    padding: EdgeInsets.zero,
                                                    constraints: const BoxConstraints(),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  SizedBox(height:8),

                                  SizedBox(height:16),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height:12),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Color(0x4F507583),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Color(0xFF021036),
                                width: 2,
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Cost Summary',
                                    style: GoogleFonts.urbanist(
                                      textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                        letterSpacing: 0.0,
                                        color: Colors.black,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height:8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Parts Total:',
                                        style: GoogleFonts.urbanist(
                                          textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                            color: Colors.black, fontSize: 16, fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        _currency.format(partsTotal), // or: money(partsTotal)
                                        style: GoogleFonts.urbanist(
                                          textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                            color: Colors.black, fontSize: 16, fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Tax (6%):',
                                        style: GoogleFonts.urbanist(
                                          textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                            color: Colors.black, fontSize: 16, fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        _currency.format(tax), // or: money(tax)
                                        style: GoogleFonts.urbanist(
                                          textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                            color: Colors.black, fontSize: 16, fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Divider(thickness: 3, color: Color(0xFFE0E3E7)),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Total Cost:',
                                        style: GoogleFonts.urbanist(
                                          textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                            color: Colors.black, fontSize: 20, fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        _currency.format(grandTotal), // or: money(grandTotal)
                                        style: GoogleFonts.urbanist(
                                          textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                            color: Colors.black, fontSize: 20, fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height:16),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height:12),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Color(0xFFFAF6F4),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Color(0xFF021036),
                                width:2
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Additional Notes',
                                    style: GoogleFonts.urbanist(
                                      textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                        letterSpacing: 0.0,
                                        color: Colors.black,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  TextFormField(
                                    controller: _serviceRemarkController,
                                    textCapitalization:
                                    TextCapitalization.sentences,
                                    textInputAction: TextInputAction.done,
                                    obscureText: false,
                                    decoration: InputDecoration(
                                      hintText:
                                      'Add any additional notes about the service...',
                                      hintStyle: GoogleFonts.urbanist(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Color(0xFFA7B1B5),
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: Color(0xFFE0E3E7),
                                          width: 2,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: Color(0xFF4B39EF),
                                          width: 2,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderSide: const BorderSide(
                                          color: Color(0xFF000000), // visible red
                                          width: 2,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      focusedErrorBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: Color(0x00000000),
                                          width: 1,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      filled: true,
                                      fillColor: Color(0xFFF1F4F8),
                                    ),
                                    style: GoogleFonts.urbanist(
                                      textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                        letterSpacing: 0.0,
                                        color: Colors.black,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    maxLines: 4,
                                    minLines: 3,
                                    keyboardType: TextInputType.multiline,

                                    inputFormatters: [
                                      if (!(Platform.isAndroid || Platform.isIOS))
                                        TextInputFormatter.withFunction((oldValue, newValue) {
                                          String capitalized = newValue.text
                                              .split(' ')
                                              .map((word) => word.isEmpty
                                              ? word
                                              : word[0].toUpperCase() + word.substring(1))
                                              .join(' ');
                                          return TextEditingValue(
                                            text: capitalized,
                                            selection: newValue.selection,
                                          );
                                        }),
                                    ],
                                  ),
                                  SizedBox(height:16),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height:12),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Color(0xFFFAF6F4),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Color(0xFF021036),
                                width:2
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Attachments',
                                    style: GoogleFonts.urbanist(
                                      textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                        letterSpacing: 0.0,
                                        color: Colors.black,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () => _pickImage(),
                                          child: Align(
                                            alignment: AlignmentDirectional(0, 0),
                                            child: Container(
                                              width: 80,
                                              height: 90,
                                              decoration: BoxDecoration(
                                                color: Color(0xFFF1F4F8),
                                                borderRadius:
                                                BorderRadius.circular(8),
                                                border: Border.all(
                                                  color:Color(0xFFE0E3E7),
                                                  width: 2,
                                                ),
                                              ),
                                              child: _pickedImage == null
                                              ? Padding(
                                                padding: EdgeInsets.all(16),
                                                child: Column(
                                                  mainAxisSize: MainAxisSize.max,
                                                  mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                      Icons.add_photo_alternate_outlined,
                                                      color: Color(0xFF57636C),
                                                      size: 24,
                                                    ),
                                                    Text(
                                                      'Add Photo',
                                                      textAlign: TextAlign.center,
                                                      style: GoogleFonts.urbanist(
                                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                          letterSpacing: 0.0,
                                                          color: Colors.black,
                                                          fontSize: 10,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              )
                                              : ClipRRect(
                                                  borderRadius: BorderRadius.circular(8),
                                                  child: Image.file(
                                                    File(_pickedImage!.path),
                                                    fit: BoxFit.cover,
                                                    width: double.infinity,
                                                    height: double.infinity,
                                                  ),
                                                ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width:12),
                                    ],
                                  ),
                                  SizedBox(height:16),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height:12),
                          Align(
                            alignment: AlignmentDirectional(0, 0),
                            child: Padding(
                              padding:
                              EdgeInsetsDirectional.fromSTEB(30, 0, 30, 0),
                              child: InkWell(
                                onTap: _saving ? null : _onSave,
                                borderRadius: BorderRadius.circular(30),
                                child: Container(
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Color(0xFF2CA212),
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(12),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Padding(
                                          padding: EdgeInsetsDirectional.fromSTEB(8, 0, 8, 0),
                                          child: Icon(
                                            Icons.save_rounded,
                                            color:Colors.white,
                                            size: 24,
                                          ),
                                        ),
                                        Text(
                                          'Save Service Record',
                                          style: GoogleFonts.notoSans(
                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              letterSpacing: 0.0,
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height:80),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
