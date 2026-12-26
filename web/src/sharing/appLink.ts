/** The app's own scheme, the same one sign-in returns to (app/ios Info.plist, AndroidManifest). */
export const APP_SCHEME = 'com.techcloud.soretoday';

/**
 * Opens a shared plan in the app: `com.techcloud.soretoday://plan?link=<page>`. The app reads the
 * page's server from the link itself, so this works for a link of any Sore Today server.
 */
export function appLinkOf(pageUrl: string): string {
  return `${APP_SCHEME}://plan?link=${encodeURIComponent(pageUrl)}`;
}
