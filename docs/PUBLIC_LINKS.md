# Public links: how a link reaches the app

ADR 0004 decides what a public link is. This page says how a link of the form
`<web>/p/<slug>` gets from a browser, a QR code or a chat message into the app, what works
today and what is left until the product has its own domain.

## What works today

| Way in | How | Works for |
|---|---|---|
| Web page | `<web>/p/<slug>` shows the plan to anyone, signed in or not | every server |
| Open in the app | The page's button opens `com.techcloud.soretoday://plan?link=<page>` | iOS and Android with the app installed |
| Open a link | Workouts › Programs or Routines › share menu › Open a link takes the page address | every server, also on a device-only app |
| QR code | The QR holds the page address; the phone camera opens the web page, which has Open in the app | every server |

The app never needs to know a server in advance. From a page address it asks the page's web
origin for `/.well-known/soretoday.json`, which says where that server's API answers:

```json
{ "api": "https://api.example.com" }
```

The web writes this file from `VITE_API_BASE_URL`, in development and in the build
(`web/scripts/well-known.ts`). Then the app reads `GET <api>/v1/public/shares/<slug>` without a
token. An address without `https` is accepted only for a loopback address (`localhost`,
`127.0.0.1`, `::1`), as in ADR 0003, so the simulator can reach a local stack in development; a
real phone on the same network needs the stack behind `https`. A pasted loopback address without a
scheme (`localhost:5173/p/<slug>`) is read as `http`; any other address without a scheme as
`https`.

Making a link: Share link in the options of a program card (Programs) and of a routine folder
(Routines), or Link to program / Link to routines in the share menu. The app syncs first (at most
20 seconds) so the link shows what is on the server, then reuses the plan's live link if it has one.

When the app is not in front, iOS asks "Open in Sore Today?" before it hands over a scheme link;
that prompt is the system's and cannot be skipped.

## Universal links and App Links: what is ready, what needs the domain

A universal link (iOS) or App Link (Android) opens the app straight from `https://…/p/<slug>`
without the web page in between. Both need a domain the product owns, and files on it.

Ready in the repository:

- `web/public/.well-known/apple-app-site-association`: the app id (`<Apple team id>.<bundle id>`) and
  the path `/p/*`. The build copies it to `dist/.well-known/`. The file holds the team of whoever
  publishes the app, so the public copy of the code comes without it: write your own.
- The app already handles `https://<host>/p/<slug>` the same way as a pasted link, so nothing in
  the app changes when the links start arriving.

Left until the domain exists (decided not to do now, because each step needs the domain or the
release signing key):

1. **iOS entitlement.** Add to `app/ios/Runner/Runner.entitlements`:
   ```xml
   <key>com.apple.developer.associated-domains</key>
   <array><string>applinks:web.example.com</string></array>
   ```
   and turn on Associated Domains for the app id in the Apple Developer account, or signing
   fails. Not added now: an entitlement without the capability in the profile breaks device builds.
2. **Serve the AASA as JSON.** The host must answer `/.well-known/apple-app-site-association`
   with `Content-Type: application/json`, over https, without redirects.
3. **Android App Links.** Write `web/public/.well-known/assetlinks.json` with the SHA-256 of the
   release signing certificate (`keytool -list -v -keystore <release keystore>`):
   ```json
   [{
     "relation": ["delegate_permission/common.handle_all_urls"],
     "target": {
       "namespace": "android_app",
       "package_name": "com.techcloud.soretoday",
       "sha256_cert_fingerprints": ["<release certificate SHA-256>"]
     }
   }]
   ```
   and add to the activity in `app/android/app/src/main/AndroidManifest.xml`:
   ```xml
   <intent-filter android:autoVerify="true">
     <action android:name="android.intent.action.VIEW"/>
     <category android:name="android.intent.category.DEFAULT"/>
     <category android:name="android.intent.category.BROWSABLE"/>
     <data android:scheme="https" android:host="web.example.com" android:pathPrefix="/p/"/>
   </intent-filter>
   ```
   Not added now: the fingerprint is not in the repository, and a file with a wrong one fails
   verification for good until it is fixed.
4. **API environment.** Set `PUBLIC_WEB_URL` on the API to the domain, so share links carry it.
