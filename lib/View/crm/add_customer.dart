import 'package:flutter/material.dart';
import '../../Controller/customer_controller.dart';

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

class AddCustomerPage extends StatefulWidget {
  const AddCustomerPage({super.key});

  @override
  State<AddCustomerPage> createState() => _AddCustomerPageState();
}

class _AddCustomerPageState extends State<AddCustomerPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  String? _gender;

  final CustomerController _customerController = CustomerController();
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? v, String label) {
    if (v == null || v.trim().isEmpty) return 'Please enter $label';
    return null;
  }

  String? _validateEmail(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'Please enter email';
    final ok = RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value);
    if (!ok) return 'Invalid email format';
    return null;
  }

  String? _validatePhone(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'Please enter phone number';
    if (!RegExp(r'^[0-9+\-\s]{7,20}$').hasMatch(value)) {
      return 'Invalid phone number';
    }
    return null;
  }

  Future<void> _saveCustomer() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await _customerController.addCustomer({
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'gender': _gender,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Customer added successfully')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to add customer: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  InputDecoration _ffInput(String label) {
    return InputDecoration(
      labelText: label,
      isDense: true,
      labelStyle: const TextStyle(fontWeight: FontWeight.w500),
      filled: true,
      fillColor: AppColors.culturedWhite1,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.grayBlue, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.richTealBlue, width: 1),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.transparent, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.transparent, width: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const menuColor = AppColors.culturedWhite1;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.ghost,
        appBar: AppBar(
          backgroundColor: AppColors.richDimmBlue,
          elevation: 2,
          centerTitle: false,
          title: const Text(
            'New Customer Profile',
            style: TextStyle(
              color: AppColors.floralWhite,
              fontWeight: FontWeight.w600,
              fontSize: 20,
            ),
          ),
          iconTheme: const IconThemeData(color: AppColors.floralWhite),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
          child: AutofillGroup(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    keyboardType: TextInputType.name,
                    autofillHints: const [AutofillHints.name],
                    decoration: _ffInput('Name'),
                    validator: (v) => _validateRequired(v, 'customer name'),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 10),

                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    autofillHints: const [AutofillHints.telephoneNumber],
                    decoration: _ffInput('Phone Number'),
                    validator: _validatePhone,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 10),

                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: _ffInput('Email Address'),
                    validator: _validateEmail,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 10),

                  // ── Gender picker (inline error identical to TextFormField)
                  FormField<String>(
                    validator: (_) =>
                        _gender == null ? 'Please select gender' : null,
                    builder: (state) {
                      return PopupMenuButton<String>(
                        offset: const Offset(0, 56),
                        color: menuColor,
                        constraints: const BoxConstraints(
                          minWidth: 140,
                          maxWidth: 180,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        onSelected: (v) {
                          setState(() => _gender = v);
                          state.didChange(v);
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'Male', child: Text('Male')),
                          PopupMenuItem(value: 'Female', child: Text('Female')),
                        ],
                        child: InputDecorator(
                          // Pass the error text here so Flutter renders it
                          // the same as other fields (color & position).
                          decoration: _ffInput(
                            'Gender',
                          ).copyWith(errorText: state.errorText),
                          isEmpty: _gender == null,
                          child: Text(
                            _gender ?? '',
                            style: TextStyle(
                              color: _gender == null
                                  ? AppColors.mediumGrey
                                  : Colors.black,
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _saveCustomer,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.imperialRed,
                        foregroundColor: AppColors.floralWhite,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                        padding: const EdgeInsets.all(8),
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
                              'Submit',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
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
