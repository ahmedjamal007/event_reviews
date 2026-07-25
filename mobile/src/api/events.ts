import {api} from './client';
import {EventItem, Hall} from '../types';

export async function listEvents(): Promise<EventItem[]> {
  return (await api.get('/events/')).data;
}

export async function listHalls(): Promise<Hall[]> {
  return (await api.get('/halls/')).data;
}

export type EventInput = {
  name: string;
  event_type: string;
  hall: number;
  event_date: string;
  reviews_open: boolean;
};

export async function createEvent(payload: EventInput): Promise<EventItem> {
  return (await api.post('/events/', payload)).data;
}

export async function updateEvent(
  id: number,
  payload: Partial<EventInput>,
): Promise<EventItem> {
  return (await api.patch(`/events/${id}/`, payload)).data;
}

export async function deleteEvent(id: number): Promise<void> {
  await api.delete(`/events/${id}/`);
}
