// These mirror the Django REST serializers so the app is type-safe.

export interface User {
  id: number;
  username: string;
  full_name: string;
  is_superuser: boolean;
}

export interface Hall {
  id: number;
  name_ar: string;
  floor: number;
  capacity: number;
  is_active: boolean;
}

export interface EventItem {
  id: number;
  name: string;
  event_type: string;
  event_type_label: string;
  hall: number;
  hall_name: string;
  hall_capacity: number;
  event_date: string; // YYYY-MM-DD
  reviews_open: boolean;
  tickets_count: number;
  created_at: string;
}

export interface Ticket {
  id: number;
  event: number;
  event_name: string;
  ticket_number: string;
  holder_name: string;
  is_reviewed: boolean;
  created_at: string;
}

export interface PerEventStat {
  id: number;
  name: string;
  event_type: string;
  hall_name: string | null;
  hall_capacity: number | null;
  event_date: string;
  reviews_open: boolean;
  tickets_count: number;
  reviews_count: number;
  response_rate: number;
  average_rating: number | null;
}

export interface Summary {
  totals: {events: number; tickets: number; reviews: number};
  overall_average_rating: number | null;
  response_rate: number;
  recommend_rate: number | null;
  star_distribution: Record<string, number>;
  events: PerEventStat[];
}
