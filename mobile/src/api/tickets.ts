import {api} from './client';
import {Ticket} from '../types';

export async function listTickets(eventId: number): Promise<Ticket[]> {
  return (await api.get('/tickets/', {params: {event: eventId}})).data;
}

export async function createTicket(payload: {
  event: number;
  ticket_number: string;
  holder_name?: string;
}): Promise<Ticket> {
  return (await api.post('/tickets/', payload)).data;
}

export async function bulkTickets(payload: {
  event: number;
  start: number;
  end: number;
}): Promise<{created_count: number; skipped_existing: number}> {
  return (await api.post('/tickets/bulk/', payload)).data;
}

export async function deleteTicket(id: number): Promise<void> {
  await api.delete(`/tickets/${id}/`);
}
