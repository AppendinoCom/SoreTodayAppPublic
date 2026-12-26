import { coachModeOf, profileView, type Ctx } from './coaching.context.js';
import {
  acceptInviteOp,
  createInviteOp,
  listInvitesOp,
  previewInviteOp,
  revokeInviteOp,
} from './coaching.invites.js';
import { markReadOp, notificationsOp } from './coaching.notifications.js';
import {
  acceptOp,
  declineOp,
  relationshipsOp,
  requestOp,
  unlinkOp,
  updateProfileOp,
} from './coaching.relationships.js';
import type { CoachingService } from './coaching.types.js';

export type {
  ActiveCoachView,
  ClientEventNotice,
  CoachProfileView,
  CoachingAccess,
  CoachingDeps,
  CoachingService,
  CreateInviteInput,
  CreatedInviteView,
  InvitePreviewView,
  InviteStatus,
  InviteView,
  NotificationListView,
  NotificationReadInput,
  NotificationView,
  PersonView,
  RelationshipView,
} from './coaching.types.js';

export function createCoachingService(deps: Ctx): CoachingService {
  const { repository } = deps;
  return {
    isActiveCoachOf: (actorId, clientId) => repository.hasActiveLink(actorId, clientId),
    isManagedByCoach: (clientId) => repository.isClientManaged(clientId),
    profile: async (userId) => {
      const setting = await coachModeOf(deps, userId);
      return repository.transaction((trx) => profileView(deps, trx, userId, setting));
    },
    updateProfile: (userId, input) => updateProfileOp(deps, userId, input),
    relationships: (userId, filter) => relationshipsOp(deps, userId, filter),
    request: (userId, input) => requestOp(deps, userId, input),
    accept: (userId, relationshipId) => acceptOp(deps, userId, relationshipId),
    decline: (userId, relationshipId) => declineOp(deps, userId, relationshipId),
    unlink: (userId, relationshipId) => unlinkOp(deps, userId, relationshipId),
    notifications: (userId, options) => notificationsOp(deps, userId, options),
    markNotificationsRead: (userId, input) => markReadOp(deps, userId, input),
    createInvite: (userId, input) => createInviteOp(deps, userId, input),
    listInvites: (userId) => listInvitesOp(deps, userId),
    revokeInvite: (userId, inviteId) => revokeInviteOp(deps, userId, inviteId),
    previewInvite: (userId, token) => previewInviteOp(deps, userId, token),
    acceptInvite: (userId, token) => acceptInviteOp(deps, userId, token),
    purgeUser: (userId) => repository.transaction((trx) => repository.purgeUser(trx, userId)),
    recordClientEvents: (coachId, events) =>
      repository.transaction(async (trx) => {
        for (const event of events)
          await repository.insertNotification(trx, {
            id: deps.newId(),
            user_id: coachId,
            kind: event.kind,
            payload: event.payload,
            created_at: event.at,
            dedupe_key: event.key,
          });
      }),
  };
}
