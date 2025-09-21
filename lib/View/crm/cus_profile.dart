import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Controller/customer_controller.dart';
import '../../Model/customer_model.dart';
import '../vehicle/vehicle_detail.dart'; // VMVehicleDetailWidget

class AppColors {
  static const culturedWhite1 = Color(0xFFF3F3F3);
  static const grayBlue = Color(0xFFA7B1B5);
  static const imperialRed = Color(0xFFCB3E49);
  static const richTealBlue = Color(0xFF08415A);
  static const charcoalNavy = Color(0xFF233D4A);
  static const culturedWhite2 = Color(0xFFE9E8E9);
  static const ghost = Color(0xFFEFECEC);
  static const steelTeal = Color(0xFF305D72);
  static const darkCyanBlue = Color(0xFF174B64);
  static const floralWhite = Color(0xFFFAF6F4);
  static const darkDimmRed = Color(0xFF780C28);
  static const vibrantRed = Color(0xFFB60000);
  static const vibrantOrange = Color(0xFFFF8500);
  static const vibrantGreen = Color(0xFF2CA212);
  static const pureRed = Color(0xFFFF0000);
  static const mediumGrey = Color(0xFF969A9E);
  static const richDimmBlue = Color(0xFF021036);
}

class CRMCustomerProfilePage extends StatefulWidget {
  const CRMCustomerProfilePage({super.key, required this.customerId});

  final String customerId;

  static String routeName = 'CRM_CustomerProfile';
  static String routePath = 'cRMCustomerProfile';

  @override
  State<CRMCustomerProfilePage> createState() => _CRMCustomerProfilePageState();
}

