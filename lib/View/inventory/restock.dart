import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../Controller/spare_part_controller.dart';

class IVRestockWidget extends StatefulWidget {
  final String sparePartId;
  const IVRestockWidget({super.key, required this.sparePartId});

  @override
  State<IVRestockWidget> createState() => _IVRestockWidgetState();
}

class _IVRestockWidgetState extends State<IVRestockWidget> {
  final SparePartController _controller = SparePartController();
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController qtyController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  late final Future<Map<String, dynamic>?> _partFuture;
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy');

  DateTime? _selectedDate;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _partFuture = _controller.fetchSparePartDetail(widget.sparePartId);
  }

  @override
  void dispose() {
    qtyController.dispose();
    notesController.dispose();
    super.dispose();
  }

  String? _validateQuantity(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Please enter a quantity to add';
    }
    final qty = int.tryParse(text);
    if (qty == null) {
      return 'Enter a valid whole number';
    }
    if (qty <= 0) {
      return 'Quantity must be greater than zero';
    }
    if (qty > 999999) {
      return 'Quantity is too large';
    }
    return null;
  }

  String? _validateNotes(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    if (value.trim().length > 250) {
      return 'Please keep the notes under 250 characters';
    }
    return null;
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE0E3E7), width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF4B39EF), width: 1.2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFEE4444), width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFEE4444), width: 1.2),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.urbanist(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF57636C),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.urbanist(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF101518),
            ),
          ),
        ),
      ],
    );
  }

  Widget _statusChip(String text, Color background, Color foreground) {
    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(
        text,
        style: GoogleFonts.urbanist(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
    );
  }

  Widget _currentStockDisplay(int quantity, int minStock) {
    if (quantity <= 0) {
      return _statusChip('Out of stock', Colors.red.shade50, Colors.red);
    }
    if (minStock > 0 && quantity < minStock) {
      return _statusChip(
        'Low stock: $quantity / $minStock',
        Colors.orange.shade50,
        Colors.orangeAccent,
      );
    }
    return Text(
      '$quantity units',
      style: GoogleFonts.urbanist(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF101518),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submitRestock(Map<String, dynamic> part) async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fix the highlighted fields.')),
      );
      return;
    }

    final qtyToAdd = int.parse(qtyController.text.trim());
    final partName = (part['partName'] ?? 'this part').toString();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm restock'),
        content: Text(
          'Add $qtyToAdd unit${qtyToAdd == 1 ? '' : 's'} to "$partName"?'
          '${_selectedDate != null ? '\nRequired by: ${_dateFormat.format(_selectedDate!)}' : ''}'
          '${notesController.text.trim().isNotEmpty ? '\nNotes: ${notesController.text.trim()}' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2CA212),
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirm != true) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _controller.restockSparePart(
        docId: widget.sparePartId,
        quantityToAdd: qtyToAdd,
        notes: notesController.text.trim().isEmpty
            ? null
            : notesController.text.trim(),
        requiredDate:
            _selectedDate != null ? _selectedDate!.toIso8601String() : null,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Stock updated for "$partName"'),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to restock: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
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
        backgroundColor: const Color(0xFFEFECEC),
        appBar: AppBar(
          backgroundColor: const Color(0xFF021036),
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFFFAF6F4),
              size: 30,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Restock',
            style: GoogleFonts.urbanist(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFF1F4F8),
            ),
          ),
          elevation: 0,
        ),
        body: SafeArea(
          top: true,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: FutureBuilder<Map<String, dynamic>?>(
              future: _partFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (!snapshot.hasData || snapshot.data == null) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 80),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                          const SizedBox(height: 12),
                          Text(
                            'Unable to load spare part details.',
                            style: GoogleFonts.urbanist(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF57636C),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final part = snapshot.data!;
                final partName = (part['partName'] ?? 'Unnamed Part').toString();
                final category = (part['category'] ?? '—').toString();
                final quantity = (part['quantity'] is int)
                    ? part['quantity'] as int
                    : int.tryParse('${part['quantity']}') ?? 0;
                final minStock = (part['minStock'] is int)
                    ? part['minStock'] as int
                    : int.tryParse('${part['minStock']}') ?? 0;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F4F8),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF021036),
                          width: 1.4,
                        ),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.inventory_2_outlined,
                                  color: Color(0xFF780C28), size: 22),
                              const SizedBox(width: 8),
                              Text(
                                'Spare Part Info',
                                style: GoogleFonts.urbanist(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF021036),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _summaryRow('Name', partName),
                          const SizedBox(height: 8),
                          _summaryRow('Category', category.isEmpty ? '—' : category),
                          const SizedBox(height: 8),
                          _summaryRow(
                            'Min stock level',
                            minStock > 0 ? '$minStock units' : 'Not set',
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Current stock',
                                style: GoogleFonts.urbanist(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF57636C),
                                ),
                              ),
                              _currentStockDisplay(quantity, minStock),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F4F8),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF021036),
                                width: 1.4,
                              ),
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.add_circle_outline,
                                        color: Color(0xFF780C28), size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Restock quantity',
                                      style: GoogleFonts.urbanist(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF57636C),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: qtyController,
                                  validator: _validateQuantity,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  decoration: _inputDecoration('Enter quantity to add'),
                                  style: GoogleFonts.urbanist(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF101518),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_today_outlined,
                                        color: Color(0xFF780C28), size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Required by',
                                      style: GoogleFonts.urbanist(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF57636C),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: _pickDate,
                                  child: Container(
                                    width: double.infinity,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: const Color(0xFFE0E3E7),
                                        width: 1.2,
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    alignment: Alignment.centerLeft,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          _selectedDate == null
                                              ? 'Select a date (optional)'
                                              : _dateFormat.format(_selectedDate!),
                                          style: GoogleFonts.urbanist(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF57636C),
                                          ),
                                        ),
                                        const Icon(Icons.date_range,
                                            color: Color(0xFF57636C), size: 20),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Row(
                                  children: [
                                    const Icon(Icons.sticky_note_2_outlined,
                                        color: Color(0xFF780C28), size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Additional notes',
                                      style: GoogleFonts.urbanist(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF57636C),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: notesController,
                                  validator: _validateNotes,
                                  maxLines: 3,
                                  maxLength: 250,
                                  decoration:
                                      _inputDecoration('Add notes for the warehouse team'),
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
                          Align(
                            alignment: Alignment.center,
                            child: ElevatedButton.icon(
                              onPressed: _isSubmitting
                                  ? null
                                  : () => _submitRestock(part),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                  vertical: 14,
                                ),
                                backgroundColor: const Color(0xFF2CA212),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: _isSubmitting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                Colors.white),
                                      ),
                                    )
                                  : const Icon(Icons.check_circle_outline),
                              label: Text(
                                _isSubmitting ? 'Processing...' : 'Confirm Restock',
                                style: GoogleFonts.urbanist(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
