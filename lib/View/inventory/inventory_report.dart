import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';

enum InventoryReportType { stockLevel, restock, usage }

String _labelForType(InventoryReportType type) {
  switch (type) {
    case InventoryReportType.stockLevel:
      return 'Stock Level';
    case InventoryReportType.restock:
      return 'Restock Log';
    case InventoryReportType.usage:
      return 'Usage Report';
  }
}

Color _accentColorForType(InventoryReportType type) {
  switch (type) {
    case InventoryReportType.stockLevel:
      return const Color(0xFF233D4A);
    case InventoryReportType.restock:
      return const Color(0xFF2E7D32);
    case InventoryReportType.usage:
      return const Color(0xFF6A1B9A);
  }
}

IconData _iconForType(InventoryReportType type) {
  switch (type) {
    case InventoryReportType.stockLevel:
      return Icons.inventory_2_outlined;
    case InventoryReportType.restock:
      return Icons.autorenew_rounded;
    case InventoryReportType.usage:
      return Icons.insights_rounded;
  }
}

class IVInventoryReportWidget extends StatefulWidget {
  const IVInventoryReportWidget({super.key});

  static String routeName = 'IV_InventoryReport';
  static String routePath = 'iVInventoryReport';

  @override
  State<IVInventoryReportWidget> createState() =>
      _IVInventoryReportWidgetState();
}

class _IVInventoryReportWidgetState extends State<IVInventoryReportWidget> {
  final scaffoldKey = GlobalKey<ScaffoldState>();

