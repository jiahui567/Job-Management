import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Controller/cus_history_controller.dart';
import '../../Model/cus_history_model.dart';

class _C {
  static const bg = Colors.white;
  static const header = Color(0xFF021036);
  static const card = Color(0xFFF0F3F6);
  static const fieldFill = Color(0xFFF4F6F8);
  static const fieldBorder = Color(0xFFE3E6EA);
  static const accent = Color(0xFF305D72);
  static const danger = Color(0xFFCB3E49);
  static const divider = Color(0xFFEAECEE);
  static const shadow = Color(0x14000000);
  static const hint = Color(0xFF8D96A0);
}

class _ServiceOption {
  final String type;
  final DateTime? date;

  const _ServiceOption(this.type, this.date);
}

class CRMAddNewHistorySheet extends StatefulWidget {
  const CRMAddNewHistorySheet({super.key, required this.customerId});

  final String customerId;

  @override
  State<CRMAddNewHistorySheet> createState() => _CRMAddNewHistorySheetState();
}

class _CRMAddNewHistorySheetState extends State<CRMAddNewHistorySheet> {
  final _formKey = GlobalKey<FormState>();
  final _staffCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime _picked = DateTime.now();

  _ServiceOption? _selectedService;
  String? _channel;

  bool _showServiceMenu = false;
  bool _showChannelMenu = false;

  List<_ServiceOption> _serviceOptions = const [];
  bool _loadingTypes = true;

  final _history = HistoryController();

  @override
  void initState() {
    super.initState();
    _loadServiceOptionsForCustomer();
  }

  @override
  void dispose() {
    _staffCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadServiceOptionsForCustomer() async {
    try {
      final vehiclesSnap = await FirebaseFirestore.instance
          .collection('vehicles')
          .where('customerId', isEqualTo: widget.customerId)
          .get();

      if (vehiclesSnap.docs.isEmpty) {
        if (mounted) {
          setState(() {
            _serviceOptions = const [];
            _loadingTypes = false;
          });
        }
        return;
      }

      final vehicleIds = vehiclesSnap.docs.map((d) => d.id).toList();
      final List<_ServiceOption> collected = [];
      final Set<String> seenKeys = {}; // (type|yyyy-mm-dd)

      String dayKey(DateTime d) {
        final mm = d.month.toString().padLeft(2, '0');
        final dd = d.day.toString().padLeft(2, '0');
        return '${d.year}-$mm-$dd';
      }

      for (var i = 0; i < vehicleIds.length; i += 10) {
        final end = (i + 10 <= vehicleIds.length) ? i + 10 : vehicleIds.length;
        final chunk = vehicleIds.sublist(i, end);

        final servicesSnap = await FirebaseFirestore.instance
            .collection('services')
            .where('vehicleId', whereIn: chunk)
            .get();

        for (final d in servicesSnap.docs) {
          final data = d.data();
          final type = (data['serviceType'] ?? '').toString().trim();
          if (type.isEmpty) continue;

          final ts = data['serviceDate'];
          final dt = (ts is Timestamp) ? ts.toDate() : null;

          final key = (dt == null) ? 'null:$type' : '${dayKey(dt)}:$type';
          if (seenKeys.add(key)) {
            collected.add(_ServiceOption(type, dt));
          }
        }
      }

      collected.sort((a, b) {
        final ad = a.date ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bd = b.date ?? DateTime.fromMillisecondsSinceEpoch(0);
        final cmp = bd.compareTo(ad);
        if (cmp != 0) return cmp;
        return a.type.toLowerCase().compareTo(b.type.toLowerCase());
      });

      if (mounted) {
        setState(() {
          _serviceOptions = collected;
          _loadingTypes = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _serviceOptions = const [];
          _loadingTypes = false;
        });
      }
    }
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now().toLocal();
    final today = DateTime(now.year, now.month, now.day);

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: today,

      ///Assume is today
      firstDate: DateTime(2020),
      lastDate: today,

      ///Cannot over today
      builder: _datePickerBuilder,
      selectableDayPredicate: (d) => !d.isAfter(today),
    );
    if (pickedDate == null) return;

    final initialTime = DateUtils.isSameDay(pickedDate, today)
        ? TimeOfDay.fromDateTime(_picked.isAfter(now) ? now : _picked)
        : TimeOfDay.fromDateTime(_picked);

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: _timePickerBuilder,
    );
    if (pickedTime == null) return;

