import 'package:flutter/material.dart';

import '../api/client.dart';
import '../api/events_api.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import '../widgets/widgets.dart';
import 'event_form_screen.dart';
import 'tickets_screen.dart';

class EventsListScreen extends StatefulWidget {
  const EventsListScreen({super.key});
  @override
  State<EventsListScreen> createState() => _EventsListScreenState();
}

class _EventsListScreenState extends State<EventsListScreen> {
  List<EventItem>? _data;
  bool _loading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final events = await listEvents();
      if (!mounted) return;
      setState(() {
        _data = events;
        _error = '';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = apiError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm([EventItem? event]) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => EventFormScreen(event: event),
    ));
    _load();
  }

  void _openTickets(EventItem item) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => TicketsScreen(eventId: item.id, eventName: item.name),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الفعاليات')),
      backgroundColor: AppColors.bg,
      body: _loading
          ? const Loading()
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(Spacing.md)
                      .copyWith(bottom: 0),
                  child: SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      title: '＋ فعالية جديدة',
                      onPressed: () => _openForm(),
                    ),
                  ),
                ),
                if (_error.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: Spacing.md, vertical: Spacing.sm),
                    child: ErrorNote(message: _error),
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _load,
                    child: (_data == null || _data!.isEmpty)
                        ? ListView(
                            children: const [
                              Padding(
                                padding: EdgeInsets.only(top: Spacing.xl),
                                child: Text('لا توجد فعاليات. أضف واحدة.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: AppColors.muted)),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(Spacing.md),
                            itemCount: _data!.length,
                            itemBuilder: (_, i) => _eventCard(_data![i]),
                          ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _eventCard(EventItem item) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(item.name,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text)),
              ),
              ReviewBadge(open: item.reviewsOpen),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${item.eventTypeLabel} · ${item.hallName} (${item.hallCapacity})',
              style: const TextStyle(color: AppColors.muted),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${item.eventDate} · ${item.ticketsCount} تذكرة',
              style: const TextStyle(color: AppColors.muted),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: Spacing.md),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _openTickets(item),
                  child: const Text('التذاكر',
                      style: TextStyle(
                          color: AppColors.brand,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: Spacing.lg),
                GestureDetector(
                  onTap: () => _openForm(item),
                  child: const Text('تعديل',
                      style: TextStyle(
                          color: AppColors.brand,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
