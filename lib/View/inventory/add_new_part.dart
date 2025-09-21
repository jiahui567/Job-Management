import 'dart:convert';
import 'dart:typed_data';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Controller/spare_part_controller.dart';
import '../../Model/spare_part_model.dart';

class IVAddNewPartsWidget extends StatefulWidget {
  const IVAddNewPartsWidget({super.key});

  @override
  State<IVAddNewPartsWidget> createState() => _IVAddNewPartsWidgetState();
}

class _PartEntry {
  final TextEditingController name = TextEditingController();
  final TextEditingController description = TextEditingController();
  final TextEditingController quantity = TextEditingController();
  final TextEditingController minStock = TextEditingController();
  final TextEditingController cost = TextEditingController();
  final TextEditingController sellPrice = TextEditingController();

  String? category;
  DateTime? expectedDate;
  Uint8List? imageBytes;
  String? imageBase64;

  void reset() {
    name.clear();
    description.clear();
    quantity.clear();
    minStock.clear();
    cost.clear();
    sellPrice.clear();
    category = null;
    expectedDate = null;
    imageBytes = null;
    imageBase64 = null;

  }

  void dispose() {
    name.dispose();
    description.dispose();
    quantity.dispose();
    minStock.dispose();
    cost.dispose();
    sellPrice.dispose();
  }
}

class _IVAddNewPartsWidgetState extends State<IVAddNewPartsWidget> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final SparePartController _controller = SparePartController();
  final ImagePicker _picker = ImagePicker();

  final TextEditingController _reasonController = TextEditingController();
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy');

  final List<_PartEntry> _parts = [];
  int _activeIndex = 0;
  bool _submitting = false;

  String? _requesterName;
  String? _requesterDepartment;
  String? _urgency;

  final List<String> _categories = const [
    'Electrical',
    'Mechanical',
    'Tools',
    'Safety Equipment',
    'Consumables',
  ];


  @override
  void initState() {
    super.initState();
    _parts.add(_PartEntry());
    _loadRequesterInfo();
  }

  Future<void> _loadRequesterInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _requesterName = prefs.getString('email') ?? 'Unknown User';
      _requesterDepartment = prefs.getString('department') ?? 'N/A';
    });
  }

  @override
  void dispose() {
    for (final entry in _parts) {
      entry.dispose();
    }
    _reasonController.dispose();
    super.dispose();
  }

  void _goToPart(int index) {
    setState(() => _activeIndex = index);
  }

  Future<void> _addAnotherPart() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please complete Part ${_activeIndex + 1} before adding a new one.')),
      );
      return;
    }

    setState(() {
      _parts.add(_PartEntry());
      _activeIndex = _parts.length - 1;
    });
  }


  void _removePart(int index) {
    if (_parts.length == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('At least one part is required.')),
      );
      return;
    }

    setState(() {
      final removed = _parts.removeAt(index);
      removed.dispose();
      if (_activeIndex >= _parts.length) {
        _activeIndex = _parts.length - 1;
      }
    });
  }

  void _resetCurrentPart() {
    setState(() => _parts[_activeIndex].reset());
  }

  Future<void> _pickImageFor(int index) async {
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

    if (source == null) return; // user cancelled

    // 2) Request permission(s)
    try {
      if (source == 'camera') {
        final cam = await Permission.camera.request();
        if (!cam.isGranted) {
          if (cam.isPermanentlyDenied) {
            await _showOpenSettingsSnack('Camera permission permanently denied. Open Settings to enable.');
          } else {
            _showSnack('Camera permission is required');
          }
          return;
        }
      } else {
        // gallery
        final ok = await _requestMediaAccessPermission();
        if (!ok) return;
      }
    } catch (e) {
      _showSnack('Permission error: $e');
      return;
    }

    // 3) Pick image (camera or gallery)
    try {
      final XFile? picked = await _picker.pickImage(
        source: source == 'camera' ? ImageSource.camera : ImageSource.gallery,
        preferredCameraDevice: CameraDevice.rear,
        imageQuality: 85,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      if (!mounted) return;

      setState(() {
        _parts[index].imageBytes = bytes;
        _parts[index].imageBase64 = base64Encode(bytes);
      });
    } catch (e) {
      _showSnack('Failed to pick image: $e');
    }
  }
  Future<bool> _requestMediaAccessPermission() async {
    if (Platform.isAndroid) {
      final info = await DeviceInfoPlugin().androidInfo;
      final sdk = info.version.sdkInt;
      if (sdk >= 33) {
        final p = await Permission.photos.request(); // READ_MEDIA_IMAGES via plugin
        if (p.isGranted) return true;
        if (p.isPermanentlyDenied) {
          await _showOpenSettingsSnack('Photos permission permanently denied. Open Settings to enable.');
          return false;
        }
        _showSnack('Photos permission is required');
        return false;
      } else {
        final p = await Permission.storage.request();
        if (p.isGranted) return true;
        if (p.isPermanentlyDenied) {
          await _showOpenSettingsSnack('Storage permission permanently denied. Open Settings to enable.');
          return false;
        }
        _showSnack('Storage permission is required');
        return false;
      }
    } else if (Platform.isIOS) {
      final p = await Permission.photos.request();
      if (p.isGranted) return true;
      if (p.isPermanentlyDenied) {
        await _showOpenSettingsSnack('Photos permission permanently denied. Open Settings to enable.');
        return false;
      }
      _showSnack('Photos permission is required');
      return false;
    } else {
      _showSnack('Unsupported platform');
      return false;
    }
  }

  Future<void> _showOpenSettingsSnack(String msg) async {
    if (!mounted) return;
    final controller = ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        action: SnackBarAction(
          label: 'Settings',
          onPressed: () => openAppSettings(),
        ),
      ),
    );
    await controller.closed;
  }

