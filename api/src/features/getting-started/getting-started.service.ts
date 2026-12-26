import type { UserScope } from '../../db/user-scope.js';
import type { GettingStartedRepository, StartFacts } from './getting-started.repository.js';
import { SETUP_KEY, type GettingStartedView } from './getting-started.schemas.js';

export interface GettingStartedService {
  get(userId: string): Promise<GettingStartedView>;
}

export interface GettingStartedDeps {
  scope: UserScope;
  repository: GettingStartedRepository;
}

/**
 * The app's rules of the first start (`onboardingNeededProvider`, `GettingStarted`). Someone who
 * trained before the first start existed knows the app: neither it nor the list is for them.
 */
export function gettingStartedView(
  facts: StartFacts,
  settings: ReadonlyMap<string, unknown>,
): GettingStartedView {
  const completed = settings.get(SETUP_KEY.completed) === true;
  const step = settings.get(SETUP_KEY.step);
  return {
    setup_needed: !completed && !facts.hasTrainingData,
    setup_step: typeof step === 'string' ? step : null,
    list_shown:
      completed && settings.get(SETUP_KEY.dismissed) !== true && !facts.hasFinishedWorkout,
    steps: [
      { step: 'gym', done: facts.hasGym },
      { step: 'plan', done: facts.hasRoutine || facts.followsProgram },
      { step: 'history', done: typeof settings.get(SETUP_KEY.history) === 'string' },
      { step: 'workout', done: facts.hasFinishedWorkout },
    ],
  };
}

export function createGettingStartedService(deps: GettingStartedDeps): GettingStartedService {
  const { scope, repository } = deps;
  return {
    get: (userId) =>
      scope(userId, async (trx) =>
        gettingStartedView(
          await repository.facts(trx),
          await repository.settings(trx, Object.values(SETUP_KEY)),
        ),
      ),
  };
}
