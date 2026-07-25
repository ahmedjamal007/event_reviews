import {useQuery} from '@tanstack/react-query';
import React from 'react';
import {ScrollView, StyleSheet, Text, View} from 'react-native';

import {apiError} from '../api/client';
import {getSummary} from '../api/dashboard';
import {Card, ErrorNote, Loading} from '../components/ui';
import {StarBars, StatCard} from '../components/widgets';
import {colors, spacing} from '../theme';

function pct(value: number | null): string {
  return value == null ? '—' : `${Math.round(value * 100)}%`;
}

export default function DashboardScreen() {
  // The mobile brief said poll every 15 seconds — React Query does that for us.
  const {data, isLoading, error, refetch, isRefetching} = useQuery({
    queryKey: ['summary'],
    queryFn: getSummary,
    refetchInterval: 15000,
  });

  if (isLoading) {
    return <Loading />;
  }

  return (
    <ScrollView
      style={{backgroundColor: colors.bg}}
      contentContainerStyle={{padding: spacing.md}}
      onScrollEndDrag={() => refetch()}>
      {error ? <ErrorNote message={apiError(error)} /> : null}

      <View style={styles.row}>
        <StatCard label="فعاليات" value={String(data?.totals.events ?? 0)} />
        <StatCard label="تذاكر" value={String(data?.totals.tickets ?? 0)} />
        <StatCard label="تقييمات" value={String(data?.totals.reviews ?? 0)} />
      </View>

      <View style={styles.row}>
        <StatCard
          label="متوسط التقييم"
          value={data?.overall_average_rating?.toFixed(2) ?? '—'}
        />
        <StatCard label="نسبة الاستجابة" value={pct(data?.response_rate ?? null)} />
        <StatCard
          label="نسبة التوصية"
          value={data?.recommend_rate == null ? '—' : `${data.recommend_rate}%`}
        />
      </View>

      <Card>
        <Text style={styles.cardTitle}>توزيع النجوم</Text>
        <StarBars distribution={data?.star_distribution ?? {}} />
      </Card>

      <Card>
        <Text style={styles.cardTitle}>الفعاليات</Text>
        {data?.events.map(ev => (
          <View key={ev.id} style={styles.eventRow}>
            <View style={{flex: 1}}>
              <Text style={styles.eventName}>{ev.name}</Text>
              <Text style={styles.eventMeta}>
                {ev.hall_name ?? '—'} · {ev.reviews_count}/{ev.tickets_count} تقييم
              </Text>
            </View>
            <Text style={styles.eventRating}>
              {ev.average_rating != null ? `★ ${ev.average_rating}` : '—'}
            </Text>
          </View>
        ))}
        {data && data.events.length === 0 ? (
          <Text style={styles.eventMeta}>لا توجد فعاليات بعد.</Text>
        ) : null}
      </Card>

      {isRefetching ? (
        <Text style={styles.refreshing}>يتم التحديث…</Text>
      ) : null}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  row: {flexDirection: 'row'},
  cardTitle: {fontWeight: '800', color: colors.text, marginBottom: spacing.sm},
  eventRow: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingVertical: spacing.sm,
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: colors.border,
  },
  eventName: {fontWeight: '600', color: colors.text},
  eventMeta: {color: colors.muted, fontSize: 12, marginTop: 2},
  eventRating: {color: colors.star, fontWeight: '700'},
  refreshing: {textAlign: 'center', color: colors.muted, marginTop: spacing.sm},
});
