import 'dart:ui';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../spare_parts_model.dart';

class VMAddServiceWidget extends StatefulWidget {
  const VMAddServiceWidget({super.key});

  static String routeName = 'VM_addService';
  static String routePath = 'vMAddService';

  @override
  State<VMAddServiceWidget> createState() => _VMAddServiceWidgetState();
}

class _VMAddServiceWidgetState extends State<VMAddServiceWidget> {

  final scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _serviceTypeController = TextEditingController();
  final TextEditingController _mileageController = TextEditingController();
  final TextEditingController _serviceRemarkController = TextEditingController();
  XFile? _pickedImage;
  List<Map<String, dynamic>> selectedItems = [];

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
            // borderColor: Colors.transparent,
            // borderRadius: 30,
            // borderWidth: 1,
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
                    child: Column(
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
                                  // controller: _model.textController1,
                                  // focusNode: _model.textFieldFocusNode1,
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
                                    errorBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0x00000000),
                                        width: 1,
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
                                SizedBox(height:8),
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _serviceTypeController,
                                        readOnly: true, // Prevent manual typing
                                        onTap: () async {
                                          DateTime? pickedDate = await showDatePicker(
                                            context: context,
                                            initialDate: DateTime.now(),
                                            firstDate: DateTime(2025),
                                            lastDate: DateTime(2100),
                                          );

                                          if (pickedDate != null) {
                                            _serviceTypeController.text = "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                                            // TimeOfDay? pickedTime = await showTimePicker(
                                            //   context: context,
                                            //   initialTime: TimeOfDay.now(),
                                            // );
                                            //
                                            // if (pickedTime != null) {
                                            //   // Combine date & time
                                            //   final DateTime finalDateTime = DateTime(
                                            //     pickedDate.year,
                                            //     pickedDate.month,
                                            //     pickedDate.day,
                                            //     pickedTime.hour,
                                            //     pickedTime.minute,
                                            //   );
                                            //
                                            //   // Format as dd/MM/yyyy HH:mm
                                            //   _serviceTypeController.text =
                                            //   "${finalDateTime.day.toString().padLeft(2, '0')}/"
                                            //       "${finalDateTime.month.toString().padLeft(2, '0')}/"
                                            //       "${finalDateTime.year} "
                                            //       "${pickedTime.hour.toString().padLeft(2, '0')}:"
                                            //       "${pickedTime.minute.toString().padLeft(2, '0')}";
                                            // }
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
                                          hintText: 'Mileage',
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
                                              width: 1,
                                            ),
                                            borderRadius:
                                            BorderRadius.circular(8),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color:Color(0xFF4B39EF),
                                              width: 1,
                                            ),
                                            borderRadius:
                                            BorderRadius.circular(8),
                                          ),
                                          errorBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Color(0x00000000),
                                              width: 1,
                                            ),
                                            borderRadius:
                                            BorderRadius.circular(8),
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

                                      ),
                                    ),
                                    SizedBox(width:8),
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
                                              future: fetchSpareParts(),
                                              builder: (context, snapshot) {
                                                if (!snapshot.hasData) {
                                                  return const Center(child: CircularProgressIndicator());
                                                }

                                                final parts = snapshot.data!;

                                                return ListView.builder(
                                                  shrinkWrap: true,
                                                  itemCount: parts.length,
                                                  itemBuilder: (context, index) {
                                                    final part = parts[index];
                                                    return ListTile(
                                                      title: Text(part['partsName'] ?? 'No Name'),
                                                      subtitle: Text('Price: ${part['unitPrice'] ?? 'N/A'}'),
                                                      onTap: () {
                                                        Navigator.pop(context, part); // return selected part
                                                      },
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
                                              'name': selectedPart['partsName'],
                                              'partNumber': selectedPart['partNo'],
                                              'quantity': selectedPart['stock'],
                                              'price': selectedPart['unitPrice'] ?? 0.0,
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
                                    color: Color(0xFFF1F4F8),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Color(0xFFE0E3E7),
                                      width: 1,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(12),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.max,
                                          mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Engine Oil Filter',
                                                    style: GoogleFonts.urbanist(
                                                      textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                        letterSpacing: 0.0,
                                                        color: Colors.black,
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                    'Part #: OF-2847',
                                                    style: GoogleFonts.urbanist(
                                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                        letterSpacing: 0.0,
                                                        color: Color(0xFF57636C),
                                                        fontSize: 16,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                    EdgeInsetsDirectional
                                                        .fromSTEB(
                                                        0, 4, 0, 0),
                                                    child: Row(
                                                      mainAxisSize:
                                                      MainAxisSize.max,
                                                      children: [
                                                        Container(
                                                          decoration:
                                                          BoxDecoration(
                                                            color:Color(0xFF04A24C),
                                                            borderRadius:
                                                            BorderRadius.circular(12),
                                                          ),
                                                          child: Padding(
                                                            padding:
                                                            EdgeInsetsDirectional.fromSTEB(8, 4, 8, 4),
                                                            child: Text(
                                                              'In Stock',
                                                              style: GoogleFonts.notoSans(
                                                                textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                                  letterSpacing: 0.0,
                                                                  color: Colors.black,
                                                                  fontSize: 10,
                                                                  fontWeight: FontWeight.w500,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        Text(
                                                          'Qty: 1',
                                                          style: GoogleFonts.urbanist(
                                                            textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                              letterSpacing: 0.0,
                                                              color: Color(0xFF57636C),
                                                              fontSize: 10,
                                                              fontWeight: FontWeight.w500,
                                                            ),
                                                          ),
                                                        ),
                                                        SizedBox(width:8),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Column(
                                              mainAxisSize: MainAxisSize.max,
                                              crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  '\$24.99',
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                      letterSpacing: 0.0,
                                                      color: Colors.black,
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                                IconButton(
                                                  icon: const Icon(
                                                    Icons.close_rounded,
                                                    color: Color(0xFFE21C3D),
                                                    size: 16,
                                                  ),
                                                  onPressed: () {
                                                    print('IconButton pressed ...');
                                                  },
                                                  iconSize: 24, // clickable size
                                                  padding: EdgeInsets.zero,
                                                  constraints: const BoxConstraints(),
                                                )
                                              ],
                                            ),
                                          ],
                                        ),
                                        SizedBox(height:12),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(height:8),
                                Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Color(0xFFF1F4F8),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Color(0xFFE0E3E7),
                                      width: 1,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(12),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.max,
                                          mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Labor - Oil Change Service',
                                                    style: GoogleFonts.urbanist(
                                                      textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                        letterSpacing: 0.0,
                                                        color: Colors.black,
                                                        fontSize: 16,
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                    '1.5 hours @ \$85/hr',
                                                    style: GoogleFonts.urbanist(
                                                      textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                        letterSpacing: 0.0,
                                                        color: Colors.black,
                                                        fontSize: 10,
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                    EdgeInsetsDirectional.fromSTEB(0, 4, 0, 0),
                                                    child: Row(
                                                      mainAxisSize:
                                                      MainAxisSize.max,
                                                      children: [
                                                        Container(
                                                          decoration:
                                                          BoxDecoration(
                                                            color: Color(0xFF4B39EF),
                                                            borderRadius:
                                                            BorderRadius.circular(12),
                                                          ),
                                                          child: Padding(
                                                            padding:
                                                            EdgeInsetsDirectional.fromSTEB(8, 4, 8, 4),
                                                            child: Text(
                                                              'Service',
                                                              style: GoogleFonts.notoSans(
                                                                textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                                  letterSpacing: 0.0,
                                                                  color: Colors.black,
                                                                  fontSize: 10,
                                                                  fontWeight: FontWeight.w500,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        SizedBox(width:8),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Column(
                                              mainAxisSize: MainAxisSize.max,
                                              crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  '\$127.50',
                                                  style: GoogleFonts.urbanist(
                                                    textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                                      letterSpacing: 0.0,
                                                      color: Colors.black,
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                                Container(
                                                  width: 24,
                                                  height: 24,
                                                  decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(12),
                                                    color: Colors.transparent, // matches FlutterFlow default
                                                  ),
                                                  child: IconButton(
                                                    icon: const Icon(
                                                      Icons.close_rounded,
                                                      color: Color(0xFFE21C3D), // exact FlutterFlow color
                                                      size: 16,
                                                    ),
                                                    onPressed: () {
                                                      print('IconButton pressed ...');
                                                    },
                                                    padding: EdgeInsets.zero,
                                                    constraints: const BoxConstraints(),
                                                    splashRadius: 12, // ripple matches border radius
                                                  ),
                                                )

                                              ],
                                            ),
                                          ],
                                        ),
                                        SizedBox(height:12),
                                      ],
                                    ),
                                  ),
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
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Parts Total:',
                                      style: GoogleFonts.urbanist(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Colors.black,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '\$70.98',
                                      style: GoogleFonts.urbanist(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Colors.black,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height:6),
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Labor Total:',
                                      style: GoogleFonts.urbanist(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Colors.black,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '\$127.50',
                                      style: GoogleFonts.urbanist(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Colors.black,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height:6),
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Tax(6%):',
                                      style: GoogleFonts.urbanist(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Colors.black,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '\$16.87',
                                      style: GoogleFonts.urbanist(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Colors.black,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Divider(
                                  thickness: 3,
                                  color: Color(0xFFE0E3E7),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Total Cost:',
                                      style: GoogleFonts.urbanist(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Colors.black,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '\$215.35',
                                      style: GoogleFonts.urbanist(
                                        textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          letterSpacing: 0.0,
                                          color: Colors.black,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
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
                                    errorBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                        color: Color(0x00000000),
                                        width: 1,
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
                                          color: Colors.black,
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
                        SizedBox(height:80),
                      ],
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
