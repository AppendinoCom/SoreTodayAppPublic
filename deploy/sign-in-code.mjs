/* global console, process */
// docker compose exec api sign-in-code you@example.com
// Prints a code to sign in with, for whoever may run commands on the server. An address without an
// account gets one. The code works once, for an hour, and only until another one is asked for.
import { createOneTimeCodes } from '../api/dist/features/review-sign-in/one-time-codes.js';

const email = process.argv[2];
if (process.argv.length !== 3 || !email?.includes('@')) {
  console.error('usage: sign-in-code <e-mail address>');
  process.exit(2);
}
const { SUPABASE_INTERNAL_URL: url, SUPABASE_SERVICE_ROLE_KEY: key } = process.env;
try {
  console.log(await createOneTimeCodes(url, key)(email));
} catch (error) {
  console.error(`No code: ${error.message}. Is everything running? docker compose ps`);
  process.exit(1);
}
