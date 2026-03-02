// --- Imports ---
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

// --- Colors ---
const kBackground = Color(0xFFEEEEEE);
const kPrimary = Color(0xFF171476);
const kTextPrimary = Color(0xFF060606);
const kTextSecondary = Color(0xFF555555);
const kCardBackground = Color(0xFFFFFFFF);

// --- Model ---
class PublicNotice {
  final String id;
  final String title;
  final String description;
  final String? photoPath;
  final DateTime createdAt;

  PublicNotice({
    required this.id,
    required this.title,
    required this.description,
    this.photoPath,
    required this.createdAt,
  });

  factory PublicNotice.fromMap(Map<String, dynamic> map) {
    return PublicNotice(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      photoPath: map['photo_url'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Future<String?> getSignedUrl() async {
    if (photoPath == null) return null;
    return await Supabase.instance.client.storage
        .from('notice-photos')
        .createSignedUrl(photoPath!, 60 * 60);
  }
}

// --- Providers ---
final noticeCreateProvider = Provider((ref) => NoticeService());

final myNoticeListProvider = FutureProvider<List<PublicNotice>>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];
  final response = await Supabase.instance.client
      .from('public_notices')
      .select('*')
      .eq('admin_id', user.id)
      .order('created_at', ascending: false);

  return response.map((e) => PublicNotice.fromMap(e)).toList();
});

// --- Service ---
class NoticeService {
  final _supabase = Supabase.instance.client;

  /// CREATE NOTICE
  Future<void> createNotice({
    required String title,
    required String description,
    File? photoFile,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Not logged in');

    String? storagePath;

    if (photoFile != null) {
      final fileName = photoFile.path.split(Platform.pathSeparator).last;
      storagePath =
          'notices/${DateTime.now().millisecondsSinceEpoch}_$fileName';

      await _supabase.storage
          .from('notice-photos')
          .uploadBinary(storagePath, await photoFile.readAsBytes());
    }

    await _supabase.from('public_notices').insert({
      'admin_id': user.id,
      'title': title,
      'description': description,
      'photo_url': storagePath,
    });
  }

  /// UPDATE NOTICE
  Future<void> updateNotice({
    required String id,
    required String title,
    required String description,
    File? newFile,
    String? oldPath,
  }) async {
    String? newPath = oldPath;

    // if new file selected
    if (newFile != null) {
      // delete old
      if (oldPath != null) {
        try {
          await _supabase.storage.from('notice-photos').remove([oldPath]);
        } catch (_) {}
      }

      final fileName = newFile.path.split(Platform.pathSeparator).last;
      newPath = 'notices/${DateTime.now().millisecondsSinceEpoch}_$fileName';

      await _supabase.storage
          .from('notice-photos')
          .uploadBinary(newPath, await newFile.readAsBytes());
    }

    await _supabase
        .from('public_notices')
        .update({
          'title': title,
          'description': description,
          'photo_url': newPath,
        })
        .eq('id', id);
  }

  /// DELETE NOTICE
  Future<void> deleteNotice(String id) async {
    final data = await _supabase
        .from('public_notices')
        .select('photo_url')
        .eq('id', id)
        .maybeSingle();

    if (data != null && data['photo_url'] != null) {
      try {
        await _supabase.storage.from('notice-photos').remove([
          data['photo_url'],
        ]);
      } catch (_) {}
    }

    await _supabase.from('public_notices').delete().eq('id', id);
  }
}

// --- Screen ---
class AdminNoticeScreen extends ConsumerStatefulWidget {
  const AdminNoticeScreen({super.key});
  @override
  ConsumerState<AdminNoticeScreen> createState() => _AdminNoticeScreenState();
}

class _AdminNoticeScreenState extends ConsumerState<AdminNoticeScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _description = '';
  File? _selectedFile;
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

  void _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['png', 'jpg', 'jpeg', 'pdf'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    try {
      await ref
          .read(noticeCreateProvider)
          .createNotice(
            title: _title,
            description: _description,
            photoFile: _selectedFile,
          );

      _showSnack('✅ Public Notice Added', Colors.green);
      ref.invalidate(myNoticeListProvider);

      setState(() {
        _selectedFile = null;
        _formKey.currentState?.reset();
      });
    } catch (e) {
      _showSnack('❌ Error: $e', Colors.red);
    }
  }

  void _editNotice(PublicNotice n) {
    showDialog<bool>(
      context: context,
      builder: (ctx) => EditNoticeDialog(notice: n),
    ).then((updated) {
      if (updated == true) ref.invalidate(myNoticeListProvider);
    });
  }

