import {NativeStackScreenProps} from '@react-navigation/native-stack';
import {useQuery} from '@tanstack/react-query';
import React from 'react';
import {FlatList, StyleSheet, Text, TouchableOpacity, View} from 'react-native';

import {apiError} from '../api/client';
import {listEvents} from '../api/events';
import {Button, Card, ErrorNote, Loading} from '../components/ui';
import {Badge} from '../components/widgets';
import {colors, spacing} from '../theme';
import {EventsStackParamList} from '../navigation/types';

type Props = NativeStackScreenProps<EventsStackParamList, 'EventsList'>;

export default function EventsListScreen({navigation}: Props) {
  const {data, isLoading, error, refetch, isRefetching} = useQuery({
    queryKey: ['events'],
    queryFn: listEvents,
  });

  if (isLoading) {
    return <Loading />;
  }

  return (
    <View style={styles.screen}>
      <View style={styles.top}>
        <Button
          title="＋ فعالية جديدة"
          onPress={() => navigation.navigate('EventForm')}
        />
      </View>

      {error ? <ErrorNote message={apiError(error)} /> : null}

      <FlatList
        data={data}
        keyExtractor={item => String(item.id)}
        contentContainerStyle={{padding: spacing.md}}
        onRefresh={refetch}
        refreshing={isRefetching}
        ListEmptyComponent={
          <Text style={styles.empty}>لا توجد فعاليات. أضف واحدة.</Text>
        }
        renderItem={({item}) => (
          <Card>
            <View style={styles.rowBetween}>
              <Text style={styles.name}>{item.name}</Text>
              <Badge open={item.reviews_open} />
            </View>
            <Text style={styles.meta}>
              {item.event_type_label} · {item.hall_name} ({item.hall_capacity})
            </Text>
            <Text style={styles.meta}>
              {item.event_date} · {item.tickets_count} تذكرة
            </Text>

            <View style={styles.actions}>
              <TouchableOpacity
                onPress={() =>
                  navigation.navigate('Tickets', {
                    eventId: item.id,
                    eventName: item.name,
                  })
                }>
                <Text style={styles.link}>التذاكر</Text>
              </TouchableOpacity>
              <TouchableOpacity
                onPress={() => navigation.navigate('EventForm', {event: item})}>
                <Text style={styles.link}>تعديل</Text>
              </TouchableOpacity>
            </View>
          </Card>
        )}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  screen: {flex: 1, backgroundColor: colors.bg},
  top: {padding: spacing.md, paddingBottom: 0},
  rowBetween: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  name: {fontSize: 16, fontWeight: '700', color: colors.text, flex: 1},
  meta: {color: colors.muted, marginTop: 4},
  actions: {flexDirection: 'row', gap: spacing.lg, marginTop: spacing.md},
  link: {color: colors.brand, fontWeight: '700'},
  empty: {textAlign: 'center', color: colors.muted, marginTop: spacing.xl},
});
