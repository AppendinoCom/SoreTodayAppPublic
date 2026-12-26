/* global console, process */
// The first thing `docker compose up` runs: says what is wrong with the settings before anything
// starts, and makes the secrets of this server unless it has them already.
import { ensureSecrets } from './secrets.mjs';
import { checkSettings } from './settings.mjs';

const { errors, notes } = checkSettings(process.env);
for (const note of notes) console.log(`note: ${note}`);
for (const error of errors) console.error(`error: ${error}`);
if (errors.length > 0) process.exit(1);

const made = await ensureSecrets('/secrets');
console.log(made ? 'made the secrets of this server' : 'the secrets of this server are in place');
