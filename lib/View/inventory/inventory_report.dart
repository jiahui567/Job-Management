import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';

enum InventoryReportType { stockLevel, restock, usage }

enum ReportViewMode { table, cards }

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
  ReportViewMode _viewMode = ReportViewMode.table;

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

  void _onViewModeChanged(ReportViewMode mode) {
    if (mode == _viewMode) return;
    setState(() => _viewMode = mode);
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
          notes: null,
          usageRate: null,
          minStock: data.minStock,
          status: _stockStatus(data.quantity, data.minStock),
          usedCount: null,
          totalCount: null,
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
          notes: data.lastNotes,
          usageRate: null,
          minStock: data.minStock,
          status: 'Restocked',
          usedCount: null,
          totalCount: null,
        );
      case InventoryReportType.usage:
        final referenceDate =
            data.lastUsed ?? data.requestedDate ?? data.expectedDateNeeded;
        final safeUsedCount = math.max(0, data.usedCount);
        final combinedTotal =
            safeUsedCount + math.max(0, data.quantity);
        final rawPool = data.totalCount > 0 ? data.totalCount : combinedTotal;
        final safePool = rawPool > 0 ? rawPool : 0;
        final adjustedUsedCount =
            safePool > 0 ? math.min(safeUsedCount, safePool) : safeUsedCount;

        double resolvedRate;
        if (safePool > 0) {
          resolvedRate = (adjustedUsedCount / safePool) * 100;
        } else {
          final rawRate = data.usageRate;
          resolvedRate = rawRate != null
              ? (rawRate <= 1 ? rawRate * 100 : rawRate)
              : 0;
        }

        final status =
            _usageStatus(resolvedRate) ?? _stockStatus(data.quantity, data.minStock);
        final totalForDisplay = safePool > 0 ? safePool : 0;

        return _ReportEntry(
          type: type,
          partName: data.partName,
          partId: data.partId,
          category: data.category,
          quantity: data.quantity,
          unitValue: unitValue,
          stockValue: stockValue,
          referenceDate: referenceDate,
          notes: data.lastNotes,
          usageRate: resolvedRate,
          minStock: data.minStock,
          status: status,
          usedCount: adjustedUsedCount,
          totalCount: totalForDisplay,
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
      if (status.isGranted || status.isLimited) {
        return true;
      }

      final manageStatus = await Permission.manageExternalStorage.request();
      return manageStatus.isGranted;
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
        name: displayName,
        bytes: bytes,
        ext: 'csv',
        mimeType: MimeType.csv,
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

  List<_ReportColumn> _columnsForType(InventoryReportType type) {
    String cleanText(String? value) {
      if (value == null) return 'N/A';
      final trimmed = value.trim();
      if (trimmed.isEmpty) return 'N/A';
      return trimmed.replaceAll('\n', ' ');
    }

    String cleanNumber(num? value) {
      if (value == null) return 'N/A';
      return _numberFormat.format(value);
    }

    String cleanCurrency(double? value) {
      if (value == null) return 'N/A';
      return _currencyFormat.format(value);
    }

    String cleanDate(DateTime? value) {
      if (value == null) return 'N/A';
      return _dateFormat.format(value);
    }

    String cleanUsage(double? value) => _formatUsageRate(value);

    String cleanUsagePair(int? used, int? total) {
      final safeUsed = math.max(0, used ?? 0);
      final safeTotal = math.max(0, total ?? 0);
      return '${_numberFormat.format(safeUsed)} / '
          '${_numberFormat.format(safeTotal)}';
    }

    switch (type) {
      case InventoryReportType.stockLevel:
        return [
          _ReportColumn(
            label: 'Part Name',
            valueBuilder: (entry) => cleanText(entry.partName),
          ),
          _ReportColumn(
            label: 'Category',
            valueBuilder: (entry) => cleanText(entry.category),
          ),
          _ReportColumn(
            label: 'Quantity',
            valueBuilder: (entry) => cleanNumber(entry.quantity),
            isNumeric: true,
          ),
          _ReportColumn(
            label: 'Min Stock',
            valueBuilder: (entry) => cleanNumber(entry.minStock),
            isNumeric: true,
          ),
          _ReportColumn(
            label: 'Status',
            valueBuilder: (entry) => cleanText(entry.status),
          ),
          _ReportColumn(
            label: 'Unit Value',
            valueBuilder: (entry) => cleanCurrency(entry.unitValue),
            isNumeric: true,
          ),
          _ReportColumn(
            label: 'Stock Value',
            valueBuilder: (entry) => cleanCurrency(entry.stockValue),
            isNumeric: true,
          ),
          _ReportColumn(
            label: 'Last Updated',
            valueBuilder: (entry) => cleanDate(entry.referenceDate),
          ),
        ];
      case InventoryReportType.restock:
        return [
          _ReportColumn(
            label: 'Part Name',
            valueBuilder: (entry) => cleanText(entry.partName),
          ),
          _ReportColumn(
            label: 'Quantity',
            valueBuilder: (entry) => cleanNumber(entry.quantity),
            isNumeric: true,
          ),
          _ReportColumn(
            label: 'Restocked On',
            valueBuilder: (entry) => cleanDate(entry.referenceDate),
          ),
          _ReportColumn(
            label: 'Unit Value',
            valueBuilder: (entry) => cleanCurrency(entry.unitValue),
            isNumeric: true,
          ),
          _ReportColumn(
            label: 'Stock Value',
            valueBuilder: (entry) => cleanCurrency(entry.stockValue),
            isNumeric: true,
          ),
          _ReportColumn(
            label: 'Notes',
            valueBuilder: (entry) => cleanText(entry.notes),
          ),
        ];
      case InventoryReportType.usage:
        return [
          _ReportColumn(
            label: 'Part Name',
            valueBuilder: (entry) => cleanText(entry.partName),
          ),
          _ReportColumn(
            label: 'Quantity',
            valueBuilder: (entry) => cleanNumber(entry.quantity),
            isNumeric: true,
          ),
          _ReportColumn(
            label: 'Used / Total',
            valueBuilder: (entry) =>
                cleanUsagePair(entry.usedCount, entry.totalCount),
          ),
          _ReportColumn(
            label: 'Usage Rate',
            valueBuilder: (entry) => cleanUsage(entry.usageRate),
            isNumeric: true,
          ),
          _ReportColumn(
            label: 'Usage Status',
            valueBuilder: (entry) => cleanText(entry.status),
          ),
          _ReportColumn(
            label: 'Last Activity',
            valueBuilder: (entry) => cleanDate(entry.referenceDate),
          ),
          _ReportColumn(
            label: 'Stock Value',
            valueBuilder: (entry) => cleanCurrency(entry.stockValue),
            isNumeric: true,
          ),
        ];
    }
  }

  List<String> _csvHeaders() =>
      _columnsForType(_selectedType).map((column) => column.label).toList();

  List<String> _csvRowForEntry(_ReportEntry entry) =>
      _columnsForType(entry.type)
          .map((column) => column.valueBuilder(entry))
          .toList();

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

  Widget _buildViewModeSelector() {
    return Wrap(
      spacing: 8,
      children: [
        ChoiceChip(
          label: const Text('Table view'),
          selected: _viewMode == ReportViewMode.table,
          onSelected: (_) => _onViewModeChanged(ReportViewMode.table),
        ),
        ChoiceChip(
          label: const Text('Card view'),
          selected: _viewMode == ReportViewMode.cards,
          onSelected: (_) => _onViewModeChanged(ReportViewMode.cards),
        ),
      ],
    );
  }

  String _formatNumberValue(num? value) =>
      value == null ? 'N/A' : _numberFormat.format(value);

  String _formatCurrencyValue(double? value) =>
      value == null ? 'N/A' : _currencyFormat.format(value);

  String _formatUsageRate(double? value) {
    final resolved = value ?? 0;
    final abs = resolved.abs();
    final decimals = abs >= 100
        ? 0
        : abs >= 10
            ? 1
            : 2;
    return '${resolved.toStringAsFixed(decimals)}%';
  }

  String _formatUsageRatio(int? used, int? total) {
    final safeUsed = math.max(0, used ?? 0);
    final safeTotal = math.max(0, total ?? 0);
    return '${_numberFormat.format(safeUsed)} / '
        '${_numberFormat.format(safeTotal)}';
  }


  String _formatStatusValue(String? status) {
    if (status == null || status.trim().isEmpty) return 'N/A';
    return status.trim();
  }

  String _formatDisplayDate(DateTime? date) =>
      date == null ? 'N/A' : _dateFormat.format(date);

  Color _statusColor(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('out')) return const Color(0xFFD32F2F);
    if (lower.contains('low')) return const Color(0xFFFF8F00);
    if (lower.contains('fast') || lower.contains('in')) {
      return const Color(0xFF2E7D32);
    }
    if (lower.contains('slow') || lower.contains('idle')) {
      return const Color(0xFF455A64);
    }
    return const Color(0xFF233D4A);
  }

  Widget _buildStatusTag(String text) {
    final color = _statusColor(text);
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(
        text,
        style: GoogleFonts.urbanist(
          fontWeight: FontWeight.w700,
          color: color,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildCardRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.urbanist(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF57636C),
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.urbanist(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF021036),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntryCard(_ReportEntry entry) {
    final accent = _accentColorForType(entry.type);
    final statusText = _formatStatusValue(entry.status);

    final List<Widget> rows = [];

    switch (entry.type) {
      case InventoryReportType.stockLevel:
        rows
          ..add(_buildCardRow('Category', entry.category ?? 'N/A'))
          ..add(_buildCardRow('Quantity', _formatNumberValue(entry.quantity)))
          ..add(_buildCardRow('Min stock',
              entry.minStock != null ? _formatNumberValue(entry.minStock) : 'Not set'))
          ..add(_buildCardRow('Unit value', _formatCurrencyValue(entry.unitValue)))
          ..add(_buildCardRow('Stock value', _formatCurrencyValue(entry.stockValue)))
          ..add(_buildCardRow('Last updated', _formatDisplayDate(entry.referenceDate)));
        break;
      case InventoryReportType.restock:
        rows
          ..add(_buildCardRow('Quantity added', _formatNumberValue(entry.quantity)))
          ..add(_buildCardRow('Restocked on', _formatDisplayDate(entry.referenceDate)))
          ..add(_buildCardRow('Unit value', _formatCurrencyValue(entry.unitValue)))
          ..add(_buildCardRow('Stock value', _formatCurrencyValue(entry.stockValue)))
          ..add(_buildCardRow('Notes',
              (entry.notes == null || entry.notes!.trim().isEmpty) ? '—' : entry.notes!.trim()));
        break;
      case InventoryReportType.usage:
        rows
          ..add(_buildCardRow('Quantity', _formatNumberValue(entry.quantity)))
          ..add(_buildCardRow(
              'Used vs total', _formatUsageRatio(entry.usedCount, entry.totalCount)))
          ..add(_buildCardRow(
              'Usage rate', _formatUsageRate(entry.usageRate)))

          ..add(_buildCardRow('Last activity', _formatDisplayDate(entry.referenceDate)))
          ..add(_buildCardRow('Stock value', _formatCurrencyValue(entry.stockValue)));
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E3E7), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12021036),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  entry.partName,
                  style: GoogleFonts.urbanist(
                    fontWeight: FontWeight.w700,
                    color: accent,
                    fontSize: 16,
                  ),
                ),
              ),
              if (statusText != 'N/A') _buildStatusTag(statusText),
            ],
          ),
          const SizedBox(height: 12),
          ...rows,
        ],
      ),
    );
  }

  Widget _buildCardsView() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _reportEntries.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, index) => _buildEntryCard(_reportEntries[index]),
    );
  }

  Widget _buildResultBody(BuildContext context) {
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

    if (_viewMode == ReportViewMode.cards) {
      return _buildCardsView();
    }

    final columns = _columnsForType(_selectedType);
    final accent = _accentColorForType(_selectedType);
    final screenWidth = MediaQuery.of(context).size.width;
    const horizontalPadding = 32.0;
    const columnSpacing = 16.0;
    final double computedWidth =
        (screenWidth - horizontalPadding - (columns.length - 1) * columnSpacing) /
            columns.length;
    final double cellWidth = computedWidth.clamp(96.0, 220.0);

    Widget _buildHeader(String label, bool isNumeric) {
      return SizedBox(
        width: cellWidth,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            label,
            textAlign: isNumeric ? TextAlign.right : TextAlign.left,
            style: GoogleFonts.urbanist(
              fontWeight: FontWeight.w700,
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ),
      );
    }

    Widget _buildCell(_ReportColumn column, _ReportEntry entry) {
      return SizedBox(
        width: cellWidth,
        child: Text(
          column.valueBuilder(entry),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          softWrap: true,
          textAlign: column.isNumeric ? TextAlign.right : TextAlign.left,
          style: GoogleFonts.urbanist(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF3B2E5A),
            fontSize: 12,
          ),
        ),
      );
    }

    final dataColumns = columns
        .map((column) => DataColumn(
              numeric: column.isNumeric,
              label: _buildHeader(column.label, column.isNumeric),
            ))
        .toList();

    final dataRows = _reportEntries
        .map((entry) => DataRow(
              cells: columns
                  .map((column) => DataCell(_buildCell(column, entry)))
                  .toList(),
            ))
        .toList();

    final double baseTableWidth =
        cellWidth * columns.length + columnSpacing * (columns.length - 1);
    final double minTableWidth =
        math.max(baseTableWidth, screenWidth - horizontalPadding);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: minTableWidth,
          ),
          child: Material(
            color: Colors.white,
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(accent),
              dataRowColor: MaterialStateProperty.all(Colors.white),
              showBottomBorder: true,
              dividerThickness: 1.0,
              columnSpacing: columnSpacing,
              horizontalMargin: 12,
              dataRowMinHeight: 52,
              dataRowMaxHeight: 72,
              columns: dataColumns,
              rows: dataRows,
            ),
          ),
        ),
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
                                // const SizedBox(width: 12),
                                // Expanded(
                                //   child: OutlinedButton.icon(
                                //     onPressed: _exportCsv,
                                //     icon: const Icon(
                                //       Icons.download_rounded,
                                //       size: 18,
                                //       color: Color(0xFF08415A),
                                //     ),
                                //     label: Text(
                                //       'Export CSV',
                                //       style: GoogleFonts.urbanist(
                                //         fontWeight: FontWeight.w600,
                                //         color: const Color(0xFF233D4A),
                                //         fontSize: 16,
                                //       ),
                                //     ),
                                //     style: OutlinedButton.styleFrom(
                                //       minimumSize:
                                //           const Size(double.infinity, 44),
                                //       padding: const EdgeInsets.symmetric(
                                //           horizontal: 16),
                                //       backgroundColor:
                                //           const Color(0xFFF1F4F8),
                                //       side: const BorderSide(
                                //         color: Color(0xFF233D4A),
                                //         width: 1.5,
                                //       ),
                                //       shape: RoundedRectangleBorder(
                                //         borderRadius: BorderRadius.circular(8),
                                //       ),
                                //       elevation: 0,
                                //     ),
                                //   ),
                                // ),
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Report Results',
                                        style: GoogleFonts.urbanist(
                                          fontWeight: FontWeight.w800,
                                          color: const Color(0xFF3B2E5A),
                                          fontSize: 18,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      _buildViewModeSelector(),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                _buildResultCountChip(),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              height: 1,
                              color: const Color(0xFF021036),
                            ),
                            const SizedBox(height: 16),
                            _buildResultBody(context),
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
    required this.notes,
    required this.usageRate,
    required this.minStock,
    required this.status,
    required this.usedCount,
    required this.totalCount,
  });

  final InventoryReportType type;
  final String partName;
  final String? partId;
  final String? category;
  final int quantity;
  final double? unitValue;
  final double? stockValue;
  final DateTime? referenceDate;
  final String? notes;
  final double? usageRate;
  final int? minStock;
  final String? status;
  final int? usedCount;
  final int? totalCount;
}

