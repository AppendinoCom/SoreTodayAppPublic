# Contributing

## Before you write code

For anything larger than a fix, open an issue first and say what you want to change and why. It saves
you from building something that does not fit.

This repository is published from the project's own one, so a merged change arrives here with the next
publication, under your name.

## What a change needs

- It follows [docs/ENGINEERING_STANDARDS.md](docs/ENGINEERING_STANDARDS.md), and
  [docs/DESIGN_STANDARDS.md](docs/DESIGN_STANDARDS.md) when it touches a screen.
- A fix comes with a test that fails without it.
- A new text in the app goes into every language ([standards §9](docs/ENGINEERING_STANDARDS.md)).
- `scripts/verify.sh` passes. The same checks run on every pull request.
- Commits are small and named as in [Conventional Commits](https://www.conventionalcommits.org):
  `fix(api): …`, `feat(app): …`.
- A change you can see comes with screenshots, light and dark.
- Nothing you do not have the right to publish: no pictures, videos, texts or training programs of
  others, no copied code whose licence does not fit AGPL-3.0. Say where borrowed code comes from.

## Licence of your contribution

By sending a contribution you say that

1. you wrote it, or have the right to give it under these terms;
2. it is licensed to everybody under the GNU Affero General Public License, version 3, as the rest of
   the repository;
3. you also allow the Sore Today authors to use, change and publish it as part of the service they run
   and the apps they publish, including parts of these that are under other terms.

You keep the copyright. Write `I agree to CONTRIBUTING.md` in your first pull request.

## Security

Do not open an issue for a vulnerability; see [SECURITY.md](SECURITY.md).
