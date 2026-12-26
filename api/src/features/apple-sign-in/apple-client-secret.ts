import { importPKCS8, SignJWT } from 'jose';

export const APPLE_ISSUER = 'https://appleid.apple.com';

/** One is made per call to Apple, so it need not live long (Apple allows six months). */
const LIFETIME_SECONDS = 300;

/** A key for Sign in with Apple from the team's Apple Developer account. */
export interface AppleSigningKey {
  teamId: string;
  keyId: string;
  /** The .p8 file (PEM, PKCS #8); line breaks written as `\n` are fine. */
  privateKey: string;
}

/** The `client_secret` of Apple's endpoints: a token signed with the team's key for one app. */
export async function createAppleClientSecret(
  key: AppleSigningKey,
  clientId: string,
  now: Date,
): Promise<string> {
  const signingKey = await importPKCS8(key.privateKey.replace(/\\n/g, '\n'), 'ES256');
  const issuedAt = Math.floor(now.getTime() / 1000);
  return new SignJWT({})
    .setProtectedHeader({ alg: 'ES256', kid: key.keyId })
    .setIssuer(key.teamId)
    .setSubject(clientId)
    .setAudience(APPLE_ISSUER)
    .setIssuedAt(issuedAt)
    .setExpirationTime(issuedAt + LIFETIME_SECONDS)
    .sign(signingKey);
}
