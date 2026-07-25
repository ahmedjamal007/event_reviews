/// Where the Django API lives.
///
/// A phone/emulator cannot reach the computer's "localhost", so:
///   - Android emulator:  `http://10.0.2.2:8000/api`   (10.0.2.2 = your PC)
///   - iOS simulator:     `http://localhost:8000/api`
///   - Real phone:        `http://<your-PC-LAN-IP>:8000/api`
///
/// Whatever host you use here must be in DJANGO_ALLOWED_HOSTS on the server.
library;

import 'dart:io' show Platform;

final String _host = Platform.isAndroid ? '10.0.2.2' : 'localhost';

final String apiBaseUrl = 'http://$_host:8000/api';
