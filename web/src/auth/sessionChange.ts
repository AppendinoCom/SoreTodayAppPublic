/**
 * Whether a session change must drop the coach's client mode and every cached answer.
 * Only when the account changed (signed out, or another one signed in) or the stored client
 * belongs to someone else: a first load signed out keeps its cache, or the requests a public
 * page started before the session was known would be left waiting forever.
 */
export function shouldDropAccountData(input: {
  /** The user before this change; undefined on the first known session. */
  previousUser: string | null | undefined;
  user: string | null;
  storedClientOwner: string | null;
  hasStoredClient: boolean;
}): boolean {
  const { previousUser, user, storedClientOwner } = input;
  if (previousUser !== undefined && previousUser !== user) return true;
  if (user === null) return input.hasStoredClient;
  return storedClientOwner !== null && storedClientOwner !== user;
}
