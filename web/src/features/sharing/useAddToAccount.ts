import { useQuery } from '@tanstack/react-query';
import { useEffect, useRef } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import { ApiProblem } from '../../api/client';
import type { CoachProfile, PlanImportResult } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { coachingKeys } from '../../coaching/useCoaching';
import { rememberReturnTo } from '../../auth/returnTo';
import { useAddShare } from '../../sharing/shareApi';
import { t } from '../../text/text';

export type AddState =
  | { kind: 'signed_out' }
  | { kind: 'managed'; coach: string }
  | { kind: 'ready'; forClient: string | null }
  | { kind: 'added'; result: PlanImportResult; forClient: string | null };

/** What the add button shows; pure so the cases are tested. */
export function addStateOf(input: {
  signedIn: boolean;
  coach: string | null;
  result: PlanImportResult | undefined;
  forClient: string | null;
}): AddState {
  if (!input.signedIn) return { kind: 'signed_out' };
  if (input.coach !== null) return { kind: 'managed', coach: input.coach };
  if (input.result) return { kind: 'added', result: input.result, forClient: input.forClient };
  return { kind: 'ready', forClient: input.forClient };
}

function coachName(coach: { display_name: string | null } | null, refused: boolean): string | null {
  if (coach !== null) return coach.display_name ?? t('Your coach');
  return refused ? t('Your coach') : null;
}

/** Where the copy landed, to open it: the program, or the routines. */
export function openPathOf(result: PlanImportResult): string {
  const program = result.program_ids[0];
  return program ? `/workouts/programs/${encodeURIComponent(program)}` : '/workouts/routines';
}

/**
 * "Add to my account" on a public page. Signed out, it remembers the page with `?add=1` across
 * sign-in; back here signed in, it adds once by itself. A lifter whose coach manages the plan
 * is told so; a coach managing a client adds to the client's account.
 */
export function useAddToAccount(slug: string) {
  const { api, session, activeClient } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();
  const add = useAddShare();
  const auto = useRef(false);
  const profile = useQuery({
    queryKey: coachingKeys.profile,
    queryFn: () => api.get<CoachProfile>('/v1/coach/profile'),
    enabled: session !== null,
    staleTime: 15_000,
  });
  const coach = activeClient === null ? (profile.data?.coach ?? null) : null;
  const refusedAsManaged = add.error instanceof ApiProblem && add.error.code === 'managed_by_coach';
  const state = addStateOf({
    signedIn: session !== null,
    coach: coachName(coach, refusedAsManaged),
    result: add.data,
    forClient: activeClient?.label ?? null,
  });

  const wantsAdd = new URLSearchParams(location.search).get('add') === '1';
  const known = session !== null && profile.isSuccess;
  const managed = coach !== null;
  useEffect(() => {
    if (!wantsAdd || !known || auto.current) return;
    auto.current = true;
    navigate(location.pathname, { replace: true });
    if (!managed) add.mutate(slug);
  }, [wantsAdd, known, managed, slug, add, navigate, location.pathname]);

  return {
    state,
    busy: add.isPending || (wantsAdd && session !== null && !profile.isFetched),
    error: refusedAsManaged ? null : add.error,
    start() {
      if (session === null) {
        rememberReturnTo(`/p/${slug}?add=1`);
        navigate('/login');
        return;
      }
      add.mutate(slug);
    },
  };
}
