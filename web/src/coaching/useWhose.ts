import { useAuth } from '../auth/AuthProvider';

export type Whose = 'your' | 'their';

/** How a text names whose plan it speaks of: the lifter's own, or that of the client it is for. */
export const useWhose = (): Whose => (useAuth().activeClient === null ? 'your' : 'their');
