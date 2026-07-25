/**
 * Where the Django API lives.
 *
 * A phone/emulator cannot reach the computer's "localhost", so:
 *   - Android emulator:  http://10.0.2.2:8000/api   (10.0.2.2 = your PC)
 *   - iOS simulator:     http://localhost:8000/api
 *   - Real phone:        http://<your-PC-LAN-IP>:8000/api  (e.g. 192.168.1.20)
 *
 * Whatever host you use here must be in DJANGO_ALLOWED_HOSTS on the server.
 */
import {Platform} from 'react-native';

const HOST = Platform.OS === 'android' ? '10.0.2.2' : 'localhost';

export const API_BASE_URL = `http://${HOST}:8000/api`;
