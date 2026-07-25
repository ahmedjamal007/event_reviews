import '../models.dart';
import 'client.dart';

class LoginResult {
  final String token;
  final User user;
  LoginResult(this.token, this.user);
}

Future<LoginResult> login(String username, String password) async {
  final data = await api.post('/login/', {
    'username': username,
    'password': password,
  }) as Map<String, dynamic>;
  return LoginResult(
    data['token'] as String,
    User.fromJson(data['user'] as Map<String, dynamic>),
  );
}

Future<User> fetchMe() async {
  final data = await api.get('/me/') as Map<String, dynamic>;
  return User.fromJson(data);
}
