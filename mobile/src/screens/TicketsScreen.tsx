import {NativeStackScreenProps} from '@react-navigation/native-stack';
import {useMutation, useQuery, useQueryClient} from '@tanstack/react-query';
import React, {useState} from 'react';
import {
  RefreshControl,
  ScrollView,
  StyleSheet,
  Text,
  View,
} from 'react-native';

import {apiError} from '../api/client';
import {bulkTickets, createTicket, listTickets} from '../api/tickets';
import {Button, Card, ErrorNote, Field, Loading} from '../components/ui';
import {colors, spacing} from '../theme';
import {EventsStackParamList} from '../navigation/types';

type Props = NativeStackScreenProps<EventsStackParamList, 'Tickets'>;

export default function TicketsScreen({route}: Props) {
  const {eventId, eventName} = route.params;
  const queryClient = useQueryClient();

  const [number, setNumber] = useState('');
  const [holder, setHolder] = useState('');
  const [rangeStart, setRangeStart] = useState('');
  const [rangeEnd, setRangeEnd] = useState('');
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');

  const tickets = useQuery({
    queryKey: ['tickets', eventId],
    queryFn: () => listTickets(eventId),
  });

  const refresh = () => {
    queryClient.invalidateQueries({queryKey: ['tickets', eventId]});
    queryClient.invalidateQueries({queryKey: ['events']});
    queryClient.invalidateQueries({queryKey: ['summary']});
  };

  const addOne = useMutation({
    mutationFn: () =>
      createTicket({
        event: eventId,
        ticket_number: number.trim(),
        holder_name: holder.trim(),
      }),
    onSuccess: () => {
      setNumber('');
      setHolder('');
      setError('');
      refresh();
    },
    onError: e => setError(apiError(e)),
  });

  const addRange = useMutation({
    mutationFn: () =>
      bulkTickets({event: eventId, start: Number(rangeStart), end: Number(rangeEnd)}),
    onSuccess: res => {
      setNotice(
        `تم إنشاء ${res.created_count} تذكرة (${res.skipped_existing} موجودة مسبقاً).`,
      );
      setRangeStart('');
      setRangeEnd('');
      setError('');
      refresh();
    },
    onError: e => setError(apiError(e)),
  });

  if (tickets.isLoading) {
    return <Loading />;
  }

  return (
    <ScrollView
      style={{backgroundColor: colors.bg}}
      contentContainerStyle={{padding: spacing.md}}
      keyboardShouldPersistTaps="handled"
      refreshControl={
        <RefreshControl
          refreshing={tickets.isRefetching}
          onRefresh={tickets.refetch}
        />
      }>
      <Text style={styles.title}>{eventName}</Text>

      <ErrorNote message={error} />
      {notice ? <Text style={styles.notice}>{notice}</Text> : null}

      <Card>
        <Text style={styles.cardTitle}>إضافة تذكرة</Text>
        <Field label="رقم التذكرة" value={number} onChangeText={setNumber} />
        <Field label="اسم الضيف (اختياري)" value={holder} onChangeText={setHolder} />
        <Button title="إضافة" onPress={() => addOne.mutate()} loading={addOne.isPending} />
      </Card>

      <Card>
        <Text style={styles.cardTitle}>إنشاء مجموعة تذاكر</Text>
        <Field
          label="من رقم"
          value={rangeStart}
          onChangeText={setRangeStart}
          keyboardType="number-pad"
        />
        <Field
          label="إلى رقم"
          value={rangeEnd}
          onChangeText={setRangeEnd}
          keyboardType="number-pad"
        />
        <Button
          title="إنشاء المجموعة"
          onPress={() => addRange.mutate()}
          loading={addRange.isPending}
        />
      </Card>

      <Text style={styles.listTitle}>التذاكر ({tickets.data?.length ?? 0})</Text>

      {tickets.data?.map(item => (
        <View key={item.id} style={styles.ticketRow}>
          <Text style={styles.ticketNumber}>{item.ticket_number}</Text>
          <Text style={styles.ticketHolder}>{item.holder_name || '—'}</Text>
          <Text style={item.is_reviewed ? styles.reviewed : styles.pending}>
            {item.is_reviewed ? 'تم التقييم' : 'بانتظار'}
          </Text>
        </View>
      ))}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  title: {fontSize: 18, fontWeight: '800', color: colors.brandDark, marginBottom: spacing.sm},
  cardTitle: {fontWeight: '800', color: colors.text, marginBottom: spacing.sm},
  listTitle: {fontWeight: '700', color: colors.muted, marginBottom: spacing.sm},
  notice: {color: colors.brand, marginBottom: spacing.sm},
  ticketRow: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: colors.card,
    borderRadius: 12,
    padding: spacing.md,
    marginBottom: spacing.sm,
  },
  ticketNumber: {fontWeight: '700', color: colors.text, width: 70},
  ticketHolder: {flex: 1, color: colors.muted},
  reviewed: {color: '#166534', fontWeight: '600', fontSize: 12},
  pending: {color: colors.muted, fontSize: 12},
});
