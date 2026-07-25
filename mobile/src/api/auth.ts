import {api} from './client';
import {User} from '../types';

export async function login(username: string, password: string) {
  const {data} = await api.post('/login/', {username, password});
  return data as {token: string; user: User};
}

export async function fetchMe() {
  const {data} = await api.get('/me/');
  return data as User;
}