  void _deleteNotice(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Notice'),
        content: const Text('Are you sure you want to delete this notice?'),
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
      await ref.read(noticeCreateProvider).deleteNotice(id);
      _showSnack(' Notice Deleted', Colors.green);
      ref.invalidate(myNoticeListProvider);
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
          'Manage Notices',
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
                  ? _AddNoticeTab(
                      formKey: _formKey,
                      onSubmit: _submit,
                      pickFile: _pickFile,
                      selectedFile: _selectedFile,
                      onSavedTitle: (v) => _title = v,
                      onSavedDesc: (v) => _description = v,
                    )
                  : _MyNoticesTab(onDelete: _deleteNotice, onEdit: _editNotice),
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
        children: [_tabButton("Add Notice", 0), _tabButton("My Notices", 1)],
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

// --- Add Notice Tab ---
class _AddNoticeTab extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final VoidCallback onSubmit;
  final VoidCallback pickFile;
  final File? selectedFile;
  final ValueChanged<String> onSavedTitle;
  final ValueChanged<String> onSavedDesc;

  const _AddNoticeTab({
    required this.formKey,
    required this.onSubmit,
    required this.pickFile,
    required this.selectedFile,
    required this.onSavedTitle,
    required this.onSavedDesc,
  });

  @override
  State<_AddNoticeTab> createState() => _AddNoticeTabState();
}

class _AddNoticeTabState extends State<_AddNoticeTab>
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

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 6,
            color: kCardBackground,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: widget.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Create Public Notice',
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
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 4,
                      onSaved: (v) => widget.onSavedDesc(v ?? ''),
                      validator: (v) => v!.trim().isEmpty
                          ? 'Please enter a description'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: widget.pickFile,
                      icon: const Icon(Icons.file_open, color: kPrimary),
                      label: const Text(
                        "Pick Image or PDF",
                        style: TextStyle(color: kPrimary),
                      ),
                    ),
                    if (widget.selectedFile != null)
                      Text(
                        "Selected: ${widget.selectedFile!.path.split('/').last}",
                        style: const TextStyle(color: Colors.green),
                      ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: widget.onSubmit,
                        icon: const Icon(Icons.send),
                        label: const Text('Post Notice'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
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
      ),
    );
  }
}

// --- My Notices Tab ---
class _MyNoticesTab extends ConsumerWidget {
  final void Function(String id) onDelete;
  final void Function(PublicNotice n) onEdit;

  const _MyNoticesTab({required this.onDelete, required this.onEdit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myNoticeListProvider);

    return async.when(
      data: (notices) => notices.isEmpty
          ? const Center(
              child: Text(
                'No notices posted yet',
                style: TextStyle(color: kTextSecondary),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notices.length,
              itemBuilder: (context, i) {
                final n = notices[i];
                final formattedDate = DateFormat(
                  'dd MMM yyyy',
                ).format(n.createdAt);

                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 500 + (i * 120)),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) => Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, (1 - value) * 20),
                      child: child,
                    ),
                  ),
                  child: Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  n.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: kTextPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                formattedDate,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: kTextSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            n.description,
                            style: const TextStyle(
                              fontSize: 14,
                              color: kTextSecondary,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (n.photoPath != null)
                                FutureBuilder<String?>(
                                  future: n.getSignedUrl(),
                                  builder: (context, snapshot) {
                                    if (!snapshot.hasData) {
                                      return const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: kPrimary,
                                        ),
                                      );
                                    }
                                    return IconButton(
                                      tooltip: 'View File',
                                      icon: const Icon(
                                        Icons.visibility,
                                        color: kPrimary,
                                      ),
                                      onPressed: () async {
                                        final uri = Uri.parse(snapshot.data!);
                                        if (await canLaunchUrl(uri)) {
                                          await launchUrl(uri);
                                        } else {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Could not open file',
                                              ),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                        }
                                      },
                                    );
                                  },
                                ),
                              IconButton(
                                tooltip: 'Edit',
                                icon: const Icon(Icons.edit, color: kPrimary),
                                onPressed: () => onEdit(n),
                              ),
                              IconButton(
                                tooltip: 'Delete',
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => onDelete(n.id),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      loading: () =>
          const Center(child: CircularProgressIndicator(color: kPrimary)),
      error: (e, _) => Center(
        child: Text('Error: $e', style: const TextStyle(color: Colors.red)),
      ),
    );
  }
}

// --- Edit Notice Dialog ---
class EditNoticeDialog extends StatefulWidget {
  final PublicNotice notice;

  const EditNoticeDialog({super.key, required this.notice});

  @override
  State<EditNoticeDialog> createState() => _EditNoticeDialogState();
}

class _EditNoticeDialogState extends State<EditNoticeDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late String _desc;
  File? _newFile;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _title = widget.notice.title;
    _desc = widget.notice.description;
  }

  void _pickNewFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['png', 'jpg', 'jpeg', 'pdf'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _newFile = File(result.files.single.path!);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _loading = true);

    try {
      final service = NoticeService();

      await service.updateNotice(
        id: widget.notice.id,
        title: _title,
        description: _desc,
        newFile: _newFile,
        oldPath: widget.notice.photoPath,
      );
    } catch (e) {
      // show error if needed
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      setState(() => _loading = false);
      return;
    }

    if (!mounted) return;
    Navigator.pop(context, true); // return true to indicate updated
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Notice'),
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
                initialValue: _desc,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Description'),
                onSaved: (v) => _desc = v ?? '',
                validator: (v) => v!.isEmpty ? 'Description is required' : null,
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _loading ? null : _pickNewFile,
                icon: const Icon(Icons.file_open),
                label: const Text('Replace File (Image/PDF)'),
              ),
              if (_newFile != null)
                Text(
                  "Selected: ${_newFile!.path.split('/').last}",
                  style: const TextStyle(color: Colors.green),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          child: const Text('Cancel'),
          onPressed: _loading ? null : () => Navigator.pop(context, false),
        ),
        ElevatedButton(
          onPressed: _loading ? null : _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimary,
            minimumSize: const Size(80, 40),
          ),
          child: _loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Text(
                  'Save',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
        ),
      ],
    );
  }
}
