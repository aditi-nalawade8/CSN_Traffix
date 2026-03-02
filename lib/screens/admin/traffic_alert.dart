// admin_traffic_alerts.dart
// --- Imports ---
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// --- Colors ---
const kBackground = Color(0xFFEEEEEE);
const kPrimary = Color(0xFF171476);
const kTextPrimary = Color(0xFF060606);
const kTextSecondary = Color(0xFF555555);
const kCardBackground = Color(0xFFFFFFFF);

// --- Model ---
class TrafficAlert {
  final String id;
  final String title;
  final String location;
  final String description;
  final DateTime alertDate; // date portion
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final DateTime createdAt;

  TrafficAlert({
    required this.id,
    required this.title,
    required this.location,
    required this.description,
    required this.alertDate,
    required this.startTime,
    required this.endTime,
    required this.createdAt,
  });

  String get dayName => DateFormat('EEEE').format(alertDate);

  String get timingString {
    final fmt = (TimeOfDay t) {
      final dt = DateTime(
        alertDate.year,
        alertDate.month,
        alertDate.day,
        t.hour,
        t.minute,
      );
      return DateFormat.jm().format(dt);
    };
    return '${fmt(startTime)} - ${fmt(endTime)}';
  }

  factory TrafficAlert.fromMap(Map<String, dynamic> map) {
    DateTime alertDate = DateTime.parse(map['alert_date']);
    TimeOfDay parseTime(String v) {
      final parts = v.split(':').map((s) => int.parse(s)).toList();
      return TimeOfDay(hour: parts[0], minute: parts[1]);
    }

    return TrafficAlert(
      id: map['id'],
      title: map['title'] ?? '',
      location: map['location'] ?? '',
      description: map['description'] ?? '',
      alertDate: alertDate,
      startTime: parseTime(map['start_time']),
      endTime: parseTime(map['end_time']),
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}

// --- Providers ---
final trafficServiceProvider = Provider((ref) => TrafficAlertService());

final myTrafficListProvider = FutureProvider<List<TrafficAlert>>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];
  final response = await Supabase.instance.client
      .from('traffic_alerts')
      .select('*')
      .eq('admin_id', user.id)
      .order('alert_date', ascending: false)
      .order('start_time', ascending: true);

  final list = (response as List).map((e) => TrafficAlert.fromMap(e)).toList();
  return list;
});

// --- Service ---
class TrafficAlertService {
  final _supabase = Supabase.instance.client;

