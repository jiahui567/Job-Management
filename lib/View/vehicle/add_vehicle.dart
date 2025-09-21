
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_flow/Controller/customer_controller.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Controller/vehicle_controller.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:image_picker/image_picker.dart';
class VMAddVehicleWidget extends StatefulWidget {
  const VMAddVehicleWidget({super.key});


  @override
  State<VMAddVehicleWidget> createState() => _VMAddVehicleWidgetState();
}

class _VMAddVehicleWidgetState extends State<VMAddVehicleWidget> {
  final _formKey = GlobalKey<FormState>();

  void _showSnack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }
  String? _selectedCustomerPhone;

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  final scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _vehicleMakeController = TextEditingController();
  final TextEditingController _vehicleModelController = TextEditingController();
  final TextEditingController _vehicleVinController = TextEditingController();
  final TextEditingController _plateController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _remarkController = TextEditingController();
  final TextEditingController _colorController = TextEditingController();
  final TextEditingController _mileageController = TextEditingController();
  final TextEditingController _engineController = TextEditingController();
  String? _selectedCustomerId;
  String? _selectedCustomerName;
  final vehicleService = VehicleService();
  final CustomerController _customerService = CustomerController();
  String? _selectedFuelType;
  final ImagePicker _picker = ImagePicker();
  XFile? _pickedImage;
  String? _base64Image;
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    _vehicleMakeController.dispose();
    _vehicleModelController.dispose();
    _vehicleVinController.dispose();
    _plateController.dispose();
    _yearController.dispose();
    _remarkController.dispose();
    _colorController.dispose();
    _mileageController.dispose();
    _engineController.dispose();

  }
  Future<void> _selectCustomer() async {
    final searchCtrl = TextEditingController();
    String query = '';

    final picked = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => FocusScope.of(context).unfocus(),
              child: SafeArea(
                child: SizedBox(
                  height: 520,
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 12,
                      bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                    ),
                    child: Column(
                      children: [
                        // grabber
                        Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Select Customer',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // 🔎 Search box
                        TextField(
                          controller: searchCtrl,
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: 'Search by name or phone…',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: query.isEmpty
                                ? null
                                : IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                searchCtrl.clear();
                                setModalState(() => query = '');
                              },
                            ),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onChanged: (v) => setModalState(() => query = v.trim()),
                          onSubmitted: (v) {
                            FocusScope.of(context).unfocus(); // hide keyboard when press Enter
                          },
                        ),
                        const SizedBox(height: 8),

                        Expanded(
                          child: FutureBuilder<QuerySnapshot>(
                            future: FirebaseFirestore.instance
                                .collection('customers')
                                .orderBy('createdAt', descending: true)
                                .limit(50)
                                .get(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) {
                                return const Center(child: CircularProgressIndicator());
                              }
                              final docs = snapshot.data!.docs;

                              // Filter locally
                              final q = query.toLowerCase();
                              final filtered = q.isEmpty
                                  ? docs
                                  : docs.where((d) {
                                final data = d.data() as Map<String, dynamic>;
                                final name = (data['name'] ?? '').toString().toLowerCase();
                                final phone = (data['phone'] ?? '').toString().toLowerCase();
                                return name.contains(q) || phone.contains(q);
                              }).toList();

                              if (filtered.isEmpty) {
                                return const Center(child: Text('No customers found.'));
                              }

                              return ListView.separated(
                                itemCount: filtered.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 8),
                                itemBuilder: (context, index) {
                                  final d = filtered[index];
                                  final data = d.data() as Map<String, dynamic>;
                                  final name = (data['name'] ?? '').toString();
                                  final phone = (data['phone'] ?? '').toString();

                                  return Material(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      shape: RoundedRectangleBorder(
                                        side: const BorderSide(color: Color(0xFFE0E3E7)),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      leading: CircleAvatar(
                                        backgroundColor: const Color(0xFF021036),
                                        child: Text(
                                          _initials(name),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                      subtitle: Text(phone),
                                      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.black38),
                                      onTap: () {
                                        FocusScope.of(context).unfocus();
                                        Navigator.pop(context, {
                                          'id': d.id,
                                          'name': name,
                                          'phone': phone,
                                        });
                                      },
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedCustomerId = picked['id'] as String?;
        _selectedCustomerName = picked['name'] as String?;
        _selectedCustomerPhone = picked['phone'] as String?;
      });
    }
  }




  Future<void> _pickImage() async {
    // 1) Let user choose source
    final source = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, 'camera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, 'gallery'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (source == null) return; // cancelled

    // 2) Ask permission
    try {
      if (source == 'camera') {
        final cam = await Permission.camera.request();
        if (!cam.isGranted) {
          if (cam.isPermanentlyDenied) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Camera permission permanently denied. Open Settings to enable.'),
                action: SnackBarAction(label: 'Settings', onPressed: openAppSettings),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Camera permission is required')));
          }
          return;
        }
      } else {
        final ok = await _requestMediaAccessPermission();
        if (!ok) return;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Permission error: $e')));
      return;
    }

    // 3) Pick and preview (do NOT save yet)
    final XFile? image = await _picker.pickImage(
      source: source == 'camera' ? ImageSource.camera : ImageSource.gallery,
      preferredCameraDevice: CameraDevice.rear,
      imageQuality: 85,
      maxWidth: 1920,
      maxHeight: 1920,
    );

    if (image == null) return;

    final bytes = await image.readAsBytes();
    if (!mounted) return;
    setState(() {
      _pickedImage = image;          // drives the UI preview
      _base64Image = base64Encode(bytes); // what you'll persist on "Add Vehicle"
    });
  }
  Future<bool> _requestMediaAccessPermission() async {
    if (Platform.isAndroid) {
      final info = await DeviceInfoPlugin().androidInfo;
      final sdk = info.version.sdkInt;
      if (sdk >= 33) {
        final p = await Permission.photos.request(); // READ_MEDIA_IMAGES
        if (p.isGranted) return true;
        if (p.isPermanentlyDenied) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Photos permission permanently denied. Open Settings to enable.'),
              action: SnackBarAction(label: 'Settings', onPressed: openAppSettings),
            ),
          );
          return false;
        }
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Photos permission is required')));
        return false;
      } else {
        final p = await Permission.storage.request();
        if (p.isGranted) return true;
        if (p.isPermanentlyDenied) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Storage permission permanently denied. Open Settings to enable.'),
              action: SnackBarAction(label: 'Settings', onPressed: openAppSettings),
            ),
          );
          return false;
        }
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Storage permission is required')));
        return false;
      }
    } else if (Platform.isIOS) {
      final p = await Permission.photos.request();
      if (p.isGranted) return true;
      if (p.isPermanentlyDenied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Photos permission permanently denied. Open Settings to enable.'),
            action: SnackBarAction(label: 'Settings', onPressed: openAppSettings),
          ),
        );
        return false;
      }
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Photos permission is required')));
      return false;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unsupported platform')));
      return false;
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
        backgroundColor: Color(0xFFEFECEC),
        appBar: AppBar(
          backgroundColor: Color(0xFF021036),
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_rounded,
              color: const Color(0xFFFAF6F4),
              size: 30,
            ),
            onPressed: () {
              Navigator.pop(context);
            },
            iconSize: 60,
            padding: EdgeInsets.zero,
          ),
          title: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(25, 0, 0, 0),
            child: Text(
              'Add Vehicle',
              style: GoogleFonts.urbanist(
                textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  letterSpacing: 0.0,
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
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
            decoration: BoxDecoration(
              color: Color(0xFFEFECEC),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height:16),
                          Container(
                            width: double.infinity,
                            height: 120,
                            decoration: BoxDecoration(
                              color: Color(0xFFFAF6F4),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color:
                                Color(0xFF021036),
                                width: 2,
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.directions_car_rounded,
                                    color: Color(0xFF021036),
                                    size: 48,
                                  ),
                                  Padding(
                                    padding: EdgeInsetsDirectional.fromSTEB(0, 8, 0, 0),
                                    child: Text(
                                      'Vehicle Information',
                                      style: GoogleFonts.urbanist(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Color(0xFF021036),
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height:16),
                          Form(
                            key: _formKey,
                            autovalidateMode: AutovalidateMode.disabled,
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Column(
                                  mainAxisSize: MainAxisSize.max,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Vehicle Make',
                                      style: GoogleFonts.notoSans(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Colors.black,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height:8),
                                    TextFormField(
                                      controller: _vehicleMakeController,
                                      autofocus: true,
                                      textCapitalization:
                                      TextCapitalization.words,
                                      textInputAction: TextInputAction.next,
                                      obscureText: false,
                                      decoration: InputDecoration(
                                        hintText: 'e.g., Toyota, Honda, Ford',
                                        hintStyle: GoogleFonts.urbanist(
                                          textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                            letterSpacing: 0.0,
                                            color: Color(0xFFA7B1B5),
                                            fontSize: 16,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0xFF233D4A),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0x00000000),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        errorBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0x00000000),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        focusedErrorBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0x00000000),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        filled: true,
                                        fillColor: Color(0xFFFAF6F4),
                                        contentPadding:
                                        EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
                                      ),
                                      style: GoogleFonts.urbanist(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Colors.black,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Vehicle make is required' : null,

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
                                  ],
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.max,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Vehicle Model',
                                      style: GoogleFonts.notoSans(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Colors.black,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height:8),
                                    TextFormField(
                                      controller: _vehicleModelController,
                                      textCapitalization:
                                      TextCapitalization.words,
                                      textInputAction: TextInputAction.next,
                                      obscureText: false,
                                      decoration: InputDecoration(
                                        hintText: 'e.g., Camry, Civic, F-150',
                                        hintStyle: GoogleFonts.urbanist(
                                          textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                            letterSpacing: 0.0,
                                            color: Color(0xFFA7B1B5),
                                            fontSize: 16,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0xFF233D4A),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0x00000000),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        errorBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0x00000000),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        focusedErrorBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0x00000000),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        filled: true,
                                        fillColor: Color(0xFFFAF6F4),
                                        contentPadding:
                                        EdgeInsetsDirectional.fromSTEB(
                                            16, 16, 16, 16),
                                      ),
                                      style: GoogleFonts.urbanist(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Colors.black,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Vehicle model is required' : null,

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
                                  ],
                                ),
                                SizedBox(height:16),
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
                                            'Year',
                                            style: GoogleFonts.notoSans(
                                              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                letterSpacing: 0.0,
                                                color: Colors.black,
                                                fontSize: 18,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          SizedBox(height:8),
                                          TextFormField(
                                            controller: _yearController,
                                            textInputAction: TextInputAction.next,
                                            inputFormatters: [
                                              FilteringTextInputFormatter.digitsOnly,
                                            ],
                                            validator: (value) {
                                              if (value == null || value.isEmpty) {
                                                return 'Year cannot be empty';
                                              }
                                              return null;
                                            },
                                            obscureText: false,
                                            decoration: InputDecoration(
                                              hintText: '2024',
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
                                                  color: Color(0xFF021036),
                                                  width: 1,
                                                ),
                                                borderRadius:
                                                BorderRadius.circular(12),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color(0x00000000),
                                                  width: 1,
                                                ),
                                                borderRadius:
                                                BorderRadius.circular(12),
                                              ),
                                              errorBorder: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color(0x00000000),
                                                  width: 1,
                                                ),
                                                borderRadius:
                                                BorderRadius.circular(12),
                                              ),
                                              focusedErrorBorder:
                                              OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color(0x00000000),
                                                  width: 1,
                                                ),
                                                borderRadius:
                                                BorderRadius.circular(12),
                                              ),
                                              filled: true,
                                              fillColor:Color(0xFFFAF6F4),
                                              contentPadding:
                                              EdgeInsetsDirectional
                                                  .fromSTEB(16, 16, 16, 16),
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

                                          ),
                                          SizedBox(height:8),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width:10),
                                    Expanded(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.max,
                                        mainAxisAlignment:
                                        MainAxisAlignment.start,
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Color',
                                            style: GoogleFonts.notoSans(
                                              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                letterSpacing: 0.0,
                                                color: Colors.black,
                                                fontSize: 18,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          SizedBox(height:8),
                                          TextFormField(
                                            controller: _colorController,
                                            textCapitalization: TextCapitalization.words,
                                            textInputAction: TextInputAction.next,
                                            obscureText: false,
                                            decoration: InputDecoration(
                                              hintText: 'White',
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
                                                  color:Color(0xFF021036),
                                                  width: 1,
                                                ),
                                                borderRadius:
                                                BorderRadius.circular(12),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color(0x00000000),
                                                  width: 1,
                                                ),
                                                borderRadius:
                                                BorderRadius.circular(12),
                                              ),
                                              errorBorder: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color(0x00000000),
                                                  width: 1,
                                                ),
                                                borderRadius:
                                                BorderRadius.circular(12),
                                              ),
                                              focusedErrorBorder:
                                              OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color(0x00000000),
                                                  width: 1,
                                                ),
                                                borderRadius:
                                                BorderRadius.circular(12),
                                              ),
                                              filled: true,
                                              fillColor:Color(0xFFFAF6F4),
                                              contentPadding:
                                              EdgeInsetsDirectional
                                                  .fromSTEB(16, 16, 16, 16),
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
                                                      .map((word) => word.isEmpty ? word : word[0].toUpperCase() + word.substring(1))
                                                      .join(' ');
                                                  return TextEditingValue(
                                                    text: capitalized,
                                                    selection: newValue.selection,
                                                  );
                                                }),
                                            ],
                                          ),
                                          SizedBox(height:8),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width:12),
                                  ],
                                ),
                                SizedBox(height:16),
                                Column(
                                  mainAxisSize: MainAxisSize.max,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height:8),
                                    Text(
                                      'Vehicle Identification Number (VIN)',
                                      style: GoogleFonts.notoSans(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Colors.black,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height:8),
                                    TextFormField(
                                      controller: _vehicleVinController,
                                      textCapitalization:
                                      TextCapitalization.characters,
                                      textInputAction: TextInputAction.next,
                                      obscureText: false,
                                      decoration: InputDecoration(
                                        hintText: '17-character VIN number',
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
                                            color: Color(0xFF021036),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0x00000000),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        errorBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0x00000000),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        focusedErrorBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0x00000000),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        filled: true,
                                        fillColor: Color(0xFFFAF6F4),
                                        contentPadding: EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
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
                                        if (v == null || v.trim().isEmpty) return 'VIN is required';
                                        final t = v.trim();
                                        if (t.length != 17) return 'VIN must be 17 characters';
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
                                    SizedBox(height:8),
                                    Text(
                                      'The VIN is usually found on the dashboard or driver\'s side door frame',
                                      style: GoogleFonts.urbanist(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Color(0xFF57636C),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height:8),
                                  ],
                                ),
                                SizedBox(height:8),
                                Column(
                                  mainAxisSize: MainAxisSize.max,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'License Plate Number',
                                      style: GoogleFonts.notoSans(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Colors.black,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height:8),
                                    TextFormField(
                                      controller: _plateController,
                                      textCapitalization:
                                      TextCapitalization.characters,
                                      textInputAction: TextInputAction.next,
                                      obscureText: false,
                                      decoration: InputDecoration(
                                        hintText: 'ABC-1234',
                                        hintStyle: GoogleFonts.notoSans(
                                          textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                            letterSpacing: 0.0,
                                            color: Color(0xFFA7B1B5),
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0xFF021036),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0x00000000),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        errorBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0x00000000),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        focusedErrorBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0x00000000),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        filled: true,
                                        fillColor: Color(0xFFFAF6F4),
                                        contentPadding:
                                        EdgeInsetsDirectional.fromSTEB(
                                            16, 16, 16, 16),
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
                                        if (v == null || v.trim().isEmpty) return 'Plate number is required';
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
                                        FilteringTextInputFormatter.deny(
                                            RegExp(r'\s')),
                                      ],
                                    ),
                                    SizedBox(height:8),
                                  ],
                                ),
                                SizedBox(height:16),
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.max,
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(height:8),
                                          Text(
                                            'Mileage',
                                            style: GoogleFonts.notoSans(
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
                                            controller: _mileageController,
                                            textInputAction: TextInputAction.next,
                                            obscureText: false,
                                            inputFormatters: [
                                              FilteringTextInputFormatter.digitsOnly,
                                            ],
                                            validator: (value) {
                                              if (value == null || value.isEmpty) {
                                                return 'Mileage cannot be empty';
                                              }
                                              return null;
                                            },
                                            decoration: InputDecoration(
                                              hintText: 'e.g. 50,000',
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
                                                  color: Color(0xFF021036),
                                                  width: 1,
                                                ),
                                                borderRadius:
                                                BorderRadius.circular(12),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Colors.green,
                                                  width: 1,
                                                ),
                                                borderRadius:
                                                BorderRadius.circular(12),
                                              ),
                                              errorBorder: OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color(0x00000000),
                                                  width: 1,
                                                ),
                                                borderRadius:
                                                BorderRadius.circular(12),
                                              ),
                                              focusedErrorBorder:
                                              OutlineInputBorder(
                                                borderSide: BorderSide(
                                                  color: Color(0x00000000),
                                                  width: 1,
                                                ),
                                                borderRadius:
                                                BorderRadius.circular(12),
                                              ),
                                              filled: true,
                                              fillColor:Color(0xFFFAF6F4),
                                              contentPadding:
                                              EdgeInsetsDirectional
                                                  .fromSTEB(16, 16, 16, 16),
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

                                          ),
                                          SizedBox(height:8),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width:10),
                                    Expanded(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.max,
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Fuel Type',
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
                                          DropdownButtonFormField<String>(
                                            value: _selectedFuelType,
                                            decoration: InputDecoration(
                                              filled: true,
                                              fillColor: const Color(0xFFFAF6F4), // background color
                                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(12),
                                                borderSide: const BorderSide(
                                                  color: Color(0xFF021036), // borderColor
                                                  width: 1,
                                                ),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(12),
                                                borderSide: const BorderSide(
                                                  color: Color(0xFF021036),
                                                  width: 1,
                                                ),
                                              ),
                                            ),
                                            hint: Text(
                                              'Select fuel type',
                                              style: GoogleFonts.notoSans(
                                                textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                  letterSpacing: 0.0,
                                                  color: Color(0xFFA7B1B5),
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                            icon: const Icon(
                                              Icons.keyboard_arrow_down_rounded,
                                              color: Colors.green,
                                              size: 24,
                                            ),
                                            style: GoogleFonts.notoSans(
                                              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                letterSpacing: 0.0,
                                                color: Colors.black,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            items: const [
                                              DropdownMenuItem(value: 'gasoline', child: Text('Gasoline')),
                                              DropdownMenuItem(value: 'diesel', child: Text('Diesel')),
                                              DropdownMenuItem(value: 'electric', child: Text('Electric')),
                                              DropdownMenuItem(value: 'hybrid', child: Text('Hybrid')),
                                            ],
                                            onChanged: (val) {
                                              setState(() {
                                                  _selectedFuelType = val; // Save selected value
                                              });
                                            },
                                          ),
                                          SizedBox(height:8),
                                        ],

                                      ),
                                    ),
                                    SizedBox(width:12),
                                  ],
                                ),
                                SizedBox(height:8),
                                Column(
                                  mainAxisSize: MainAxisSize.max,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Engine Size',
                                      style: GoogleFonts.urbanist(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Colors.black,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height:8),
                                    TextFormField(
                                      controller: _engineController,
                                      textInputAction: TextInputAction.next,
                                      obscureText: false,
                                      decoration: InputDecoration(
                                        hintText: 'e.g., 2.0L, 3.5L V6',
                                        hintStyle: GoogleFonts.notoSans(
                                          textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                            letterSpacing: 0.0,
                                            color: Color(0xFFA7B1B5),
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0xFF021036),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Colors.green,
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        errorBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0x00000000),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        focusedErrorBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0x00000000),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        filled: true,
                                        fillColor: Color(0xFFFAF6F4),
                                        contentPadding:
                                        EdgeInsetsDirectional.fromSTEB(
                                            16, 16, 16, 16),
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
                                    SizedBox(height:8),
                                  ],
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.max,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Remark',
                                      style: GoogleFonts.urbanist (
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
                                      controller: _remarkController,
                                      textCapitalization:
                                      TextCapitalization.sentences,
                                      textInputAction: TextInputAction.done,
                                      obscureText: false,
                                      decoration: InputDecoration(
                                        hintText:
                                        'Any special features, modifications, or important details...',
                                        hintStyle: GoogleFonts.notoSans(
                                          textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                            letterSpacing: 0.0,
                                            color: Color(0xFFA7B1B5),
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0xFF021036),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Colors.green,
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        errorBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0x00000000),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        focusedErrorBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Color(0x00000000),
                                            width: 1,
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        filled: true,
                                        fillColor: Color(0xFFFAF6F4),
                                        contentPadding:
                                        EdgeInsetsDirectional.fromSTEB(
                                            16, 16, 16, 16),
                                      ),
                                      style: GoogleFonts.notoSans(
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
                                    SizedBox(height:8),
                                  ],
                                ),
                                SizedBox(height:16),
                              ],
                            ),
                          ),
                          (_selectedCustomerId == null)
                              ? OutlinedButton.icon(
                            onPressed: _selectCustomer,
                            icon: const Icon(Icons.person_search),
                            label: const Text("Select Customer"),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF021036), width: 1.5),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          )
                              : Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFF021036), width: 1.2),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: const Color(0xFF021036),
                                  child: Text(
                                    _initials(_selectedCustomerName ?? ''),
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(_selectedCustomerName ?? '-', style: const TextStyle(fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 2),
                                      Text(_selectedCustomerPhone ?? '-', style: const TextStyle(color: Colors.black87)),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  onPressed: _selectCustomer,
                                  child: const Text('Change'),
                                ),
                                IconButton(
                                  tooltip: 'Clear',
                                  onPressed: () {
                                    setState(() {
                                      _selectedCustomerId = null;
                                      _selectedCustomerName = null;
                                      _selectedCustomerPhone = null;
                                    });
                                  },
                                  icon: const Icon(Icons.close_rounded, color: Colors.red),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height:20),
                          Text(
                            'Vehicle Photo',
                            style: GoogleFonts.urbanist(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 8),
                          InkWell(
                            onTap: _pickImage,
                            child: Container(
                              height: 150,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAF6F4),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFF021036), width: 1.5),
                              ),
                              child: _pickedImage == null
                                  ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(Icons.add_a_photo_outlined, size: 40, color: Colors.grey),
                                  SizedBox(height: 8),
                                  Text("Tap to upload photo"),
                                ],
                              )
                                  : ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  File(_pickedImage!.path),
                                  fit: BoxFit.contain,
                                  height:double.infinity,
                                  width: double.infinity,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 16),
                          Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              SizedBox(width:12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    minimumSize: const Size(0, 50), // height: 50
                                    padding: const EdgeInsets.symmetric(horizontal: 24),
                                    backgroundColor: const Color(0xFFF8F8F8), // ghost color (replace with your FlutterFlowTheme ghost value)
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: const BorderSide(
                                        color: Color(0xFFB00020), // error color (replace with your FlutterFlowTheme.error)
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    'Cancel',
                                    style: GoogleFonts.manrope(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.0,
                                      color: const Color(0xFFE63946), // imperialRed (replace with your FlutterFlowTheme.imperialRed)
                                    ),
                                  ),
                                )

                              ),
                              SizedBox(width:12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    final prefs = await SharedPreferences.getInstance();
                                    final uid = prefs.getString('uid');

                                    if (uid == null) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('You must be logged in to add a record.')),
                                      );
                                      return; // stop here
                                    }
                                    // 1) Validate all TextFormFields
                                    if (!(_formKey.currentState?.validate() ?? false)) {
                                      _showSnack(context, 'Please fix the highlighted fields.');
                                      return;
                                    }

                                    // 2) Validate non-TextFormField inputs
                                    if (_selectedFuelType == null || _selectedFuelType!.isEmpty) {
                                      _showSnack(context, 'Please select a fuel type.');
                                      return;
                                    }

                                    if (_selectedCustomerId == null || _selectedCustomerId!.isEmpty) {
                                      _showSnack(context, 'Please select a customer.');
                                      return;
                                    }

                                    try {
                                      final plate = _plateController.text.trim();

                                      // 3) Uniqueness check for plate
                                      final existing = await FirebaseFirestore.instance
                                          .collection('vehicles')
                                          .where('plateNumber', isEqualTo: plate)
                                          .limit(1)
                                          .get();

                                      if (existing.docs.isNotEmpty) {
                                        _showSnack(context, 'This plate number already exists!');
                                        return;
                                      }

                                      // 4) If all good, proceed to save
                                      await vehicleService.addVehicle({
                                        'plateNumber': _plateController.text.trim(),
                                        'model': _vehicleModelController.text.trim(),
                                        'color': _colorController.text.trim(),
                                        'brand': _vehicleMakeController.text.trim(),
                                        'year': _yearController.text.trim(),
                                        'mileage': _mileageController.text.trim(),
                                        'engine': _engineController.text.trim(),
                                        'remark': _remarkController.text.trim(),
                                        'vin': _vehicleVinController.text.trim(),
                                        'fuelType': _selectedFuelType!,
                                        'customerId': _selectedCustomerId,
                                        'photoBase64': _base64Image ?? '',
                                        'createdAt': FieldValue.serverTimestamp(),
                                      });

                                      _showSnack(context, 'Vehicle added successfully!');
                                      Navigator.pop(context);
                                    } catch (e) {
                                      _showSnack(context, 'Error: $e');
                                    }
                                  },

                                  icon: const Icon(
                                    Icons.add_rounded,
                                    size: 20,
                                    color: Colors.white, // iconColor
                                  ),
                                  label: Text(
                                    'Add Vehicle',
                                    style: GoogleFonts.manrope(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.0,
                                      color: Colors.white,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    minimumSize: const Size(0, 50), // height: 50
                                    padding: const EdgeInsets.symmetric(horizontal: 24),
                                    backgroundColor: Colors.green,
                                    elevation: 2,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: const BorderSide(
                                        color: Color(0xFF388E3C),
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                )
                              ),
                              SizedBox(width:12),
                            ],
                          ),
                          SizedBox(height:32),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
