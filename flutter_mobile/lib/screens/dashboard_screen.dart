import 'dart:async';
import 'package:flutter/material.dart';

import '../api/client.dart';
import '../api/dashboard_api.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import '../widgets/widgets.dart';

String _pct(double? value) =>
    value == null ? '—' : '${(value * 100).round()}%';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Summary? _data;
  bool _loading = true;
  bool _refetching = false;
  String _error = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    // The mobile brief said poll every 15 seconds.
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => _load());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    if (_data != null) setState(() => _refetching = true);
    try {
      final summary = await getSummary();
      if (!mounted) return;
      setState(() {
        _data = summary;
        _error = '';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = apiError(e));
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _refetching = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Loading();
    final data = _data;

    return Container(
      color: AppColors.bg,
      child: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(Spacing.md),
          children: [
            if (_error.isNotEmpty) ErrorNote(message: _error),
            Row(
              children: [
                StatCard(
                    label: 'فعاليات',
                    value: '${data?.totals.events ?? 0}'),
                StatCard(
                    label: 'تذاكر',
                    value: '${data?.totals.tickets ?? 0}'),
                StatCard(
                    label: 'تقييمات',
                    value: '${data?.totals.reviews ?? 0}'),
              ],
            ),
            Row(
              children: [
                StatCard(
                  label: 'متوسط التقييم',
                  value: data?.overallAverageRating?.toStringAsFixed(2) ?? '—',
                ),
                StatCard(
                    label: 'نسبة الاستجابة',
                    value: _pct(data?.responseRate)),
                StatCard(
                  label: 'نسبة التوصية',
                  value: data?.recommendRate == null
                      ? '—'
                      : '${data!.recommendRate}%',
                ),
              ],
            ),
            const SizedBox(height: Spacing.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _CardTitle('توزيع النجوم'),
                  StarBars(distribution: data?.starDistribution ?? {}),
                ],
              ),
            ),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _CardTitle('الفعاليات'),
                  ...?data?.events.map((ev) => _EventRow(ev)),
                  if (data != null && data.events.isEmpty)
                    const Text('لا توجد فعاليات بعد.',
                        style: TextStyle(
                            color: AppColors.muted, fontSize: 12)),
                ],
              ),
            ),
            if (_refetching)
              const Padding(
                padding: EdgeInsets.only(top: Spacing.sm),
                child: Text('يتم التحديث…',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted)),
              ),
          ],
        ),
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

class _EventRow extends StatelessWidget {
  final PerEventStat ev;
  const _EventRow(this.ev);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ev.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, color: AppColors.text)),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    '${ev.hallName ?? '—'} · ${ev.reviewsCount}/${ev.ticketsCount} تقييم',
                    style: const TextStyle(
                        color: AppColors.muted, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          Text(
            ev.averageRating != null ? '★ ${ev.averageRating}' : '—',
            style: const TextStyle(
                color: AppColors.star, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
