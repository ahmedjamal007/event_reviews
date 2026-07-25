import {api} from './client';
import {Summary} from '../types';

export async function getSummary(): Promise<Summary> {
  return (await api.get('/dashboard/summary/')).data;
}