class _CRMCustomerProfilePageState extends State<CRMCustomerProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _customerController = CustomerController();

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  String? _gender;
  bool _loading = true;
  bool _saving = false;

  // ───────── lifecycle ─────────
  @override
  void initState() {
    super.initState();
    _loadOnce();
  }

  Future<void> _loadOnce() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('customers')
          .doc(widget.customerId)
          .get();

      if (!mounted) return;

      if (!snap.exists) {
        setState(() => _loading = false);
        // Show a minimal message inline
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Customer not found')));
        return;
      }

      final c = Customer.fromDoc(snap);
      _nameCtrl.text = c.name;
      _phoneCtrl.text = c.phone;
      _emailCtrl.text = c.email;
      _gender = c.gender.isEmpty ? null : c.gender;

      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load: $e')));
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  // ───────── validation ─────────
  String? _required(String? v, String label) {
    if (v == null || v.trim().isEmpty) return 'Please enter $label';
    return null;
  }

  String? _emailValidator(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'Please enter email';
    final ok = RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value);
    if (!ok) return 'Invalid email format';
    return null;
  }

  /// Malaysia mobile number validation:
  /// - Accepts spaces/dashes/() and +60/0060.
  /// - Normalizes to local 0-leading for validation.
  /// - 011 => 11 digits; 010–019 (except 011) => 10 digits.
  /// - <10 digits or any letters => invalid.
  String? _phoneValidator(String? v) {
    final raw = (v ?? '').trim();

    if (raw.isEmpty) return 'Please enter phone number';
    if (RegExp(r'[A-Za-z]').hasMatch(raw)) {
      return 'Invalid phone number (letters not allowed)';
    }

    String digits = raw.replaceAll(RegExp(r'\D'), '');

    // Normalize +60 / 0060 -> local leading 0
    if (digits.startsWith('0060')) {
      digits = digits.substring(4);
      if (!digits.startsWith('0')) digits = '0$digits';
    } else if (raw.startsWith('+60') || digits.startsWith('60')) {
      digits = digits.startsWith('60') ? digits.substring(2) : digits;
      if (!digits.startsWith('0')) digits = '0$digits';
    }

    if (digits.length < 10) {
      return 'Invalid phone number (too short)';
    }
    if (!digits.startsWith('01')) {
      return 'Invalid phone number (must start with 01)';
    }

    final prefix3 = digits.length >= 3 ? digits.substring(0, 3) : '';

    if (prefix3 == '011') {
      if (digits.length != 11) {
        return 'Numbers starting with 011 must be 11 digits';
      }
    } else {
      final p = int.tryParse(prefix3);
      if (p == null || p < 10 || p > 19) {
        return 'Invalid mobile prefix (expected 010–019)';
      }
      if (digits.length != 10) {
        return 'Numbers starting with $prefix3 must be 10 digits';
      }
    }

    return null;
  }

  // ───────── actions ─────────
  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    // Inline errors; do not show snackbar on validation errors.
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    try {
      await _customerController.updateCustomer(widget.customerId, {
        'name': _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'email': _emailCtrl.text.trim().toLowerCase(),
        'gender': (_gender ?? '').trim(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Changes saved')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to save: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _goToVehicleDetails() async {
    final qs = await FirebaseFirestore.instance
        .collection('vehicles')
        .where('customerId', isEqualTo: widget.customerId)
        .get();

    if (!mounted) return;

    if (qs.docs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No vehicles for this customer.')),
      );
      return;
    }

    if (qs.docs.length == 1) {
      final vid = qs.docs.first.id;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => VMVehicleDetailWidget(docId: vid)),
      );
      return;
    }

    // Multiple vehicles → picker
    final pickedId = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 12),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text(
                      'Select a vehicle',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: qs.docs.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final d = qs.docs[i];
                    final data = d.data();
                    final brand = (data['brand'] ?? '').toString();
                    final model = (data['model'] ?? '').toString();
                    final plate = (data['plateNumber'] ?? '').toString();
                    final label = [
                      if (brand.isNotEmpty) brand,
                      if (model.isNotEmpty) model,
                      if (plate.isNotEmpty) plate,
                    ].join(' • ');
                    return ListTile(
                      title: Text(label.isEmpty ? d.id : label),
                      onTap: () => Navigator.pop(context, d.id),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );

    if (pickedId != null && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VMVehicleDetailWidget(docId: pickedId),
        ),
      );
    }
  }

  // ───────── UI helpers ─────────
  InputDecoration _fieldDecoration(String label) => InputDecoration(
    labelText: label,
    isDense: true,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.grayBlue, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.richTealBlue, width: 1.2),
    ),
  );

  Widget _vehicleTile(TextTheme t, String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.charcoalNavy, width: 1),
      ),
      child: Text(
        text,
        style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = GoogleFonts.urbanistTextTheme(Theme.of(context).textTheme);

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.ghost,
        appBar: AppBar(
          backgroundColor: AppColors.richDimmBlue,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.floralWhite),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Customer Profile',
            style: TextStyle(
              color: AppColors.floralWhite,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
          centerTitle: false,
          elevation: 2,
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),

                        // Name
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: _fieldDecoration('Name'),
                          textInputAction: TextInputAction.next,
                          validator: (v) => _required(v, 'name'),
                        ),
                        const SizedBox(height: 12),

                        // Phone (inline error)
                        TextFormField(
                          controller: _phoneCtrl,
                          decoration: _fieldDecoration('Phone Number'),
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          validator: _phoneValidator,
                        ),
                        const SizedBox(height: 12),

                        // Email (inline error)
                        TextFormField(
                          controller: _emailCtrl,
                          decoration: _fieldDecoration('Email Address'),
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: _emailValidator,
                        ),
                        const SizedBox(height: 12),

                        // Gender picker + inline error under it
                        FormField<String>(
                          validator: (_) =>
                              (_gender == null || _gender!.isEmpty)
                              ? 'Please select gender'
                              : null,
                          builder: (state) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _GenderFormField(
                                value: _gender,
                                onChanged: (v) {
                                  setState(() => _gender = v);
                                  state.didChange(v);
                                },
                              ),
                              if (state.hasError) const SizedBox(height: 6),
                              if (state.hasError)
                                const Padding(
                                  padding: EdgeInsets.only(left: 12),
                                  child: Text(
                                    'Please select gender',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Title + Vehicle Details button (right)
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Registered Vehicle (Brand & Model)',
                                style: t.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 36,
                              child: OutlinedButton(
                                onPressed: _goToVehicleDetails,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.mediumGrey,
                                  side: const BorderSide(
                                    color: AppColors.mediumGrey,
                                    width: 1,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text(
                                  'Vehicle Details',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Vehicles list (brand • model • plate)
                        FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
                          future: FirebaseFirestore.instance
                              .collection('vehicles')
                              .where('customerId', isEqualTo: widget.customerId)
                              .get(),
                          builder: (context, vsnap) {
                            if (vsnap.connectionState ==
                                ConnectionState.waiting) {
                              return _vehicleTile(t, 'Loading…');
                            }
                            final docs = vsnap.data?.docs ?? const [];
                            if (docs.isEmpty) {
                              return _vehicleTile(t, 'No vehicles registered.');
                            }
                            final list = docs.map((d) {
                              final m = d.data();
                              final brand = (m['brand'] ?? '').toString();
                              final model = (m['model'] ?? '').toString();
                              final plate = (m['plateNumber'] ?? '').toString();
                              final text = [
                                if (brand.isNotEmpty) brand,
                                if (model.isNotEmpty) model,
                                if (plate.isNotEmpty) plate,
                              ].join(' • ');
                              return text.isEmpty ? d.id : text;
                            }).toList();

                            return Column(
                              children: list
                                  .map(
                                    (text) => Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: _vehicleTile(t, text),
                                    ),
                                  )
                                  .toList(),
                            );
                          },
                        ),

                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _saving ? null : _save,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.imperialRed,
                              foregroundColor: AppColors.floralWhite,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            child: _saving
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                    ),
                                  )
                                : const Text(
                                    'Save Changes',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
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

/// Gender field with anchored popup under the container (unchanged behavior)
class _GenderFormField extends StatefulWidget {
  const _GenderFormField({required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String> onChanged;

  @override
  State<_GenderFormField> createState() => _GenderFormFieldState();
}

class _GenderFormFieldState extends State<_GenderFormField> {
  final _key = GlobalKey();

  Future<void> _openMenu() async {
    final rb = _key.currentContext?.findRenderObject() as RenderBox?;
    if (rb == null) return;
    final size = rb.size;
    final offset = rb.localToGlobal(Offset.zero);

    final selected = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        offset.dx,
        offset.dy + size.height + 6, // directly under the field
        offset.dx + size.width,
        0,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.white,
      constraints: BoxConstraints(minWidth: size.width, maxWidth: size.width),
      items: const [
        PopupMenuItem(value: 'Male', child: Text('Male')),
        PopupMenuItem(value: 'Female', child: Text('Female')),
      ],
    );

    if (selected != null) widget.onChanged(selected);
  }

  @override
  Widget build(BuildContext context) {
    final isHint = widget.value == null || widget.value!.isEmpty;

    return InkWell(
      onTap: _openMenu,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        key: _key,
        decoration: InputDecoration(
          labelText: 'Gender',
          isDense: true,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.grayBlue, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColors.richTealBlue,
              width: 1.2,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                isHint ? '-' : widget.value!,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isHint ? AppColors.mediumGrey : Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
          ],
        ),
      ),
    );
  }
}
