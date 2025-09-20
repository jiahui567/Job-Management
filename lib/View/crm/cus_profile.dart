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
  final _customerController = CustomerController();

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  String? _gender;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();

    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final gender = (_gender ?? '').trim();

    if (name.isEmpty || phone.isEmpty || email.isEmpty || gender.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete name, phone, email and gender.'),
        ),
      );
      return;
    }

    try {
      await _customerController.updateCustomer(widget.customerId, {
        'name': name,
        'phone': phone,
        'email': email.toLowerCase(),
        'gender': gender,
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: const [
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
        body: StreamBuilder<Customer>(
          stream: _customerController.watchCustomer(widget.customerId),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snap.hasData) {
              return const Center(child: Text('Customer not found'));
            }
            final customer = snap.data!;
            if (_nameCtrl.text != customer.name) {
              _nameCtrl.text = customer.name;
            }
            if (_phoneCtrl.text != customer.phone) {
              _phoneCtrl.text = customer.phone;
            }
            if (_emailCtrl.text != customer.email) {
              _emailCtrl.text = customer.email;
            }
            _gender ??= (customer.gender.isEmpty ? null : customer.gender);

            return SafeArea(
              child: SingleChildScrollView(
                // move form further down
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),

                    // Name
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: _fieldDecoration('Name'),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 12),

                    // Phone
                    TextFormField(
                      controller: _phoneCtrl,
                      decoration: _fieldDecoration('Phone Number'),
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 12),

                    // Email
                    TextFormField(
                      controller: _emailCtrl,
                      decoration: _fieldDecoration('Email Address'),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 12),

                    // Gender
                    _GenderFormField(
                      value: _gender,
                      onChanged: (v) => setState(() => _gender = v),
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
                    StreamBuilder<List<Map<String, String>>>(
                      stream: _customerController.streamVehiclesForCustomer(
                        widget.customerId,
                      ),
                      builder: (context, vsnap) {
                        if (vsnap.connectionState == ConnectionState.waiting) {
                          return _vehicleTile(t, 'Loading…');
                        }
                        final list = vsnap.data ?? const [];
                        if (list.isEmpty) {
                          return _vehicleTile(t, 'No vehicles registered.');
                        }
                        return Column(
                          children: list.map((v) {
                            final brand = v['brand'] ?? '';
                            final model = v['model'] ?? '';
                            final plate = v['plateNumber'] ?? '';
                            final text = [
                              if (brand.isNotEmpty) brand,
                              if (model.isNotEmpty) model,
                              if (plate.isNotEmpty) plate,
                            ].join(' • ');
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _vehicleTile(t, text),
                            );
                          }).toList(),
                        );
                      },
                    ),

                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.imperialRed,
                          foregroundColor: AppColors.floralWhite,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        child: const Text(
                          'Save Changes',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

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
        offset.dy + size.height + 6,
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
