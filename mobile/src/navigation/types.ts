import {EventItem} from '../types';

// The screens inside the Events tab (a stack).
export type EventsStackParamList = {
  EventsList: undefined;
  EventForm: {event?: EventItem} | undefined; // no event = create, event = edit
  Tickets: {eventId: number; eventName: string};
};