  Future<void> createAlert({
    required String title,
    required String location,
    required String description,
    required DateTime alertDate,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Not logged in');

    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    String tToString(TimeOfDay t) => '${two(t.hour)}:${two(t.minute)}';

    // ✅ Remove 'id' field completely
    await _supabase.from('traffic_alerts').insert({
      'admin_id': user.id,
      'title': title,
      'location': location,
      'description': description,
      'alert_date': alertDate.toIso8601String(),
      'start_time': tToString(startTime),
      'end_time': tToString(endTime),
      'created_at': now.toIso8601String(),
    });
  }

  Future<void> updateAlert({
    required String id,
    required String title,
    required String location,
    required String description,
    required DateTime alertDate,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
  }) async {
    String two(int v) => v.toString().padLeft(2, '0');
    String tToString(TimeOfDay t) => '${two(t.hour)}:${two(t.minute)}';

    await _supabase
        .from('traffic_alerts')
        .update({
          'title': title,
          'location': location,
          'description': description,
          'alert_date': alertDate.toIso8601String(),
          'start_time': tToString(startTime),
          'end_time': tToString(endTime),
        })
        .eq('id', id);
  }

  Future<void> deleteAlert(String id) async {
    await _supabase.from('traffic_alerts').delete().eq('id', id);
  }
}

// --- Screen ---
class AdminTrafficAlertScreen extends ConsumerStatefulWidget {
  const AdminTrafficAlertScreen({super.key});
  @override
  ConsumerState<AdminTrafficAlertScreen> createState() =>
      _AdminTrafficAlertScreenState();
}

class _AdminTrafficAlertScreenState
    extends ConsumerState<AdminTrafficAlertScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _location = '';
  String _description = '';
  DateTime? _selectedDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  int _selectedTab = 0;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _startTime = picked);
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _endTime ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _endTime = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null || _startTime == null || _endTime == null) {
      _showSnack('Please pick date and timing', Colors.red);
      return;
    }

    _formKey.currentState!.save();

    try {
      await ref
          .read(trafficServiceProvider)
          .createAlert(
            title: _title.trim(),
            location: _location.trim(),
            description: _description.trim(),
            alertDate: _selectedDate!,
            startTime: _startTime!,
            endTime: _endTime!,
          );

      _showSnack('✅ Traffic Alert Added', Colors.green);
      ref.invalidate(myTrafficListProvider);

      setState(() {
        _title = '';
        _location = '';
        _description = '';
        _selectedDate = null;
        _startTime = null;
        _endTime = null;
        _formKey.currentState?.reset();
      });
    } catch (e) {
      _showSnack('❌ Error: $e', Colors.red);
    }
  }

  void _editAlert(TrafficAlert a) {
    showDialog(
      context: context,
      builder: (ctx) => EditTrafficDialog(alert: a),
    ).then((_) => ref.invalidate(myTrafficListProvider));
  }

  void _deleteAlert(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Traffic Alert'),
        content: const Text('Are you sure you want to delete this alert?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ref.read(trafficServiceProvider).deleteAlert(id);
      _showSnack('Alert Deleted', Colors.green);
      ref.invalidate(myTrafficListProvider);
    } catch (e) {
      _showSnack('❌ Error: $e', Colors.red);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FC),
      appBar: AppBar(
        backgroundColor: kPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.go('/admin/home'),
        ),
        title: const Text(
          'Manage Traffic Alerts',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          _tabBar(),
          Expanded(
            child: FadeTransition(
              opacity: _controller,
              child: _selectedTab == 0
                  ? _AddTrafficTab(
                      formKey: _formKey,
                      onSubmit: _submit,
                      selectedDate: _selectedDate,
                      startTime: _startTime,
                      endTime: _endTime,
                      onPickDate: _pickDate,
                      onPickStart: _pickStartTime,
                      onPickEnd: _pickEndTime,
                      onSavedTitle: (v) => _title = v,
                      onSavedLocation: (v) => _location = v,
                      onSavedDesc: (v) => _description = v,
                    )
                  : _MyTrafficTab(onDelete: _deleteAlert, onEdit: _editAlert),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: kCardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [_tabButton("Add Alert", 0), _tabButton("My Alerts", 1)],
      ),
    );
  }

  Widget _tabButton(String label, int index) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTab = index),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? kPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : kTextPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --- Add Traffic Tab ---
class _AddTrafficTab extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final VoidCallback onSubmit;
  final DateTime? selectedDate;
  final TimeOfDay? startTime;
  final TimeOfDay? endTime;
  final VoidCallback onPickDate;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final ValueChanged<String> onSavedTitle;
  final ValueChanged<String> onSavedLocation;
  final ValueChanged<String> onSavedDesc;

  const _AddTrafficTab({
    required this.formKey,
    required this.onSubmit,
    required this.selectedDate,
    required this.startTime,
    required this.endTime,
    required this.onPickDate,
    required this.onPickStart,
    required this.onPickEnd,
    required this.onSavedTitle,
    required this.onSavedLocation,
    required this.onSavedDesc,
  });

  @override
  State<_AddTrafficTab> createState() => _AddTrafficTabState();
}

