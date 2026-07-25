import '../models.dart';
import 'client.dart';

Future<Summary> getSummary() async {
  final data = await api.get('/dashboard/summary/') as Map<String, dynamic>;
  return Summary.fromJson(data);
}
