import { z } from 'zod';
import { tool } from './tool.js';

const id = z.string().min(1).max(200);
const name = z.string().trim().min(1).max(200);

interface ApiFolder {
  id: string;
  name: string;
  sort_order: number;
  routine_ids: string[];
}

const folderOf = ({ id, name, routine_ids }: ApiFolder) => ({ id, name, routine_ids });

const path = (folderId: string) => `v1/routine-folders/${encodeURIComponent(folderId)}`;

export const listRoutineFolders = tool({
  name: 'list_routine_folders',
  title: 'List routine folders',
  description:
    "The folders the lifter files their routines in, in their order, each with its routines' ids. Routines not in any list are in no folder.",
  access: 'read',
  input: z.object({}),
  async run({ api }) {
    const { folders } = await api.get<{ folders: ApiFolder[] }>('v1/routine-folders');
    return { folders: folders.map(folderOf) };
  },
});

export const createRoutineFolder = tool({
  name: 'create_routine_folder',
  title: 'Create a routine folder',
  description:
    'Creates a folder after the others. File routines in it with update_routine { folder_id }.',
  access: 'write',
  input: z.object({ name }),
  async run({ api }, input) {
    return folderOf(await api.send<ApiFolder>('POST', 'v1/routine-folders', input));
  },
});

export const updateRoutineFolder = tool({
  name: 'update_routine_folder',
  title: 'Update a routine folder',
  description: 'Renames a folder or moves it to another place among the folders (0 is first).',
  access: 'write',
  input: z.object({
    folder_id: id,
    name: name.optional(),
    sort_order: z.number().int().min(0).optional(),
  }),
  async run({ api }, { folder_id, ...change }) {
    return folderOf(await api.send<ApiFolder>('PATCH', path(folder_id), change));
  },
});

export const deleteRoutineFolder = tool({
  name: 'delete_routine_folder',
  title: 'Delete a routine folder',
  description: 'Deletes a folder. Its routines are kept and end up in no folder.',
  access: 'delete',
  input: z.object({ folder_id: id }),
  async run({ api }, { folder_id }) {
    await api.send('DELETE', path(folder_id));
    return { removed: folder_id };
  },
});

export const folderTools = [
  listRoutineFolders,
  createRoutineFolder,
  updateRoutineFolder,
  deleteRoutineFolder,
];
