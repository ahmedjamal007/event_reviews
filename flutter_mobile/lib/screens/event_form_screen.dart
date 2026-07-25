import 'package:flutter/material.dart';

import '../api/client.dart';
import '../api/events_api.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import '../widgets/widgets.dart';

const _eventTypes = [
  ChipOption('زواج', 'wedding'),
  ChipOption('مؤتمر', 'conference'),
  ChipOption('تخرّج', 'graduation'),
  ChipOption('ندوة', 'seminar'),
  ChipOption('حفل', 'concert'),
  ChipOption('معرض', 'exhibition'),
  ChipOption('أخرى', 'other'),
];

class EventFormScreen extends StatefulWidget {
  final EventItem? event; // null = create, non-null = edit
  const EventFormScreen({super.key, this.event});
  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  late final TextEditingController _name;
  late final TextEditingController _date;
  late String _eventType;
  int? _hall;
  late bool _reviewsOpen;
  String _error = '';
  bool _saving = false;

  List<Hall> _halls = [];

  EventItem? get _editing => widget.event;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: _editing?.name ?? '');
    _date = TextEditingController(text: _editing?.eventDate ?? '');
    _eventType = _editing?.eventType ?? 'wedding';
    _hall = _editing?.hall;
    _reviewsOpen = _editing?.reviewsOpen ?? true;
    _loadHalls();
  }

  @override
  void dispose() {
    _name.dispose();
    _date.dispose();
    super.dispose();
  }

  Future<void> _loadHalls() async {
    try {
      final halls = await listHalls();
      if (mounted) setState(() => _halls = halls);
    } catch (_) {
      // Non-fatal; the picker just stays empty.
    }
  }

  Future<void> _onSave() async {
    setState(() => _error = '');
    if (_name.text.trim().isEmpty || _hall == null || _date.text.trim().isEmpty) {
      setState(() => _error = 'الرجاء إدخال الاسم والقاعة والتاريخ.');
      return;
    }
    setState(() => _saving = true);
    final payload = EventInput(
      name: _name.text.trim(),
      eventType: _eventType,
      hall: _hall!,
      eventDate: _date.text.trim(),
      reviewsOpen: _reviewsOpen,
    );
    try {
      if (_editing != null) {
        await updateEvent(_editing!.id, payload);
      } else {
        await createEvent(payload);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => _error = apiError(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الفعالية'),
        content: const Text('هل أنت متأكد؟'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await deleteEvent(_editing!.id);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => _error = apiError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('فعالية')),
      backgroundColor: AppColors.bg,
      body: ListView(
        padding: const EdgeInsets.all(Spacing.lg),
        children: [
          ErrorNote(message: _error),
          AppField(label: 'اسم الفعالية', controller: _name),
          const _Label('نوع الفعالية'),
          Chips<String>(
            options: _eventTypes,
            value: _eventType,
            onChange: (v) => setState(() => _eventType = v),
          ),
          const Padding(
            padding: EdgeInsets.only(top: Spacing.md),
            child: _Label('القاعة'),
          ),
          Chips<int>(
            options: _halls
                .map((h) => ChipOption('${h.nameAr} (${h.capacity})', h.id))
                .toList(),
            value: _hall,
            onChange: (v) => setState(() => _hall = v),
          ),
          const SizedBox(height: Spacing.md),
          AppField(
            label: 'تاريخ الفعالية (YYYY-MM-DD)',
            controller: _date,
            placeholder: '2026-08-01',
            keyboardType: TextInputType.datetime,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const _Label('التقييم مفتوح'),
                Switch(
                  value: _reviewsOpen,
                  activeThumbColor: AppColors.brand,
                  onChanged: (v) => setState(() => _reviewsOpen = v),
                ),
              ],
            ),
          ),
          AppButton(
            title: _editing != null ? 'حفظ التعديلات' : 'إنشاء الفعالية',
            onPressed: _onSave,
            loading: _saving,
          ),
          if (_editing != null)
            Padding(
              padding: const EdgeInsets.only(top: Spacing.md),
              child: AppButton(
                title: 'حذف الفعالية',
                variant: ButtonVariant.danger,
                onPressed: _confirmDelete,
              ),
            ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: Spacing.xs),
        child: Text(text,
            style: const TextStyle(
                color: AppColors.muted, fontWeight: FontWeight.w600)),
      );
}
