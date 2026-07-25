import {NativeStackScreenProps} from '@react-navigation/native-stack';
import {useMutation, useQuery, useQueryClient} from '@tanstack/react-query';
import React, {useState} from 'react';
import {Alert, ScrollView, StyleSheet, Switch, Text, View} from 'react-native';

import {apiError} from '../api/client';
import {
  createEvent,
  deleteEvent,
  EventInput,
  listHalls,
  updateEvent,
} from '../api/events';
import {Button, ErrorNote, Field} from '../components/ui';
import {Chips} from '../components/widgets';
import {colors, spacing} from '../theme';
import {EventsStackParamList} from '../navigation/types';

type Props = NativeStackScreenProps<EventsStackParamList, 'EventForm'>;

const EVENT_TYPES = [
  {label: 'زواج', value: 'wedding'},
  {label: 'مؤتمر', value: 'conference'},
  {label: 'تخرّج', value: 'graduation'},
  {label: 'ندوة', value: 'seminar'},
  {label: 'حفل', value: 'concert'},
  {label: 'معرض', value: 'exhibition'},
  {label: 'أخرى', value: 'other'},
];

export default function EventFormScreen({route, navigation}: Props) {
  const editing = route.params?.event;
  const queryClient = useQueryClient();
  const halls = useQuery({queryKey: ['halls'], queryFn: listHalls});

  const [name, setName] = useState(editing?.name ?? '');
  const [eventType, setEventType] = useState(editing?.event_type ?? 'wedding');
  const [hall, setHall] = useState<number | null>(editing?.hall ?? null);
  const [date, setDate] = useState(editing?.event_date ?? '');
  const [reviewsOpen, setReviewsOpen] = useState(editing?.reviews_open ?? true);
  const [error, setError] = useState('');

  const save = useMutation({
    mutationFn: (payload: EventInput) =>
      editing ? updateEvent(editing.id, payload) : createEvent(payload),
    onSuccess: () => {
      queryClient.invalidateQueries({queryKey: ['events']});
      queryClient.invalidateQueries({queryKey: ['summary']});
      navigation.goBack();
    },
    onError: e => setError(apiError(e)),
  });

  const remove = useMutation({
    mutationFn: () => deleteEvent(editing!.id),
    onSuccess: () => {
      queryClient.invalidateQueries({queryKey: ['events']});
      queryClient.invalidateQueries({queryKey: ['summary']});
      navigation.goBack();
    },
    onError: e => setError(apiError(e)),
  });

  const onSave = () => {
    setError('');
    if (!name.trim() || !hall || !date.trim()) {
      setError('الرجاء إدخال الاسم والقاعة والتاريخ.');
      return;
    }
    save.mutate({
      name: name.trim(),
      event_type: eventType,
      hall,
      event_date: date.trim(),
      reviews_open: reviewsOpen,
    });
  };

  const confirmDelete = () =>
    Alert.alert('حذف الفعالية', 'هل أنت متأكد؟', [
      {text: 'إلغاء', style: 'cancel'},
      {text: 'حذف', style: 'destructive', onPress: () => remove.mutate()},
    ]);

  return (
    <ScrollView
      style={{backgroundColor: colors.bg}}
      contentContainerStyle={{padding: spacing.lg}}>
      <ErrorNote message={error} />

      <Field label="اسم الفعالية" value={name} onChangeText={setName} />

      <Text style={styles.label}>نوع الفعالية</Text>
      <Chips options={EVENT_TYPES} value={eventType} onChange={setEventType} />

      <Text style={[styles.label, {marginTop: spacing.md}]}>القاعة</Text>
      <Chips
        options={(halls.data ?? []).map(h => ({
          label: `${h.name_ar} (${h.capacity})`,
          value: h.id,
        }))}
        value={hall}
        onChange={setHall}
      />

      <View style={{height: spacing.md}} />
      <Field
        label="تاريخ الفعالية (YYYY-MM-DD)"
        value={date}
        onChangeText={setDate}
        placeholder="2026-08-01"
        keyboardType="numbers-and-punctuation"
      />

      <View style={styles.switchRow}>
        <Text style={styles.label}>التقييم مفتوح</Text>
        <Switch value={reviewsOpen} onValueChange={setReviewsOpen} />
      </View>

      <Button
        title={editing ? 'حفظ التعديلات' : 'إنشاء الفعالية'}
        onPress={onSave}
        loading={save.isPending}
      />

      {editing ? (
        <View style={{marginTop: spacing.md}}>
          <Button title="حذف الفعالية" variant="danger" onPress={confirmDelete} />
        </View>
      ) : null}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  label: {color: colors.muted, fontWeight: '600', marginBottom: spacing.xs},
  switchRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginVertical: spacing.lg,
  },
});
