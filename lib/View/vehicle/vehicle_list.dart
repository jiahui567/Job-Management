import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'add_vehicle.dart';
import 'vehicle_detail.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../Controller/vehicle_controller.dart';
import '../crm/add_customer.dart';

class VehicleListWidget extends StatefulWidget {
  const VehicleListWidget({super.key});

  static String routeName = 'vehicle_list';
  static String routePath = '/vehicleList';

  @override
  State<VehicleListWidget> createState() => _VehicleListWidgetState();
}

class _VehicleListWidgetState extends State<VehicleListWidget> {
  final vehicleService = VehicleService();
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  String _search = '';
  String? _selectedBrand;
  String? _selectedFuelType;
  static const RangeValues kDefaultYearRange = RangeValues(2000, 2025);
  static const RangeValues kDefaultMileageRange = RangeValues(0, 999999);

  @override
  void initState() {
    super.initState();
    // _model = createModel(context, () => VehicleListModel());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  RangeValues _yearRange = kDefaultYearRange;
  RangeValues _mileageRange = kDefaultMileageRange;

  bool get _hasAnyFilter =>
      (_selectedBrand?.isNotEmpty ?? false) ||
      (_selectedFuelType?.isNotEmpty ?? false) ||
      _yearRange != kDefaultYearRange ||
      _mileageRange != kDefaultMileageRange ||
      _search.isNotEmpty;

  void _clearAllFilters() {
    setState(() {
      _selectedBrand = null;
      _selectedFuelType = null;
      _yearRange = kDefaultYearRange;
      _mileageRange = kDefaultMileageRange;
      _searchController.clear();
      _search = '';
    });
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
        backgroundColor: Color(0xFFF8F8F8),
        appBar: AppBar(
          backgroundColor: Color(0xFF021036),
          automaticallyImplyLeading: false,
          title: Text(
            'Vehicle List',
            style: GoogleFonts.interTight(
              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                letterSpacing: 0.0,
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          actions: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Color(0xFF2ca212),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  iconSize: 48,
                  icon: Icon(Icons.add_rounded, color: Colors.white, size: 24),
                  onPressed: () async {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const VMAddVehicleWidget(),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
          centerTitle: true,
          elevation: 2,
        ),
        body: SafeArea(
          top: true,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              SizedBox(height: 12),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _searchController,
                        autofocus: false,
                        textInputAction: TextInputAction.search,
                        obscureText: false,
                        onChanged: (val) =>
                            setState(() => _search = val.trim()),

                        decoration: InputDecoration(
                          hintText: 'Search vehicles...',
                          hintStyle: GoogleFonts.notoSans(
                            textStyle: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  letterSpacing: 0.0,
                                  color: Colors.black,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Color(0xFF08415A),
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Colors.blue,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Color(0x00000000),
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Color(0x00000000),
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: Color(0xFF57636C),
                            size: 20,
                          ),
                        ),
                        style: GoogleFonts.notoSans(
                          textStyle: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                letterSpacing: 0.0,
                                color: Colors.black,
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        cursorColor: Colors.black,
                      ),
                    ),
                    IconButton(
                      iconSize: 48,
                      color: Colors.white,
                      icon: Icon(
                        Icons.tune_rounded,
                        color: Colors.black,
                        size: 24,
                      ),
                      onPressed: () async {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                          ),
                          builder: (context) {
                            return StatefulBuilder(
                              builder: (context, setModalState) {
                                return Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        "Filters",
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleLarge,
                                      ),

                                      const SizedBox(height: 16),

                                      // 🔹 Brand dropdown (from DB)
                                      FutureBuilder<QuerySnapshot>(
                                        future: FirebaseFirestore.instance
                                            .collection('vehicles')
                                            .get(),
                                        builder: (context, snapshot) {
                                          if (!snapshot.hasData) {
                                            return const CircularProgressIndicator();
                                          }
                                          final brands = snapshot.data!.docs
                                              .map(
                                                (doc) =>
                                                    doc['brand']?.toString() ??
                                                    '',
                                              )
                                              .where((b) => b.isNotEmpty)
                                              .toSet()
                                              .toList();

                                          return DropdownButtonFormField<
                                            String
                                          >(
                                            value: _selectedBrand,
                                            hint: const Text("Select Brand"),
                                            items: brands
                                                .map(
                                                  (b) => DropdownMenuItem(
                                                    value: b,
                                                    child: Text(b),
                                                  ),
                                                )
                                                .toList(),
                                            onChanged: (val) {
                                              setModalState(
                                                () => _selectedBrand = val,
                                              );
                                              setState(
                                                () => _selectedBrand = val,
                                              );
                                            },
                                          );
                                        },
                                      ),

                                      const SizedBox(height: 16),

                                      DropdownButtonFormField<String>(
                                        value: _selectedFuelType,
                                        hint: const Text("Select Fuel Type"),
                                        items: const [
                                          DropdownMenuItem(
                                            value: 'gasoline',
                                            child: Text('Gasoline'),
                                          ),
                                          DropdownMenuItem(
                                            value: 'diesel',
                                            child: Text('Diesel'),
                                          ),
                                          DropdownMenuItem(
                                            value: 'electric',
                                            child: Text('Electric'),
                                          ),
                                          DropdownMenuItem(
                                            value: 'hybrid',
                                            child: Text('Hybrid'),
                                          ),
                                        ],
                                        onChanged: (val) {
                                          setModalState(
                                            () => _selectedFuelType = val,
                                          );
                                          setState(
                                            () => _selectedFuelType = val,
                                          );
                                        },
                                      ),

                                      const SizedBox(height: 16),

                                      Text(
                                        "Year Range: ${_yearRange.start.round()} - ${_yearRange.end.round()}",
                                      ),
                                      RangeSlider(
                                        values: _yearRange,
                                        min: 1990,
                                        max: DateTime.now().year.toDouble(),
                                        divisions: 30,
                                        labels: RangeLabels(
                                          _yearRange.start.round().toString(),
                                          _yearRange.end.round().toString(),
                                        ),
                                        onChanged: (val) {
                                          setModalState(() => _yearRange = val);
                                          setState(() => _yearRange = val);
                                        },
                                      ),

                                      const SizedBox(height: 16),

                                      Text(
                                        "Mileage: ${_mileageRange.start.round()} - ${_mileageRange.end.round()} km",
                                      ),
                                      RangeSlider(
                                        values: _mileageRange,
                                        min: 0,
                                        max: 999999,
                                        divisions: 30,
                                        labels: RangeLabels(
                                          _mileageRange.start
                                              .round()
                                              .toString(),
                                          _mileageRange.end.round().toString(),
                                        ),
                                        onChanged: (val) {
                                          setModalState(
                                            () => _mileageRange = val,
                                          );
                                          setState(() => _mileageRange = val);
                                        },
                                      ),

                                      const SizedBox(height: 20),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: () {
                                                setState(() {
                                                  _selectedBrand = null;
                                                  _selectedFuelType = null;
                                                  _yearRange =
                                                      kDefaultYearRange;
                                                  _mileageRange =
                                                      kDefaultMileageRange;
                                                });
                                                Navigator.pop(context);
                                              },
                                              child: const Text(
                                                "Clear Filters",
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: ElevatedButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                              },
                                              child: const Text("Apply"),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12),
              if (_hasAnyFilter)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if ((_selectedBrand?.isNotEmpty ?? false))
                              InputChip(
                                label: Text('Brand: ${_selectedBrand!}'),
                                onDeleted: () =>
                                    setState(() => _selectedBrand = null),
                              ),
                            if ((_selectedFuelType?.isNotEmpty ?? false))
                              InputChip(
                                label: Text('Fuel: ${_selectedFuelType!}'),
                                onDeleted: () =>
                                    setState(() => _selectedFuelType = null),
                              ),
                            if (_yearRange != kDefaultYearRange)
                              InputChip(
                                label: Text(
                                  'Year: ${_yearRange.start.round()}–${_yearRange.end.round()}',
                                ),
                                onDeleted: () => setState(
                                  () => _yearRange = kDefaultYearRange,
                                ),
                              ),
                            if (_mileageRange != kDefaultMileageRange)
                              InputChip(
                                label: Text(
                                  'Mileage: ${_mileageRange.start.round()}–${_mileageRange.end.round()} km',
                                ),
                                onDeleted: () => setState(
                                  () => _mileageRange = kDefaultMileageRange,
                                ),
                              ),
                            if (_search.isNotEmpty)
                              InputChip(
                                label: Text('Search: $_search'),
                                onDeleted: () {
                                  setState(() {
                                    _searchController.clear();
                                    _search = '';
                                  });
                                },
                              ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: _clearAllFilters,
                        child: const Text('Clear all'),
                      ),
                    ],
                  ),
                ),

              SizedBox(height: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: StreamBuilder<List<Map<String, dynamic>>>(
                    stream: vehicleService.streamVehiclesWithCustomer(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (!snapshot.hasData) {
                        return const Center(child: Text("No data available"));
                      }

                      final all = snapshot.data!;
                      final term = _search.toLowerCase();

                      bool matches(String? s) =>
                          (s ?? '').toLowerCase().contains(term);

                      final list = all.where((row) {
                        final vehicle = row['vehicle'] as Map<String, dynamic>;
                        final cus = row['customer'] as Map<String, dynamic>;

                        // 🔹 Filter conditions
                        final brandMatch =
                            _selectedBrand == null ||
                            vehicle['brand'] == _selectedBrand;

                        final fuelMatch =
                            _selectedFuelType == null ||
                            vehicle['fuelType'] == _selectedFuelType;

                        final year =
                            int.tryParse(vehicle['year']?.toString() ?? '0') ??
                            0;
                        final yearMatch =
                            year >= _yearRange.start.round() &&
                            year <= _yearRange.end.round();

                        final mileage =
                            int.tryParse(
                              vehicle['mileage']?.toString() ?? '0',
                            ) ??
                            0;
                        final mileageMatch =
                            mileage >= _mileageRange.start.round() &&
                            mileage <= _mileageRange.end.round();

                        final searchMatch =
                            term.isEmpty ||
                            matches(vehicle['plateNumber']?.toString()) ||
                            matches(vehicle['model']?.toString()) ||
                            matches(cus['name']?.toString());

                        return brandMatch &&
                            fuelMatch &&
                            yearMatch &&
                            mileageMatch &&
                            searchMatch;
                      }).toList();
                      final totalVehicles = list.length;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 🔹 Counter box
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF021036),
                                width: 1.5,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  blurRadius: 4,
                                  color: Colors.black12,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              "Total Vehicles: $totalVehicles",
                              style: GoogleFonts.notoSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                          ),

                          // 🔹 List / Empty state
                          if (list.isEmpty)
                            const Expanded(
                              child: Center(
                                child: Text("No results for your search."),
                              ),
                            )
                          else
                            Expanded(
                              child: ListView.builder(
                                padding: EdgeInsets.zero,
                                itemCount: list.length,
                                itemBuilder: (context, index) {
                                  final row = list[index];
                                  final vehicle =
                                      row['vehicle'] as Map<String, dynamic>;
                                  final customer =
                                      row['customer'] as Map<String, dynamic>;
                                  final docId = row['vehicleId'] as String;
                                  final base64Image = vehicle['photoBase64'];
                                  final plateNumber =
                                      vehicle['plateNumber'] ?? 'N/A';
                                  final model = vehicle['model'] ?? 'N/A';
                                  final brand = vehicle['brand'] ?? 'N/A';
                                  Uint8List? bytes;
                                  if (base64Image != null &&
                                      base64Image.isNotEmpty) {
                                    try {
                                      bytes = base64Decode(base64Image);
                                    } catch (e) {
                                      debugPrint("Error decoding base64: $e");
                                    }
                                  }

                                  return Container(
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: const Color(0xFF233d4a),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: ListTile(
                                      leading: bytes != null
                                          ? ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              child: Image.memory(
                                                bytes,
                                                width: 80,
                                                height: 60,
                                                fit: BoxFit.cover,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.directions_car,
                                              size: 40,
                                              color: Colors.grey,
                                            ),
                                      title: Text(
                                        plateNumber,
                                        style: GoogleFonts.notoSans(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.black,
                                        ),
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons
                                                    .confirmation_number_outlined,
                                                size: 16,
                                                color: Color(0xFF57636C),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                "$brand $model",
                                                style: GoogleFonts.notoSans(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(
                                                    0xFF57636C,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.person_outline,
                                                size: 16,
                                                color: Color(0xFF57636C),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                customer['name'] ?? '',
                                                style: GoogleFonts.notoSans(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(
                                                    0xFF57636C,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      trailing: const Icon(
                                        Icons.chevron_right_rounded,
                                        color: Color(0xFF57636C),
                                      ),
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                VMVehicleDetailWidget(
                                                  docId: docId,
                                                ),
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