    var newDt = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    if (DateUtils.isSameDay(newDt, today) && newDt.isAfter(now)) {
      await _showFutureTimeDialog();
      newDt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        now.hour,
        now.minute,
      );
    }

    setState(() => _picked = newDt);
  }

  Future<void> _save() async {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;

    final entry = HistoryEntry(
      id: '',
      customerId: widget.customerId,
      staffName: _staffCtrl.text.trim(),
      serviceType: _selectedService!.type.trim(),
      communicationMethod: _channel!.trim(),
      description: _notesCtrl.text.trim(),
      createdAt: Timestamp.fromDate(_picked),
    );

    await _history.addHistory(entry);
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _showFutureTimeDialog() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        final base = Theme.of(ctx);
        return Theme(
          data: base.copyWith(
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: _C.accent),
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          child: AlertDialog(
            titlePadding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            title: Row(
              children: const [
                Icon(Icons.info_outline, color: _C.header),
                SizedBox(width: 8),
                Text(
                  'Invalid time',
                  style: TextStyle(
                    color: _C.header,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            content: const Text(
              'Future time is not allowed.',
              style: TextStyle(color: Colors.black87),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      },
    );
  }

  ///UI Helpers
  Widget _datePickerBuilder(BuildContext ctx, Widget? child) {
    final base = Theme.of(ctx);
    return Theme(
      data: base.copyWith(
        colorScheme: const ColorScheme.light(
          primary: _C.accent,
          onPrimary: Colors.white,
          onSurface: _C.header,
          surface: Colors.white,
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: _C.accent),
        ),
        datePickerTheme: DatePickerThemeData(
          headerBackgroundColor: _C.header,
          headerForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          dayForegroundColor: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? Colors.white
                : _C.header,
          ),
          todayBorder: const BorderSide(color: _C.accent),
          todayForegroundColor: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? Colors.white
                : _C.accent,
          ),
          todayBackgroundColor: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? _C.accent
                : Colors.transparent,
          ),
          dayOverlayColor: const WidgetStatePropertyAll(_C.accent),
        ),
        dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
      ),
      child: child!,
    );
  }

  Widget _timePickerBuilder(BuildContext ctx, Widget? child) {
    final base = Theme.of(ctx);
    return Theme(
      data: base.copyWith(
        colorScheme: const ColorScheme.light(
          primary: _C.hint,
          onPrimary: Colors.white,
          onSurface: _C.header,
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: _C.hint),
        ),
        timePickerTheme: TimePickerThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          dialHandColor: Colors.black,
          dialBackgroundColor: _C.hint,
          hourMinuteColor: WidgetStateColor.resolveWith(
            (s) => s.contains(WidgetState.selected) ? _C.accent : Colors.white,
          ),
          hourMinuteTextColor: WidgetStateColor.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Colors.white : _C.header,
          ),
          dayPeriodColor: WidgetStateColor.resolveWith(
            (s) => s.contains(WidgetState.selected) ? _C.accent : Colors.white,
          ),
          dayPeriodTextColor: WidgetStateColor.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Colors.white : _C.header,
          ),
        ),
        dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
      ),
      child: child!,
    );
  }

  String _fmt(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final m = months[dt.month - 1];
    final d = dt.day.toString().padLeft(2, '0');
    final y = dt.year;
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$m $d, $y, $hh:$mm';
  }

  String _fmtDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final m = months[dt.month - 1];
    final d = dt.day.toString().padLeft(2, '0');
    final y = dt.year;
    return '$m $d, $y';
  }

  String _serviceDisplay(_ServiceOption opt) {
    final when = opt.date != null ? _fmtDate(opt.date!) : '—';
    return '${opt.type} — $when';
  }

  InputDecoration _input(String? hint, {Widget? suffix}) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: _C.hint),
    filled: true,
    fillColor: _C.fieldFill,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _C.fieldBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _C.accent),
    ),
    suffixIcon: suffix,
  );

  String _channelLabel(String? v) {
    switch (v) {
      case 'call':
        return 'Call';
      case 'sms':
        return 'SMS';
      case 'whatsapp':
        return 'WhatsApp';
      case 'email':
        return 'Email';
      case 'inperson':
        return 'In-Person';
      default:
        return '';
    }
  }

  Widget _channelTile({
    required String label,
    required String value,
    required Widget icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ListTile(
      dense: true,
      leading: icon,
      title: Text(label),
      trailing: selected ? const Icon(Icons.check, color: _C.accent) : null,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = GoogleFonts.urbanistTextTheme(Theme.of(context).textTheme);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return DraggableScrollableSheet(
      initialChildSize: 0.58,
      minChildSize: 0.58,
      maxChildSize: 0.58,
      expand: false,
      builder: (context, controller) {
        return AnimatedPadding(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Container(
            decoration: const BoxDecoration(
              color: _C.bg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              boxShadow: [
                BoxShadow(
                  color: _C.shadow,
                  blurRadius: 12,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'New Interaction',
                        style: t.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: _C.header,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: _C.divider),

                /// Content
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      controller: controller,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      children: [
                        _LabeledBox(
                          label: 'Staff Name',
                          child: TextFormField(
                            controller: _staffCtrl,
                            textInputAction: TextInputAction.next,
                            decoration: _input('Enter your name'),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                          ),
                        ),

                        _LabeledBox(
                          label: 'Date & Time',
                          child: InkWell(
                            onTap: _pickDateTime,
                            child: InputDecorator(
                              isEmpty: false,
                              decoration: _input(
                                null,
                                suffix: const Icon(
                                  Icons.calendar_today_rounded,
                                  color: Colors.black45,
                                  size: 20,
                                ),
                              ),
                              child: Text(
                                _fmt(_picked),
                                style: t.bodyMedium?.copyWith(
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ),
                        ),

                        ///Service Type
                        FormField<_ServiceOption>(
                          validator: (_) =>
                              _selectedService == null ? 'Required' : null,
                          builder: (state) {
                            final empty = _selectedService == null;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _LabeledBox(
                                  label: 'Type of Service',
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _showServiceMenu = !_showServiceMenu;
                                        _showChannelMenu = false;
                                      });
                                    },
                                    child: InputDecorator(
                                      isEmpty: empty,
                                      decoration: _input(
                                        'Select service type',
                                        suffix: Icon(
                                          _showServiceMenu
                                              ? Icons.expand_less
                                              : Icons.expand_more,
                                          color: Colors.black45,
                                        ),
                                      ),
                                      child: empty
                                          ? const SizedBox.shrink()
                                          : Text(
                                              _serviceDisplay(
                                                _selectedService!,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                    ),
                                  ),
                                ),

                                if (_showServiceMenu)
                                  _InlineMenuCard(
                                    child: _loadingTypes
                                        ? const Padding(
                                            padding: EdgeInsets.all(16.0),
                                            child: Center(
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                          )
                                        : (_serviceOptions.isEmpty)
                                        ? Padding(
                                            padding: const EdgeInsets.all(16),
                                            child: Text(
                                              'No services found for this customer',
                                              style: t.bodyMedium?.copyWith(
                                                color: _C.hint,
                                              ),
                                            ),
                                          )
                                        : ListView.separated(
                                            shrinkWrap: true,
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            itemCount: _serviceOptions.length,
                                            separatorBuilder: (_, __) =>
                                                const Divider(height: 1),
                                            itemBuilder: (_, i) {
                                              final opt = _serviceOptions[i];
                                              final selected =
                                                  _selectedService?.type ==
                                                      opt.type &&
                                                  _selectedService?.date ==
                                                      opt.date;
                                              return ListTile(
                                                dense: true,
                                                title: Text(opt.type),
                                                subtitle: Text(
                                                  opt.date != null
                                                      ? _fmtDate(opt.date!)
                                                      : '—',
                                                  style: const TextStyle(
                                                    color: _C.hint,
                                                  ),
                                                ),
                                                trailing: selected
                                                    ? const Icon(
                                                        Icons.check,
                                                        color: _C.accent,
                                                      )
                                                    : null,
                                                onTap: () {
                                                  setState(() {
                                                    _selectedService = opt;
                                                    _showServiceMenu = false;
                                                  });
                                                  state.didChange(opt);
                                                },
                                              );
                                            },
                                          ),
                                  ),
                                if (state.hasError)
                                  const Padding(
                                    padding: EdgeInsets.only(
                                      left: 8,
                                      bottom: 8,
                                    ),
                                    child: Text(
                                      'Required',
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),

                        ///Communication Method
                        FormField<String>(
                          validator: (_) =>
                              _channel == null ? 'Required' : null,
                          builder: (state) {
                            final empty = _channel == null || _channel!.isEmpty;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _LabeledBox(
                                  label: 'Communication Method',
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _showChannelMenu = !_showChannelMenu;
                                        _showServiceMenu = false;
                                      });
                                    },
                                    child: InputDecorator(
                                      isEmpty: empty,
                                      decoration: _input(
                                        'Select communication method',
                                        suffix: Icon(
                                          _showChannelMenu
                                              ? Icons.expand_less
                                              : Icons.expand_more,
                                          color: Colors.black45,
                                        ),
                                      ),
                                      child: Text(
                                        empty ? '' : _channelLabel(_channel),
                                      ),
                                    ),
                                  ),
                                ),

                                if (_showChannelMenu)
                                  _InlineMenuCard(
                                    child: Column(
                                      children: [
                                        _channelTile(
                                          label: 'Call',
                                          value: 'call',
                                          icon: const Icon(
                                            Icons.phone,
                                            color: Colors.black54,
                                          ),
                                          selected: _channel == 'call',
                                          onTap: () {
                                            setState(() {
                                              _channel = 'call';
                                              _showChannelMenu = false;
                                            });
                                            state.didChange('call');
                                          },
                                        ),
                                        const Divider(height: 1),
                                        _channelTile(
                                          label: 'SMS',
                                          value: 'sms',
                                          icon: const Icon(
                                            Icons.sms,
                                            color: Colors.black54,
                                          ),
                                          selected: _channel == 'sms',
                                          onTap: () {
                                            setState(() {
                                              _channel = 'sms';
                                              _showChannelMenu = false;
                                            });
                                            state.didChange('sms');
                                          },
                                        ),
                                        const Divider(height: 1),
                                        _channelTile(
                                          label: 'WhatsApp',
                                          value: 'whatsapp',
                                          icon: const Icon(
                                            Icons.chat_bubble,
                                            color: Color(0xFF25D366),
                                          ),
                                          selected: _channel == 'whatsapp',
                                          onTap: () {
                                            setState(() {
                                              _channel = 'whatsapp';
                                              _showChannelMenu = false;
                                            });
                                            state.didChange('whatsapp');
                                          },
                                        ),
                                        const Divider(height: 1),
                                        _channelTile(
                                          label: 'Email',
                                          value: 'email',
                                          icon: const Icon(
                                            Icons.email,
                                            color: Colors.black54,
                                          ),
                                          selected: _channel == 'email',
                                          onTap: () {
                                            setState(() {
                                              _channel = 'email';
                                              _showChannelMenu = false;
                                            });
                                            state.didChange('email');
                                          },
                                        ),
                                        const Divider(height: 1),
                                        _channelTile(
                                          label: 'In-Person',
                                          value: 'inperson',
                                          icon: const Icon(
                                            Icons.person,
                                            color: Colors.black54,
                                          ),
                                          selected: _channel == 'inperson',
                                          onTap: () {
                                            setState(() {
                                              _channel = 'inperson';
                                              _showChannelMenu = false;
                                            });
                                            state.didChange('inperson');
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                if (state.hasError)
                                  const Padding(
                                    padding: EdgeInsets.only(
                                      left: 8,
                                      bottom: 8,
                                    ),
                                    child: Text(
                                      'Required',
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),

                        _LabeledBox(
                          label: 'Summary / Description',
                          child: TextFormField(
                            controller: _notesCtrl,
                            minLines: 6,
                            maxLines: 12,
                            decoration: _input(
                              'Write a summary of this interaction...',
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  backgroundColor: _C.accent,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text('Cancel'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _save,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _C.danger,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text('Save'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LabeledBox extends StatelessWidget {
  const _LabeledBox({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = GoogleFonts.urbanistTextTheme(Theme.of(context).textTheme);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 6),
            child: Text(
              label,
              style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: _C.card,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(
                  color: _C.shadow,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            padding: const EdgeInsets.all(8),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _InlineMenuCard extends StatelessWidget {
  const _InlineMenuCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 8, right: 8, bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: _C.shadow, blurRadius: 8, offset: Offset(0, 2)),
        ],
        border: Border.all(color: _C.fieldBorder),
      ),
      child: child,
    );
  }
}