// tiny helper you already have style-wise
  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }


  void _removeImageFor(int index) {
    setState(() {
      _parts[index].imageBytes = null;
      _parts[index].imageBase64 = null;
    });
  }

  bool _validateAllParts() {
    return _formKey.currentState?.validate() ?? false;
  }

  bool _validateRequestDetails() {
    if (_urgency == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select an urgency level.')),
      );
      return false;
    }
    if (_reasonController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Provide a reason for the request.')),
      );
      return false;
    }
    return true;
  }

  String _generateRequestId() {
    final now = DateTime.now();
    return 'REQ-${now.year.toString().padLeft(4, '0')}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}-'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
  }

  Future<bool> _checkForRemoteDuplicates() async {
    for (var i = 0; i < _parts.length; i++) {
      final entry = _parts[i];
      final partName = entry.name.text.trim();
      final exists = await _controller.partExists( partName: partName);
      if (exists) {
        if (!mounted) return false;
        setState(() => _activeIndex = i);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"$partName" already exists in the system.')),
        );
        return false;
      }
    }
    return true;
  }



  Future<void> _submit() async {
    if (_submitting) return;

    // Your existing local validations
    if (!_validateAllParts() || !_validateRequestDetails()) {
      return;
    }

    setState(() => _submitting = true);

    try {
      // Remote duplicate check (kept)
      final ok = await _checkForRemoteDuplicates();
      if (!ok) {
        if (mounted) setState(() => _submitting = false);
        return;
      }
      if (!mounted) return;

      final now = DateTime.now();

      for (final entry in _parts) {
        // Guard required nullable fields (avoid `!` crash)
        if (entry.category == null || entry.expectedDate == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Please fill in Category, Unit Type, and Expected Date for all parts.')),
            );
            setState(() => _submitting = false);
          }
          return;
        }

        final qty = int.tryParse(entry.quantity.text.trim());
        final minStock = int.tryParse(entry.minStock.text.trim());
        final cost = double.tryParse(entry.cost.text.trim());
        final sell = double.tryParse(entry.sellPrice.text.trim());

        if (qty == null || minStock == null || cost == null || sell == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Quantity, Min Stock, Cost, and Sell Price must be valid numbers.')),
            );
            setState(() => _submitting = false);
          }
          return;
        }

        final sparePart = SparePart(
          partName: entry.name.text.trim(),
          category: entry.category!,          // safe due to guard above// safe due to guard above
          description: entry.description.text.trim(),
          quantity: qty,
          minStock: minStock,
          expectedDateNeeded: entry.expectedDate!, // safe due to guard above
          requestedDate: now,
          requesterName: _requesterName ?? 'Unknown User',
          department: _requesterDepartment ?? 'N/A',
          urgency: _urgency ?? 'Medium',
          cost: cost,
          sellPrice: sell,
          requestId: _generateRequestId(),
          imagePath: entry.imageBase64,
        );

        final data = sparePart.toJson();
        data['requestReason'] = _reasonController.text.trim();
        data['totalUsed'] = 0;
        data['lastUsedAt'] = null;

        // Write to Firestore
        await _controller.sparePartsCollection.add(data);
      }

      if (!mounted) return;

      // Success UI
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Request submitted for ${_parts.length} part${_parts.length == 1 ? '' : 's'}.' )),
      );

      // Close this screen if needed (e.g., return to list)
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit request: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }


  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF021036), width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF2797FF), width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFEE4444), width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFEE4444), width: 1.4),
      ),
      filled: true,
      fillColor: const Color(0xFFF0F5F9),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  Widget _buildNumberStepper() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(_parts.length, (index) {
        final isActive = index == _activeIndex;
        return InkWell(
          onTap: () => _goToPart(index),
          borderRadius: BorderRadius.circular(24),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isActive ? 40 : 34,
            height: isActive ? 40 : 34,
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFF021036) : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isActive ? const Color(0xFF021036) : const Color(0xFFB0BEC5),
                width: 1.4,
              ),
              boxShadow: isActive
                  ? const [
                      BoxShadow(
                        color: Color(0x33021036),
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              '${index + 1}',
              style: GoogleFonts.urbanist(
                fontSize: isActive ? 16 : 14,
                fontWeight: FontWeight.w700,
                color: isActive ? Colors.white : const Color(0xFF021036),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.urbanist(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF161C24),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLines: maxLines,
          decoration: _fieldDecoration(hint),
          style: GoogleFonts.urbanist(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF101518),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String hint,
    required String? value,
    required void Function(String?) onChanged,
    required List<String> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.urbanist(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF161C24),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          validator: (v) {
            if (v == null) {
              final normalized = label.replaceAll('*', '').trim().toLowerCase();
              return 'Please select $normalized';
            }
            return null;
          },
          decoration: _fieldDecoration(hint),
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildExpectedDateField(_PartEntry entry) {
    return FormField<DateTime>(
      initialValue: entry.expectedDate,
      validator: (value) => value == null ? 'Select the expected date' : null,
      builder: (state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Expected Date Needed *',
            style: GoogleFonts.urbanist(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF161C24),
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: entry.expectedDate ?? now,
                firstDate: now,
                lastDate: DateTime(now.year + 5),
              );
              if (picked != null) {
                setState(() {
                  entry.expectedDate = picked;
                  state.didChange(picked);
                });
              }
            },
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F5F9),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF021036), width: 1.2),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    entry.expectedDate == null
                        ? 'Tap to choose a date'
                        : _dateFormat.format(entry.expectedDate!),
                    style: GoogleFonts.urbanist(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF101518),
                    ),
                  ),
                  const Icon(Icons.calendar_today_rounded, size: 18),
                ],
              ),
            ),
          ),
          if (state.hasError) ...[
            const SizedBox(height: 6),
            Text(
              state.errorText!,
              style: const TextStyle(color: Color(0xFFEE4444), fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildImagePicker(_PartEntry entry, int index) {
    final hasImage = entry.imageBytes != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Reference Image (optional)',
          style: GoogleFonts.urbanist(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF161C24),
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _pickImageFor(index),
          child: Container(
            height: 160,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF2797FF), width: 1.2),
            ),
            child: Center(
              child: hasImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.memory(entry.imageBytes!, fit: BoxFit.cover, width: double.infinity),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.cloud_upload_outlined,
                            size: 36, color: Color(0xFF2797FF)),
                        const SizedBox(height: 12),
                        Text(
                          'Tap to upload an image',
                          style: GoogleFonts.urbanist(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2797FF),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'PNG or JPG up to 1MB',
                          style: GoogleFonts.urbanist(
                            fontSize: 11,
                            color: const Color(0xFF636F81),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
        if (hasImage)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _removeImageFor(index),
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              label: const Text('Remove image'),
            ),
          ),
      ],
    );
  }

  Widget _buildPartForm(_PartEntry entry, int index) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E3E7), width: 1.4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Part ${index + 1}',
                style: GoogleFonts.urbanist(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF021036),
                ),
              ),
              const Spacer(),
              if (_parts.length > 1)
                IconButton(
                  onPressed: () => _removePart(index),
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  tooltip: 'Remove this part',
                ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Part Name *',
            hint: 'Enter full part name',
            controller: entry.name,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Part name is required';
              if (v.trim().length < 2) return 'Enter at least 2 characters';
              return null;
            },
          ),
          // const SizedBox(height: 16),
          // _buildTextField(
          //   label: 'Part ID / Number *',
          //   hint: 'Enter unique identifier',
          //   controller: entry.partId,
          //   validator: (v) {
          //     if (v == null || v.trim().isEmpty) return 'Part ID is required';
          //     if (!RegExp(r'^[A-Za-z0-9\-_.]+$').hasMatch(v.trim())) {
          //       return 'Use letters, numbers, hyphen or underscore';
          //     }
          //     return null;
          //   },
          // ),
          const SizedBox(height: 16),
          _buildDropdown(
            label: 'Category *',
            hint: 'Select a category',
            value: entry.category,
            items: _categories,
            onChanged: (val) => setState(() => entry.category = val),
          ),
          const SizedBox(height: 16),

          _buildTextField(
            label: 'Description *',
            hint: 'Describe the part and its purpose',
            controller: entry.description,
            maxLines: 4,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Description is required';
              return null;
            },
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Estimated Quantity *',
            hint: 'Enter quantity',
            controller: entry.quantity,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Quantity is required';
              final qty = int.tryParse(v.trim());
              if (qty == null) return 'Enter a valid number';
              if (qty <= 0) return 'Quantity must be greater than zero';
              return null;
            },
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Minimum Stock Level *',
            hint: 'Enter minimum stock threshold',
            controller: entry.minStock,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Minimum stock is required';
              final qty = int.tryParse(v.trim());
              if (qty == null) return 'Enter a valid number';
              if (qty <= 0) return 'Minimum stock must be greater than zero';
              return null;
            },
          ),
          const SizedBox(height: 16),
          _buildExpectedDateField(entry),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Cost (RM) *',
            hint: 'Enter cost price',
            controller: entry.cost,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Cost is required';
              final value = double.tryParse(v.trim());
              if (value == null) return 'Enter a valid amount';
              if (value < 0) return 'Cost cannot be negative';
              return null;
            },
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Selling Price (RM) *',
            hint: 'Enter selling price',
            controller: entry.sellPrice,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Selling price is required';
              final value = double.tryParse(v.trim());
              if (value == null) return 'Enter a valid amount';
              if (value < 0) return 'Selling price cannot be negative';
              final cost = double.tryParse(entry.cost.text.trim());
              if (cost != null && value < cost) {
                return 'Selling price cannot be lower than cost';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          _buildImagePicker(entry, index),
        ],
      ),
    );
  }

  Widget _buildUrgencyOption(String value) {
    return ChoiceChip(
      label: Text(value),
      selected: _urgency == value,
      selectedColor: const Color(0xFF021036),
      labelStyle: GoogleFonts.urbanist(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: _urgency == value ? Colors.white : const Color(0xFF021036),
      ),
      onSelected: (_) => setState(() => _urgency = value),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: GoogleFonts.urbanist(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF636F81),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: GoogleFonts.urbanist(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF021036),
            ),
          ),
        ),
      ],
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
        backgroundColor: const Color(0xFFefecec),
        appBar: AppBar(
          backgroundColor: const Color(0xFF021036),
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFFFAF6F4)),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Request New Part',
            style: GoogleFonts.urbanist(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFF1F4F8),
            ),
          ),
          elevation: 2,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Part entries',
                  style: GoogleFonts.urbanist(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF021036),
                  ),
                ),
                const SizedBox(height: 12),
                _buildNumberStepper(),
                const SizedBox(height: 16),
                Form(
                  key:_formKey,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: KeyedSubtree(
                      key: ValueKey(_activeIndex),
                      child: _buildPartForm(_parts[_activeIndex], _activeIndex),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _addAnotherPart,
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Add Another Part'),
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE0E3E7), width: 1.4),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1A000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.priority_high_rounded, color: Color(0xFF780C28)),
                          const SizedBox(width: 8),
                          Text(
                            'Request Details',
                            style: GoogleFonts.urbanist(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF021036),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Urgency Level *',
                        style: GoogleFonts.urbanist(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF161C24),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          _buildUrgencyOption('Low'),
                          _buildUrgencyOption('Medium'),
                          _buildUrgencyOption('High'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Reason for Request *',
                        style: GoogleFonts.urbanist(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF161C24),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _reasonController,
                        maxLines: 3,
                        decoration: _fieldDecoration('Explain why this part is needed'),
                        style: GoogleFonts.urbanist(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF101518),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE0E3E7), width: 1.4),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1A000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.person_outline, color: Color(0xFF780C28)),
                          const SizedBox(width: 8),
                          Text(
                            'Requester Information',
                            style: GoogleFonts.urbanist(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF021036),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _summaryRow('Requested By', _requesterName ?? 'Loading...'),
                      const SizedBox(height: 12),
                      _summaryRow('Department', _requesterDepartment ?? 'Loading...'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _resetCurrentPart,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          side: const BorderSide(color: Color(0xFFA7B1B5), width: 1.2),
                          foregroundColor: const Color(0xFF021036),
                        ),
                        child: const Text('Reset Current Part'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _submitting ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: const Color(0xFF22C55E),
                          foregroundColor: Colors.white,
                          elevation: 0,
                        ),
                        child: _submitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Text('Submit Request'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
