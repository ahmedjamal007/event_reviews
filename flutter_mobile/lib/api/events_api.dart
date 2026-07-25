import '../models.dart';
import 'client.dart';

Future<List<EventItem>> listEvents() async {
  final data = await api.get('/events/') as List;
  return data.map((e) => EventItem.fromJson(e as Map<String, dynamic>)).toList();
}

Future<List<Hall>> listHalls() async {
  final data = await api.get('/halls/') as List;
  return data.map((e) => Hall.fromJson(e as Map<String, dynamic>)).toList();
}

class EventInput {
  final String name;
  final String eventType;
  final int hall;
  final String eventDate;
  final bool reviewsOpen;

  EventInput({
    required this.name,
    required this.eventType,
    required this.hall,
    required this.eventDate,
    required this.reviewsOpen,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'event_type': eventType,
        'hall': hall,
        'event_date': eventDate,
        'reviews_open': reviewsOpen,
      };
}

Future<EventItem> createEvent(EventInput payload) async {
  final data = await api.post('/events/', payload.toJson());
  return EventItem.fromJson(data as Map<String, dynamic>);
}

Future<EventItem> updateEvent(int id, EventInput payload) async {
  final data = await api.patch('/events/$id/', payload.toJson());
  return EventItem.fromJson(data as Map<String, dynamic>);
}

Future<void> deleteEvent(int id) async {
  await api.delete('/events/$id/');
}