  final NumberFormat _currencyFormat =
      NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);
  final NumberFormat _numberFormat = NumberFormat.decimalPattern();
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy');

  bool _isLoading = true;
  String? _errorMessage;

  DateTime? _startDate;
  DateTime? _endDate;
  InventoryReportType _selectedType = InventoryReportType.stockLevel;
  String _selectedPartId = '__all';

  List<_SparePartReportData> _allParts = const [];
  List<_ReportEntry> _reportEntries = const [];

  @override
  void initState() {
    super.initState();
    _loadParts();
  }

  Future<void> _loadParts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('spare_parts')
          .get();

      final parts = snapshot.docs
          .map((doc) => _SparePartReportData.fromSnapshot(doc))
          .toList()
        ..sort((a, b) =>
            a.partName.toLowerCase().compareTo(b.partName.toLowerCase()));

      if (!mounted) return;

      setState(() {
        _allParts = parts;
        _isLoading = false;
        if (!_allParts.any((p) => p.id == _selectedPartId)) {
          _selectedPartId = '__all';
        }
      });

      _applyFilters();
    } catch (e, st) {
      debugPrint('Failed to load inventory report data: $e\n$st');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage =
            'Unable to load inventory data. Please try again later.';
        _allParts = const [];
        _reportEntries = const [];
      });
    }
  }

  DateTime _startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  DateTime _endOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day, 23, 59, 59, 999);

  Future<void> _selectDate({required bool isStart}) async {
    final now = DateTime.now();
    final current = isStart
        ? (_startDate ?? now)
        : (_endDate ?? _startDate ?? now);

    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );

    if (picked == null) {
      return;
    }

    setState(() {
      final normalized = _startOfDay(picked);
      if (isStart) {
        _startDate = normalized;
        if (_endDate != null && _endDate!.isBefore(_startDate!)) {
          _endDate = _startDate;
        }
      } else {
        _endDate = normalized;
        if (_startDate != null && _startDate!.isAfter(_endDate!)) {
          _startDate = _endDate;
        }
      }
    });

    _applyFilters();
  }

  void _clearStartDate() {
    setState(() => _startDate = null);
    _applyFilters();
  }

  void _clearEndDate() {
    setState(() => _endDate = null);
    _applyFilters();
  }

  void _onPartChanged(String? value) {
    if (value == null || value == _selectedPartId) return;
    setState(() => _selectedPartId = value);
    _applyFilters();
  }

  void _onTypeChanged(InventoryReportType? value) {
    if (value == null || value == _selectedType) return;
    setState(() => _selectedType = value);
    _applyFilters();
  }

  void _applyFilters({bool showFeedback = false}) {
    if (_startDate != null && _endDate != null &&
        _startDate!.isAfter(_endDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Start date cannot be after the end date.'),
        ),
      );
      return;
    }

    final start = _startDate != null ? _startOfDay(_startDate!) : null;
    final end = _endDate != null ? _endOfDay(_endDate!) : null;
    final type = _selectedType;
    final selectedId = _selectedPartId;

    final List<_ReportEntry> entries = [];

    for (final part in _allParts) {
      if (selectedId != '__all' && part.id != selectedId) {
        continue;
      }

      final entry = _buildEntry(part, type);
      if (entry == null) {
        continue;
      }

      final date = entry.referenceDate;
      if (start != null && (date == null || date.isBefore(start))) {
        continue;
      }
      if (end != null && (date == null || date.isAfter(end))) {
        continue;
      }

      entries.add(entry);
    }

    if (type == InventoryReportType.restock ||
        type == InventoryReportType.usage) {
      entries.sort((a, b) {
        final aDate = a.referenceDate ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.referenceDate ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
    } else {
      entries.sort((a, b) =>
          a.partName.toLowerCase().compareTo(b.partName.toLowerCase()));
    }

    setState(() {
      _reportEntries = entries;
    });

    if (showFeedback) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Filters applied (${entries.length} item${entries.length == 1 ? '' : 's'}).',
          ),
        ),
      );
    }
  }

  _ReportEntry? _buildEntry(
      _SparePartReportData data, InventoryReportType type) {
    final unitValue = _resolveUnitValue(data);
    final stockValue =
        unitValue != null ? unitValue * data.quantity : null;

    switch (type) {
      case InventoryReportType.stockLevel:
        return _ReportEntry(
          type: type,
          partName: data.partName,
          partId: data.partId,
          category: data.category,
          quantity: data.quantity,
          unitValue: unitValue,
          stockValue: stockValue,
          referenceDate:
              data.lastRestocked ?? data.requestedDate ?? data.expectedDateNeeded,
          location: data.department,
          notes: null,
          usageRate: null,
          minStock: data.minStock,
          status: _stockStatus(data.quantity, data.minStock),
        );
      case InventoryReportType.restock:
        if (data.lastRestocked == null) {
          return null;
        }
        return _ReportEntry(
          type: type,
          partName: data.partName,
          partId: data.partId,
          category: data.category,
          quantity: data.quantity,
          unitValue: unitValue,
          stockValue: stockValue,
          referenceDate: data.lastRestocked,
          location: data.lastWarehouse ?? data.department,
          notes: data.lastNotes,
          usageRate: null,
          minStock: data.minStock,
          status: 'Restocked',
        );
      case InventoryReportType.usage:
        final referenceDate =
            data.lastUsed ?? data.requestedDate ?? data.expectedDateNeeded;
        return _ReportEntry(
          type: type,
          partName: data.partName,
          partId: data.partId,
          category: data.category,
          quantity: data.quantity,
          unitValue: unitValue,
          stockValue: stockValue,
          referenceDate: referenceDate,
          location: data.department,
          notes: data.lastNotes,
          usageRate: data.usageRate,
          minStock: data.minStock,
          status: _usageStatus(data.usageRate) ??
              _stockStatus(data.quantity, data.minStock),
        );
    }
  }

  double? _resolveUnitValue(_SparePartReportData data) {
    return data.cost ?? data.price ?? data.sellPrice;
  }

  String _stockStatus(int quantity, int? minStock) {
    if (quantity <= 0) return 'Out of Stock';
    if (minStock != null && minStock > 0 && quantity < minStock) {
      return 'Low Stock';
    }
    return 'In Stock';
  }

  String? _usageStatus(double? rate) {
    if (rate == null) return null;
    if (rate >= 10) return 'Fast Moving';
    if (rate >= 3) return 'Active';
    if (rate > 0) return 'Slow Moving';
    return 'Idle';
  }

  Future<bool> _ensureStoragePermissions() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }

    try {
      var status = await Permission.storage.status;
      if (status.isGranted || status.isLimited) {
        return true;
      }

      status = await Permission.storage.request();
      return status.isGranted || status.isLimited;
    } catch (e, st) {
      debugPrint('Failed to request storage permission: $e\n$st');
      return false;
    }
  }

  Future<void> _exportCsv() async {
    if (_reportEntries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No report data to export.')),
      );
      return;
    }

    final hasStoragePermission = await _ensureStoragePermissions();
    if (!hasStoragePermission) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Storage permission is required to export the report.'),
        ),
      );
      return;
    }

    final headers = _csvHeaders();
    final rows = <List<String>>[headers];

    for (final entry in _reportEntries) {
      rows.add(_csvRowForEntry(entry));
    }

    final buffer = StringBuffer();
    for (final row in rows) {
      buffer.writeln(row.map(_escapeCsvField).join(','));
    }

    final filename =
        'inventory_${_selectedType.name}_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}';
    final displayName = '$filename.csv';
    final bytes = Uint8List.fromList(utf8.encode(buffer.toString()));

    try {
      final savedPath = await FileSaver.instance.saveFile(
        name: filename,
        bytes: bytes,
        ext: 'csv',
        mimeType: MimeType.csv,
        androidOptions: const AndroidOptions(
          publicDir: AndroidPublicDir.download,
        ),
      );

      final resolvedPath =
          (savedPath != null && savedPath.isNotEmpty)
              ? savedPath
              : '/storage/emulated/0/Download/$displayName';

      debugPrint('Inventory report exported to $resolvedPath.');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Report saved to: $resolvedPath')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to export CSV: $e')),
      );
    }
  }

  List<String> _csvHeaders() {
    switch (_selectedType) {
      case InventoryReportType.stockLevel:
        return [
          'Part Name',
          'Part ID',
          'Category',
          'Quantity',
          'Min Stock',
          'Status',
          'Unit Value',
          'Stock Value',
          'Last Updated',
          'Location',
        ];
      case InventoryReportType.restock:
        return [
          'Part Name',
          'Part ID',
          'Quantity',
          'Restocked On',
          'Location',
          'Unit Value',
          'Stock Value',
          'Notes',
        ];
      case InventoryReportType.usage:
        return [
          'Part Name',
          'Part ID',
          'Quantity',
          'Usage Rate',
          'Usage Status',
          'Last Activity',
          'Stock Value',
          'Location',
        ];
    }
  }

  List<String> _csvRowForEntry(_ReportEntry entry) {
    final quantity = entry.quantity.toString();
    final unitValue =
        entry.unitValue != null ? _currencyFormat.format(entry.unitValue) : '';
    final stockValue =
        entry.stockValue != null ? _currencyFormat.format(entry.stockValue) : '';
    final dateString =
        entry.referenceDate != null ? _dateFormat.format(entry.referenceDate!) : '';

    switch (entry.type) {
      case InventoryReportType.stockLevel:
        return [
          entry.partName,
          entry.partId ?? '',
          entry.category ?? '',
          quantity,
          entry.minStock?.toString() ?? '',
          entry.status ?? '',
          unitValue,
          stockValue,
          dateString,
          entry.location ?? '',
        ];
      case InventoryReportType.restock:
        return [
          entry.partName,
          entry.partId ?? '',
          quantity,
          dateString,
          entry.location ?? '',
          unitValue,
          stockValue,
          entry.notes ?? '',
        ];
      case InventoryReportType.usage:
        return [
          entry.partName,
          entry.partId ?? '',
          quantity,
          entry.usageRate?.toStringAsFixed(2) ?? '',
          entry.status ?? '',
          dateString,
          stockValue,
          entry.location ?? '',
        ];
    }
  }

  String _escapeCsvField(String value) {
    final needsQuotes =
        value.contains(',') || value.contains('"') || value.contains('\n');
    final escaped = value.replaceAll('"', '""');
    return needsQuotes ? '"$escaped"' : escaped;
  }

  String _formatDate(DateTime? date) {
    if (date == null) {
      return 'Select date';
    }
    return _dateFormat.format(date);
  }

  List<DropdownMenuItem<String>> _buildPartDropdownItems() {
    final items = <DropdownMenuItem<String>>[
      DropdownMenuItem(
        value: '__all',
        child: Text(
          'All Spare Parts',
          style: GoogleFonts.urbanist(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF3B2E5A),
            fontSize: 14,
          ),
        ),
      ),
    ];

    for (final part in _allParts) {
      items.add(
        DropdownMenuItem(
          value: part.id,
          child: Text(
            part.partName,
            style: GoogleFonts.urbanist(
              fontWeight: FontWeight.w600,
              color: const Color(0xFF3B2E5A),
              fontSize: 14,
            ),
          ),
        ),
      );
    }

    return items;
  }

  Widget _buildResultCountChip() {
    final count = _reportEntries.length;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE6EEFF),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(
        '$count item${count == 1 ? '' : 's'}',
        style: GoogleFonts.urbanist(
          fontWeight: FontWeight.w700,
          color: const Color(0xFF233D4A),
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildResultBody() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFFFE6E6),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(16),
        child: Text(
          _errorMessage!,
          style: GoogleFonts.urbanist(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF8A1C1C),
            fontSize: 14,
          ),
        ),
      );
    }

    if (_reportEntries.isEmpty) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F8FA),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 48,
              color: Colors.grey.shade500,
            ),
            const SizedBox(height: 12),
            Text(
              'No records match the selected filters.',
              textAlign: TextAlign.center,
              style: GoogleFonts.urbanist(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF57636C),
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: _reportEntries.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final entry = _reportEntries[index];
        return _ReportEntryCard(
          entry: entry,
          currencyFormat: _currencyFormat,
          numberFormat: _numberFormat,
          dateFormat: _dateFormat,
        );
      },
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
        backgroundColor: const Color(0xFFF1F4F8),
        appBar: AppBar(
          backgroundColor: const Color(0xFF021036),
          automaticallyImplyLeading: false,
          leading: IconButton(
            iconSize: 60,
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFFFAF6F4),
              size: 30,
            ),
            onPressed: () async {
              Navigator.pop(context);
            },
          ),
          title: Text(
            'Inventory Report',
            style: GoogleFonts.urbanist(
              fontWeight: FontWeight.w800,
              color: const Color(0xFFF1F4F8),
              fontSize: 20,
            ),
          ),
          centerTitle: false,
          elevation: 2,
        ),
        body: SafeArea(
          top: true,
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFFEFECEC),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFE0E3E7),
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Filter Options',
                                  style: GoogleFonts.urbanist(
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF3B2E5A),
                                    fontSize: 18,
                                  ),
                                ),
                                const Icon(
                                  Icons.filter_list_rounded,
                                  color: Color(0xFF57636C),
                                  size: 20,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _FilterDateTile(
                                    label: 'Start Date',
                                    value: _formatDate(_startDate),
                                    onTap: () => _selectDate(isStart: true),
                                    onClear: _startDate != null
                                        ? _clearStartDate
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _FilterDateTile(
                                    label: 'End Date',
                                    value: _formatDate(_endDate),
                                    onTap: () => _selectDate(isStart: false),
                                    onClear:
                                        _endDate != null ? _clearEndDate : null,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              value: _selectedPartId,
                              items: _buildPartDropdownItems(),
                              onChanged: _onPartChanged,
                              icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Color(0xFF57636C),
                                size: 20,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Select Spare Part',
                                hintStyle: GoogleFonts.urbanist(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                  fontSize: 14,
                                ),
                                filled: true,
                                fillColor: const Color(0xFFF1F4F8),
                                contentPadding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFE0E3E7),
                                    width: 1,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFE0E3E7),
                                    width: 1,
                                  ),
                                ),
                              ),
                              style: GoogleFonts.urbanist(
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF3B2E5A),
                                fontSize: 14,
                              ),
                              dropdownColor: const Color(0xFFF1F4F8),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<InventoryReportType>(
                              value: _selectedType,
                              items: InventoryReportType.values
                                  .map((type) => DropdownMenuItem(
                                        value: type,
                                        child: Text(
                                          _labelForType(type),
                                          style: GoogleFonts.urbanist(
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF3B2E5A),
                                            fontSize: 14,
                                          ),
                                        ),
                                      ))
                                  .toList(),
                              onChanged: _onTypeChanged,
                              icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Color(0xFF57636C),
                                size: 20,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Report Type',
                                hintStyle: GoogleFonts.urbanist(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                  fontSize: 14,
                                ),
                                filled: true,
                                fillColor: const Color(0xFFF1F4F8),
                                contentPadding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFE0E3E7),
                                    width: 1,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFE0E3E7),
                                    width: 1,
                                  ),
                                ),
                              ),
                              style: GoogleFonts.urbanist(
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF3B2E5A),
                                fontSize: 14,
                              ),
                              dropdownColor: const Color(0xFFF1F4F8),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () =>
                                        _applyFilters(showFeedback: true),
                                    icon: const Icon(
                                      Icons.refresh_rounded,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                    label: Text(
                                      'Apply Filter',
                                      style: GoogleFonts.urbanist(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                        fontSize: 16,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      minimumSize:
                                          const Size(double.infinity, 44),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16),
                                      backgroundColor:
                                          const Color(0xFF233D4A),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _exportCsv,
                                    icon: const Icon(
                                      Icons.download_rounded,
                                      size: 18,
                                      color: Color(0xFF08415A),
                                    ),
                                    label: Text(
                                      'Export CSV',
                                      style: GoogleFonts.urbanist(
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF233D4A),
                                        fontSize: 16,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      minimumSize:
                                          const Size(double.infinity, 44),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16),
                                      backgroundColor:
                                          const Color(0xFFF1F4F8),
                                      side: const BorderSide(
                                        color: Color(0xFF233D4A),
                                        width: 1.5,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      elevation: 0,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF233D4A),
                          width: 1.5,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Report Results',
                                  style: GoogleFonts.urbanist(
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF3B2E5A),
                                    fontSize: 18,
                                  ),
                                ),
                                _buildResultCountChip(),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              height: 1,
                              color: const Color(0xFF021036),
                            ),
                            const SizedBox(height: 16),
                            _buildResultBody(),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReportEntryCard extends StatelessWidget {
  const _ReportEntryCard({
    required this.entry,
    required this.currencyFormat,
    required this.numberFormat,
    required this.dateFormat,
  });

  final _ReportEntry entry;
  final NumberFormat currencyFormat;
  final NumberFormat numberFormat;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    final accent = _accentColorForType(entry.type);
    final icon = _iconForType(entry.type);

    final metrics = _buildMetrics(accent);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withOpacity(0.25), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(10),
                child: Icon(icon, color: accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.partName,
                      style: GoogleFonts.urbanist(
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF161C24),
                        fontSize: 16,
                      ),
                    ),
                    if ((entry.partId ?? '').isNotEmpty)
                      Text(
                        'Part No: ${entry.partId}',
                        style: GoogleFonts.urbanist(
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF57636C),
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              if (entry.status != null && entry.status!.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    entry.status!,
                    style: GoogleFonts.urbanist(
                      fontWeight: FontWeight.w700,
                      color: accent,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          if ((entry.category ?? '').isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Chip(
                  label: Text(
                    entry.category!,
                    style: GoogleFonts.urbanist(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF233D4A),
                      fontSize: 12,
                    ),
                  ),
                  backgroundColor: const Color(0xFFE6F2FF),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: metrics.map((m) => _MetricTile(metric: m)).toList(),
          ),
          if ((entry.notes ?? '').isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FB),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(12),
              child: Text(
                entry.notes!,
                style: GoogleFonts.urbanist(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF444B54),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<_Metric> _buildMetrics(Color accent) {
    final metrics = <_Metric>[
      _Metric(
        label: 'Quantity',
        value: numberFormat.format(entry.quantity),
        icon: Icons.inventory_2_rounded,
        color: accent,
      ),
    ];

    if (entry.minStock != null) {
      metrics.add(
        _Metric(
          label: 'Min Stock',
          value: numberFormat.format(entry.minStock!),
          icon: Icons.stacked_bar_chart_rounded,
          color: const Color(0xFF8E24AA),
        ),
      );
    }

    if (entry.unitValue != null) {
      metrics.add(
        _Metric(
          label: 'Unit Value',
          value: currencyFormat.format(entry.unitValue!),
          icon: Icons.price_change_rounded,
          color: const Color(0xFF2E7D32),
        ),
      );
    }

    if (entry.stockValue != null) {
      metrics.add(
        _Metric(
          label: 'Stock Value',
          value: currencyFormat.format(entry.stockValue!),
          icon: Icons.attach_money_rounded,
          color: const Color(0xFF1565C0),
        ),
      );
    }

    if (entry.referenceDate != null) {
      final label = entry.type == InventoryReportType.restock
          ? 'Restocked On'
          : entry.type == InventoryReportType.usage
              ? 'Last Activity'
              : 'Last Updated';
      metrics.add(
        _Metric(
          label: label,
          value: dateFormat.format(entry.referenceDate!),
          icon: Icons.event_available_rounded,
          color: const Color(0xFF455A64),
        ),
      );
    }

    if (entry.location != null && entry.location!.isNotEmpty) {
      metrics.add(
        _Metric(
          label: 'Location',
          value: entry.location!,
          icon: Icons.location_on_outlined,
          color: const Color(0xFFEF6C00),
        ),
      );
    }

    if (entry.usageRate != null) {
      metrics.add(
        _Metric(
          label: 'Usage Rate',
          value: entry.usageRate!.toStringAsFixed(2),
          icon: Icons.show_chart_rounded,
          color: const Color(0xFF6A1B9A),
        ),
      );
    }

    return metrics;
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.metric});

  final _Metric metric;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 120),
      decoration: BoxDecoration(
        color: metric.color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(metric.icon, size: 16, color: metric.color),
              const SizedBox(width: 6),
              Text(
                metric.label,
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.w600,
                  color: metric.color.withOpacity(0.9),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            metric.value,
            style: GoogleFonts.urbanist(
              fontWeight: FontWeight.w800,
              color: const Color(0xFF212B36),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterDateTile extends StatelessWidget {
  const _FilterDateTile({
    required this.label,
    required this.value,
    required this.onTap,
    this.onClear,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF1F4F8),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: const Color(0xFFE0E3E7),
            width: 1.2,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.urbanist(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF57636C),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value,
                    style: GoogleFonts.urbanist(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF021036),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            if (onClear != null)
              IconButton(
                onPressed: onClear,
                splashRadius: 18,
                icon: const Icon(
                  Icons.close_rounded,
                  color: Color(0xFF57636C),
                  size: 18,
                ),
              ),
            const Icon(
              Icons.calendar_today_rounded,
              color: Color(0xFF021036),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportEntry {
  const _ReportEntry({
    required this.type,
    required this.partName,
    required this.partId,
    required this.category,
    required this.quantity,
    required this.unitValue,
    required this.stockValue,
    required this.referenceDate,
    required this.location,
    required this.notes,
    required this.usageRate,
    required this.minStock,
    required this.status,
  });

  final InventoryReportType type;
  final String partName;
  final String? partId;
  final String? category;
  final int quantity;
  final double? unitValue;
  final double? stockValue;
  final DateTime? referenceDate;
  final String? location;
  final String? notes;
  final double? usageRate;
  final int? minStock;
  final String? status;
}

class _Metric {
  const _Metric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
}

class _SparePartReportData {
  const _SparePartReportData({
    required this.id,
    required this.partName,
    required this.partId,
    required this.category,
    required this.department,
    required this.quantity,
    required this.minStock,
    required this.cost,
    required this.price,
    required this.sellPrice,
    required this.usageRate,
    required this.requestedDate,
    required this.expectedDateNeeded,
    required this.lastRestocked,
    required this.lastUsed,
    required this.lastWarehouse,
    required this.lastNotes,
  });

  final String id;
  final String partName;
  final String? partId;
  final String? category;
  final String? department;
  final int quantity;
  final int? minStock;
  final double? cost;
  final double? price;
  final double? sellPrice;
  final double? usageRate;
  final DateTime? requestedDate;
  final DateTime? expectedDateNeeded;
  final DateTime? lastRestocked;
  final DateTime? lastUsed;
  final String? lastWarehouse;
  final String? lastNotes;

  factory _SparePartReportData.fromSnapshot(
      QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return _SparePartReportData(
      id: doc.id,
      partName: _parseString(data['partName']) ?? 'Untitled Part',
      partId: _parseString(data['partId']),
      category: _parseString(data['category']),
      department: _parseString(data['department']),
      quantity: _parseInt(data['quantity']),
      minStock: _parseIntNullable(data['minStock']),
      cost: _parseDouble(data['cost']),
      price: _parseDouble(data['price']),
      sellPrice: _parseDouble(data['sellPrice']),
      usageRate: _parseDouble(data['usageRate']),
      requestedDate: _parseDate(data['requestedDate']),
      expectedDateNeeded: _parseDate(data['expectedDateNeeded']),
      lastRestocked: _parseDate(data['lastRestocked']),
      lastUsed: _parseDate(data['lastUsed'] ?? data['usageDate']),
      lastWarehouse: _parseString(data['lastWarehouse']),
      lastNotes: _parseString(data['lastNotes']),
    );
  }
}

int _parseInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is double) return value.round();
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

int? _parseIntNullable(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

double? _parseDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

String? _parseString(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

DateTime? _parseDate(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) {
    if (value.isEmpty) return null;
    try {
      return DateTime.parse(value);
    } catch (_) {
      return null;
    }
  }
  if (value is int) {
    if (value > 1000000000000) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    if (value > 1000000000) {
      return DateTime.fromMillisecondsSinceEpoch(value * 1000);
    }
  }
  return null;
}
