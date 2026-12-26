import { z } from 'zod';
import { tool } from './tool.js';

const id = z.string().min(1).max(200);

interface ApiShare {
  id: string;
  slug: string;
  url: string;
  kind: 'program' | 'routines';
  name: string;
  author_name: string | null;
  listed: boolean;
  summary: { days: number; weeks: number; exercises: number; muscles: string[] };
  updated_at: string;
}

const shareOf = (share: ApiShare) => ({
  share_id: share.id,
  url: share.url,
  kind: share.kind,
  name: share.name,
  author_name: share.author_name,
  listed: share.listed,
  summary: share.summary,
  snapshot_at: share.updated_at,
});

export const listShares = tool({
  name: 'list_shares',
  title: 'List public links',
  description:
    "The lifter's public links to programs and routines, newest first: the link, whether it is in the public library, and when its snapshot was taken.",
  access: 'read',
  input: z.object({}),
  async run({ api }) {
    const { shares } = await api.get<{ shares: ApiShare[] }>('v1/shares');
    return { shares: shares.map(shareOf) };
  },
});

export const createShare = tool({
  name: 'create_share',
  title: 'Share a plan on a public link',
  description:
    'Puts a snapshot of one program, some routines or a whole routine folder on a public link anyone can open without signing in. Name exactly one of program_id, routine_ids, folder_id. Nothing personal is shared: no weights, no history. listed: true also shows it in the public library. Returns the link; later edits need a refresh in the app or on the web.',
  access: 'write',
  input: z.object({
    program_id: id.optional(),
    routine_ids: z.array(id).min(1).max(100).optional(),
    folder_id: id.optional(),
    name: z.string().trim().min(1).max(200).optional().describe('By default the plan’s own name'),
    author_name: z.string().max(80).optional().describe('Shown as author; left out shows none'),
    listed: z.boolean().default(false),
  }),
  async run({ api }, { program_id, routine_ids, folder_id, ...rest }) {
    const share = await api.send<ApiShare>('POST', 'v1/shares', {
      source: { program_id, routine_ids, folder_id },
      ...rest,
    });
    return shareOf(share);
  },
});

export const revokeShare = tool({
  name: 'revoke_share',
  title: 'Revoke a public link',
  description: 'Revokes a public link: its page and the library entry are gone at once.',
  access: 'delete',
  input: z.object({ share_id: z.uuid() }),
  async run({ api }, { share_id }) {
    await api.send('DELETE', `v1/shares/${encodeURIComponent(share_id)}`);
    return { revoked: share_id };
  },
});

export const addSharedPlan = tool({
  name: 'add_shared_plan',
  title: 'Add a shared plan to the account',
  description:
    "Copies the plan behind a Sore Today link of this server (…/p/<slug>, or just the slug) into the lifter's account: its program or routines and folder, and the exercises the account lacks. Adding it again updates the same copy. With client_id a coach adds it to the client's account.",
  access: 'write',
  input: z.object({ link: z.string().trim().min(1).max(500) }),
  async run({ api }, { link }) {
    const slug = /(?:\/p\/)?([a-z2-9]{10})\/?$/.exec(link)?.[1];
    if (slug === undefined) throw new Error('This is not a Sore Today plan link');
    return api.send<Record<string, unknown>>('POST', 'v1/plan-imports', { share: slug });
  },
});

export const sharingTools = [listShares, createShare, revokeShare, addSharedPlan];
