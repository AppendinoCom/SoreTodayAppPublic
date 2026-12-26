import { createContext, useContext } from 'react';

/** Where a page opened for one client of the coach belongs: the client's own page. */
export interface ClientPlace {
  path: string;
  label: string;
}

export const ClientPlaceContext = createContext<ClientPlace | null>(null);

/** The client a page is opened for from the coach's own pages; null everywhere else. */
export const useClientPlace = (): ClientPlace | null => useContext(ClientPlaceContext);

export const clientPath = (clientId: string): string =>
  `/coaching/clients/${encodeURIComponent(clientId)}`;

export const clientWorkoutPath = (clientId: string, workoutId: string): string =>
  `${clientPath(clientId)}/workouts/${encodeURIComponent(workoutId)}`;

/** The client's page with a day of the calendar open. */
export const clientDayPath = (clientId: string, day: string): string =>
  `${clientPath(clientId)}?day=${day}`;
