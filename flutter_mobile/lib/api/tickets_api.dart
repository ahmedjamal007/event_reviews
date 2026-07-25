import '../models.dart';
import 'client.dart';

Future<List<Ticket>> listTickets(int eventId) async {
  final data = await api.get('/tickets/', query: {'event': eventId}) as List;
  return data.map((e) => Ticket.fromJson(e as Map<String, dynamic>)).toList();
}

Future<Ticket> createTicket({
  required int event,
  required String ticketNumber,
  String? holderName,
}) async {
  final data = await api.post('/tickets/', {
    'event': event,
    'ticket_number': ticketNumber,
    'holder_name': holderName ?? '',
  });
  return Ticket.fromJson(data as Map<String, dynamic>);
}

class BulkResult {
  final int createdCount;
  final int skippedExisting;
  BulkResult(this.createdCount, this.skippedExisting);
}

Future<BulkResult> bulkTickets({
  required int event,
  required int start,
  required int end,
}) async {
  final data = await api.post('/tickets/bulk/', {
    'event': event,
    'start': start,
    'end': end,
  }) as Map<String, dynamic>;
  return BulkResult(
    (data['created_count'] ?? 0) as int,
    (data['skipped_existing'] ?? 0) as int,
  );
}

Future<void> deleteTicket(int id) async {
  await api.delete('/tickets/$id/');
}