class _AddTrafficTabState extends State<_AddTrafficTab>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? d) =>
      d == null ? 'Pick date' : DateFormat('dd MMM yyyy').format(d);

  String _formatTime(TimeOfDay? t) {
    if (t == null) return 'Pick time';
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, t.hour, t.minute);
    return DateFormat.jm().format(dt);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: Card(
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: kCardBackground,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: widget.formKey,
                child: Column(
                  children: [
                    const Text(
                      'Create Traffic Alert',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: kTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        border: OutlineInputBorder(),
                      ),
                      onSaved: (v) => widget.onSavedTitle(v ?? ''),
                      validator: (v) =>
                          v!.trim().isEmpty ? 'Please enter a title' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Location (Area / Road)',
                        border: OutlineInputBorder(),
                      ),
                      onSaved: (v) => widget.onSavedLocation(v ?? ''),
                      validator: (v) =>
                          v!.trim().isEmpty ? 'Please enter location' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                      onSaved: (v) => widget.onSavedDesc(v ?? ''),
                      validator: (v) => v!.trim().isEmpty
                          ? 'Please enter a description'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: widget.onPickDate,
                            child: Text(_formatDate(widget.selectedDate)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: widget.onPickStart,
                            child: Text(_formatTime(widget.startTime)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: widget.onPickEnd,
                            child: Text(_formatTime(widget.endTime)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: widget.onSubmit,
                        icon: const Icon(Icons.send),
                        label: const Text('Post Alert'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --- My Alerts Tab ---
class _MyTrafficTab extends ConsumerWidget {
  final void Function(String id) onDelete;
  final void Function(TrafficAlert a) onEdit;

  const _MyTrafficTab({required this.onDelete, required this.onEdit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myTrafficListProvider);

    return async.when(
      data: (alerts) => alerts.isEmpty
          ? const Center(
              child: Text(
                'No traffic alerts posted yet',
                style: TextStyle(color: kTextSecondary),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: alerts.length,
              itemBuilder: (context, i) {
                final a = alerts[i];
                final formattedDate = DateFormat(
                  'dd MMM yyyy',
                ).format(a.alertDate);
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                a.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: kTextPrimary,
                                ),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  formattedDate,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: kTextSecondary,
                                  ),
                                ),
                                Text(
                                  a.dayName,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: kTextSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Location: ${a.location}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: kTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          a.description,
                          style: const TextStyle(
                            fontSize: 14,
                            color: kTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              a.timingString,
                              style: const TextStyle(
                                fontSize: 13,
                                color: kTextPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: kPrimary),
                                  onPressed: () => onEdit(a),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => onDelete(a.id),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      loading: () =>
          const Center(child: CircularProgressIndicator(color: kPrimary)),
      error: (e, _) => Center(
        child: Text("Error: $e", style: const TextStyle(color: Colors.red)),
      ),
    );
  }
}

// --- Edit Traffic Dialog ---
class EditTrafficDialog extends StatefulWidget {
  final TrafficAlert alert;

  const EditTrafficDialog({super.key, required this.alert});

  @override
  State<EditTrafficDialog> createState() => _EditTrafficDialogState();
}

class _EditTrafficDialogState extends State<EditTrafficDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late String _location;
  late String _desc;
  late DateTime _date;
  late TimeOfDay _start;
  late TimeOfDay _end;

  @override
  void initState() {
    super.initState();
    _title = widget.alert.title;
    _location = widget.alert.location;
    _desc = widget.alert.description;
    _date = widget.alert.alertDate;
    _start = widget.alert.startTime;
    _end = widget.alert.endTime;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickStart() async {
    final picked = await showTimePicker(context: context, initialTime: _start);
    if (picked != null) setState(() => _start = picked);
  }

  Future<void> _pickEnd() async {
    final picked = await showTimePicker(context: context, initialTime: _end);
    if (picked != null) setState(() => _end = picked);
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final service = TrafficAlertService();
    await service.updateAlert(
      id: widget.alert.id,
      title: _title.trim(),
      location: _location.trim(),
      description: _desc.trim(),
      alertDate: _date,
      startTime: _start,
      endTime: _end,
    );

    Navigator.pop(context);
  }

  String _fmtDate(DateTime d) => DateFormat('dd MMM yyyy').format(d);
  String _fmtTime(TimeOfDay t) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, t.hour, t.minute);
    return DateFormat.jm().format(dt);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Traffic Alert'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: _title,
                decoration: const InputDecoration(labelText: 'Title'),
                onSaved: (v) => _title = v ?? '',
                validator: (v) => v!.isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _location,
                decoration: const InputDecoration(labelText: 'Location'),
                onSaved: (v) => _location = v ?? '',
                validator: (v) => v!.isEmpty ? 'Location is required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _desc,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Description'),
                onSaved: (v) => _desc = v ?? '',
                validator: (v) => v!.isEmpty ? 'Description is required' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _pickDate,
                      child: Text(_fmtDate(_date)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _pickStart,
                      child: Text(_fmtTime(_start)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _pickEnd,
                      child: Text(_fmtTime(_end)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          child: const Text('Cancel'),
          onPressed: () => Navigator.pop(context),
        ),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(backgroundColor: kPrimary),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
