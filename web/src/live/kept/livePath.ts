/** The page a workout is trained on: it has the phone's whole screen, as in the app. */
export const isTrainingPath = (pathname: string): boolean => pathname.startsWith('/workout/');
