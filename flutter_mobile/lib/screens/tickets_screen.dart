import 'package:flutter/material.dart';

import '../api/client.dart';
import '../api/tickets_api.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/ui.dart';

class TicketsScreen extends StatefulWidget {
  final int eventId;
  final String eventName;
  const TicketsScreen({
    super.key,
    required this.eventId,
    required this.eventName,
  });

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  final _number = TextEditingController();
  final _holder = TextEditingController();
  final _rangeStart = TextEditingController();
  final _rangeEnd = TextEditingController();

  List<Ticket>? _tickets;
  bool _loading = true;
  bool _addingOne = false;
  bool _addingRange = false;
  String _error = '';
  String _notice = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _number.dispose();
    _holder.dispose();
    _rangeStart.dispose();
    _rangeEnd.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final tickets = await listTickets(widget.eventId);
      if (mounted) setState(() => _tickets = tickets);
    } catch (e) {
      if (mounted) setState(() => _error = apiError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addOne() async {
    setState(() => _addingOne = true);
    try {
      await createTicket(
        event: widget.eventId,
        ticketNumber: _number.text.trim(),
        holderName: _holder.text.trim(),
      );
      _number.clear();
      _holder.clear();
      setState(() => _error = '');
      await _load();
    } catch (e) {
      setState(() => _error = apiError(e));
    } finally {
      if (mounted) setState(() => _addingOne = false);
    }
  }

  Future<void> _addRange() async {
    setState(() => _addingRange = true);
    try {
      final res = await bulkTickets(
        event: widget.eventId,
        start: int.tryParse(_rangeStart.text) ?? 0,
        end: int.tryParse(_rangeEnd.text) ?? 0,
      );
      setState(() {
        _notice =
            'تم إنشاء ${res.createdCount} تذكرة (${res.skippedExisting} موجودة مسبقاً).';
        _error = '';
      });
      _rangeStart.clear();
      _rangeEnd.clear();
      await _load();
    } catch (e) {
      setState(() => _error = apiError(e));
    } finally {
      if (mounted) setState(() => _addingRange = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('التذاكر')),
      backgroundColor: AppColors.bg,
      body: _loading
          ? const Loading()
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(Spacing.md),
                children: [
                  Text(widget.eventName,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandDark)),
                  const SizedBox(height: Spacing.sm),
                  ErrorNote(message: _error),
                  if (_notice.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Spacing.sm),
                      child: Text(_notice,
                          style: const TextStyle(color: AppColors.brand)),
                    ),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _CardTitle('إضافة تذكرة'),
                        AppField(label: 'رقم التذكرة', controller: _number),
                        AppField(
                            label: 'اسم الضيف (اختياري)', controller: _holder),
                        AppButton(
                            title: 'إضافة',
                            onPressed: _addOne,
                            loading: _addingOne),
                      ],
                    ),
                  ),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _CardTitle('إنشاء مجموعة تذاكر'),
                        AppField(
                          label: 'من رقم',
                          controller: _rangeStart,
                          keyboardType: TextInputType.number,
                        ),
                        AppField(
                          label: 'إلى رقم',
                          controller: _rangeEnd,
                          keyboardType: TextInputType.number,
                        ),
                        AppButton(
                            title: 'إنشاء المجموعة',
                            onPressed: _addRange,
                            loading: _addingRange),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: Spacing.sm),
                    child: Text('التذاكر (${_tickets?.length ?? 0})',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.muted)),
                  ),
                  ...?_tickets?.map(_ticketRow),
                ],
              ),
            ),
    );
  }

  Widget _ticketRow(Ticket item) {
    return Container(
      margin: const EdgeInsets.only(bottom: Spacing.sm),
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(item.ticketNumber,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, color: AppColors.text)),
          ),
          Expanded(
            child: Text(
              item.holderName.isEmpty ? '—' : item.holderName,
              style: const TextStyle(color: AppColors.muted),
            ),
          ),
          Text(
            item.isReviewed ? 'تم التقييم' : 'بانتظار',
            style: TextStyle(
              color: item.isReviewed
                  ? const Color(0xFF166534)
                  : AppColors.muted,
              fontWeight: item.isReviewed ? FontWeight.w600 : FontWeight.normal,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  final String text;
  const _CardTitle(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: Spacing.sm),
        child: Text(text,
            style: const TextStyle(
                fontWeight: FontWeight.w800, color: AppColors.text)),
      );
}
