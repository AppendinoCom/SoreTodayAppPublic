# The images of compose.yaml, one target each: prepare, database-jobs, api, web.
ARG NODE=node:22.24.0-alpine3.25@sha256:83d923b3c7447fd998cbada9d918d67f64efc7375a104f4ce681f0e8cd496400
ARG POSTGRES=postgres:17.12-bookworm@sha256:b05ed042e6779f57c6a9b67eb475035c254a7ac8b6dfb1280491aa5bd83da3b8
ARG CADDY=caddy:2.11.9-alpine@sha256:003a97808e781aa9f7e75cc2f43d34d461099031faf5e20faefb9f61126836f0

# --- prepare ------------------------------------------------------------------------------------
FROM ${NODE} AS prepare
# A new volume takes the owner of the folder it is mounted over, so `node` can write into it.
RUN mkdir -p /secrets/database /secrets/auth /secrets/api && chown -R node:node /secrets
COPY deploy/prepare.mjs deploy/settings.mjs deploy/secrets.mjs /deploy/
USER node
CMD ["node", "/deploy/prepare.mjs"]

# --- database-jobs ------------------------------------------------------------------------------
FROM ${POSTGRES} AS database-jobs
COPY deploy/database.sh deploy/roles.sql /deploy/
COPY db/supabase/migrations /migrations
USER postgres
ENTRYPOINT ["/bin/sh", "/deploy/database.sh"]

# --- the workspace, with its packages described but not yet installed ------------------------------
FROM ${NODE} AS workspace
WORKDIR /repo
ENV CI=1 COREPACK_ENABLE_DOWNLOAD_PROMPT=0
RUN corepack enable
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml tsconfig.base.json ./
COPY api/package.json api/
COPY db/package.json db/
COPY mcp/package.json mcp/
COPY web/package.json web/

# --- api ----------------------------------------------------------------------------------------
FROM workspace AS api-build
RUN pnpm install --frozen-lockfile --filter "@soretoday/api..."
COPY api api
COPY mcp mcp
RUN pnpm --filter "@soretoday/api..." build

FROM workspace AS api-packages
RUN pnpm install --frozen-lockfile --prod --filter "@soretoday/api..."

FROM ${NODE} AS api
ENV HOST=0.0.0.0 PORT=3000 NODE_OPTIONS=--max-old-space-size=384
WORKDIR /repo
COPY --from=api-packages /repo ./
COPY --from=api-build /repo/api/dist api/dist
COPY --from=api-build /repo/mcp/dist mcp/dist
COPY app/assets app/assets
COPY deploy/sign-in-code.mjs deploy/
RUN printf '#!/bin/sh\nexec node --env-file=/secrets/api.env /repo/deploy/sign-in-code.mjs "$@"\n' \
      > /usr/local/bin/sign-in-code && chmod 755 /usr/local/bin/sign-in-code
USER node
EXPOSE 3000
CMD ["node", "--env-file=/secrets/api.env", "api/dist/server.js"]

# --- web ----------------------------------------------------------------------------------------
FROM workspace AS web-build
RUN pnpm install --frozen-lockfile --filter "@soretoday/web..."
COPY web web
COPY api/openapi api/openapi
COPY app/assets/library app/assets/library
COPY app/assets/plan_texts app/assets/plan_texts
COPY scripts scripts
ARG EXERCISE_PICTURES=off
RUN if [ "$EXERCISE_PICTURES" = dataset ]; then node scripts/exercise-pictures.mjs; fi
ARG PUBLIC_URL
# The key only has to be there: the sign-in of this server does not ask for one.
RUN VITE_SUPABASE_URL="$PUBLIC_URL" \
    VITE_API_BASE_URL="$PUBLIC_URL" \
    VITE_SUPABASE_PUBLISHABLE_KEY=sb_publishable_self_hosted \
    pnpm --filter @soretoday/web exec vite build

FROM ${CADDY} AS web
# It listens on high ports as nobody in particular, so it needs no right to the low ones.
RUN setcap -r /usr/bin/caddy && chown -R 1000:1000 /data
COPY deploy/Caddyfile /etc/caddy/Caddyfile
COPY db/supabase/templates/otp.html /mail/otp.html
COPY --from=web-build /repo/web/dist /srv
USER 1000:1000
EXPOSE 8080 8443
