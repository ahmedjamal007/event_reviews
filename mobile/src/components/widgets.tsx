/**
 * Dashboard / form widgets: stat cards, the star-distribution bars, and a
 * simple chip selector used for the event-type and hall pickers.
 */
import React from 'react';
import {StyleSheet, Text, TouchableOpacity, View} from 'react-native';

import {colors, radius, spacing} from '../theme';

export function StatCard({label, value}: {label: string; value: string}) {
  return (
    <View style={styles.stat}>
      <Text style={styles.statValue}>{value}</Text>
      <Text style={styles.statLabel}>{label}</Text>
    </View>
  );
}

export function StarBars({
  distribution,
}: {
  distribution: Record<string, number>;
}) {
  const max = Math.max(1, ...Object.values(distribution));
  return (
    <View>
      {['5', '4', '3', '2', '1'].map(star => {
        const count = distribution[star] ?? 0;
        return (
          <View key={star} style={styles.barRow}>
            <Text style={styles.barLabel}>{star} ★</Text>
            <View style={styles.barTrack}>
              <View
                style={[
                  styles.barFill,
                  {width: `${(count / max) * 100}%`},
                ]}
              />
            </View>
            <Text style={styles.barCount}>{count}</Text>
          </View>
        );
      })}
    </View>
  );
}

export function Chips<T extends string | number>({
  options,
  value,
  onChange,
}: {
  options: {label: string; value: T}[];
  value: T | null;
  onChange: (v: T) => void;
}) {
  return (
    <View style={styles.chips}>
      {options.map(opt => {
        const active = opt.value === value;
        return (
          <TouchableOpacity
            key={String(opt.value)}
            onPress={() => onChange(opt.value)}
            style={[styles.chip, active && styles.chipActive]}>
            <Text style={[styles.chipText, active && styles.chipTextActive]}>
              {opt.label}
            </Text>
          </TouchableOpacity>
        );
      })}
    </View>
  );
}

export function Badge({open}: {open: boolean}) {
  return (
    <View
      style={[
        styles.badge,
        {backgroundColor: open ? '#dcfce7' : '#f3f4f6'},
      ]}>
      <Text
        style={{
          color: open ? '#166534' : colors.muted,
          fontSize: 12,
          fontWeight: '600',
        }}>
        {open ? 'التقييم مفتوح' : 'مغلق'}
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  stat: {
    flex: 1,
    backgroundColor: colors.card,
    borderRadius: radius.lg,
    padding: spacing.md,
    margin: spacing.xs,
    alignItems: 'center',
  },
  statValue: {fontSize: 22, fontWeight: '800', color: colors.brand},
  statLabel: {fontSize: 12, color: colors.muted, marginTop: 2},
  barRow: {flexDirection: 'row', alignItems: 'center', marginVertical: 3},
  barLabel: {width: 34, color: colors.muted},
  barTrack: {
    flex: 1,
    height: 12,
    backgroundColor: '#f1f5f9',
    borderRadius: radius.full,
    overflow: 'hidden',
    marginHorizontal: spacing.sm,
  },
  barFill: {height: 12, backgroundColor: colors.star, borderRadius: radius.full},
  barCount: {width: 30, textAlign: 'left', color: colors.muted},
  chips: {flexDirection: 'row', flexWrap: 'wrap', gap: 8},
  chip: {
    borderWidth: 1,
    borderColor: colors.border,
    borderRadius: radius.full,
    paddingHorizontal: 14,
    paddingVertical: 8,
    marginBottom: 8,
  },
  chipActive: {backgroundColor: colors.brand, borderColor: colors.brand},
  chipText: {color: colors.text},
  chipTextActive: {color: colors.white, fontWeight: '700'},
  badge: {
    borderRadius: radius.full,
    paddingHorizontal: 10,
    paddingVertical: 3,
    alignSelf: 'flex-start',
  },
});
