import axios from 'axios';
import {API_BASE_URL} from '../config';

// One axios instance for the whole app.
export const api = axios.create({
  baseURL: API_BASE_URL,
  timeout: 10000,
});

// The auth token is kept in memory here and attached to every request.
// AuthContext sets it on login and clears it on logout.
let authToken: string | null = null;

export function setAuthToken(token: string | null) {
  authToken = token;
}

api.interceptors.request.use(config => {
  if (authToken) {
    config.headers.Authorization = `Token ${authToken}`;
  }
  return config;
});

/** Pull a human-readable (Arabic where the server provides it) error message. */
export function apiError(err: any): string {
  const data = err?.response?.data;
  if (!data) {
    return 'تعذّر الاتصال بالخادم.';
  }
  if (typeof data === 'string') {
    return data;
  }
  if (data.detail) {
    return String(data.detail);
  }
  // DRF validation errors come back as {field: [messages]}.
  const first = Object.values(data)[0];
  if (Array.isArray(first)) {
    return String(first[0]);
  }
  return 'حدث خطأ ما.';
}