class _ReportColumn {
  const _ReportColumn({
    required this.label,
    required this.valueBuilder,
    this.isNumeric = false,
  });

  final String label;
  final String Function(_ReportEntry entry) valueBuilder;
  final bool isNumeric;
}

class _SparePartReportData {
  const _SparePartReportData({
    required this.id,
    required this.partName,
    required this.partId,
    required this.category,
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
    required this.lastNotes,
    required this.usedCount,
    required this.totalCount,
  });

  final String id;
  final String partName;
  final String? partId;
  final String? category;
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
  final String? lastNotes;
  final int usedCount;
  final int totalCount;

  factory _SparePartReportData.fromSnapshot(
      QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final quantity = _parseInt(data['quantity']);
    final usedCount = _extractUsedCount(data);
    final totalCount =
        _extractTotalCount(data, quantity: quantity, usedCount: usedCount);
    return _SparePartReportData(
      id: doc.id,
      partName: _parseString(data['partName']) ?? 'Untitled Part',
      partId: _parseString(data['partId']),
      category: _parseString(data['category']),
      quantity: quantity,
      minStock: _parseIntNullable(data['minStock']),
      cost: _parseDouble(data['cost']),
      price: _parseDouble(data['price']),
      sellPrice: _parseDouble(data['sellPrice']),
      usageRate: _parseDouble(data['usageRate']),
      requestedDate: _parseDate(data['requestedDate']),
      expectedDateNeeded: _parseDate(data['expectedDateNeeded']),
      lastRestocked: _parseDate(data['lastRestocked']),
      lastUsed: _parseDate(data['lastUsed'] ?? data['usageDate']),
      lastNotes: _parseString(data['lastNotes']),
      usedCount: usedCount,
      totalCount: totalCount,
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

int _aggregateUsage(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  if (value is Iterable) {
    var total = 0;
    for (final item in value) {
      total += _aggregateUsage(item);
    }
    return total;
  }
  if (value is Map) {
    int best = 0;
    for (final key in const ['used', 'usedCount', 'quantity', 'qty', 'count', 'value', 'amount']) {
      if (value.containsKey(key)) {
        final parsed = _aggregateUsage(value[key]);
        if (parsed > best) {
          best = parsed;
        }
      }
    }
    return best;
  }
  return 0;
}

int _extractUsedCount(Map<String, dynamic> data) {
  int best = 0;
  for (final key in const [
    'usedCount',
    'usageCount',
    'usageTotal',
    'totalUsed',
    'used',
    'usedQty',
    'usageQty',
    'quantityUsed',
    'consumed',
  ]) {
    final parsed = _aggregateUsage(data[key]);
    if (parsed > best) {
      best = parsed;
    }
  }

  for (final key in const ['usageHistory', 'usageLogs', 'usageRecords', 'usage']) {
    final parsed = _aggregateUsage(data[key]);
    if (parsed > best) {
      best = parsed;
    }
  }

  return best;
}

int _extractTotalCount(Map<String, dynamic> data,
    {required int quantity, required int usedCount}) {
  int best = 0;
  for (final key in const [
    'totalCount',
    'totalQuantity',
    'totalSparePart',
    'totalStock',
    'initialQuantity',
    'initialStock',
    'startingQuantity',
    'originalQuantity',
    'totalUnits',
    'total',
    'overallQuantity',
    'quantityTotal',
  ]) {
    final parsed = _aggregateUsage(data[key]);
    if (parsed > best) {
      best = parsed;
    }
  }

  if (best <= 0) {
    final combined = usedCount + quantity;
    if (combined > 0) {
      best = combined;
    }
  }

  if (best <= 0) {
    best = quantity;
  }

  return best < 0 ? 0 : best;
}
