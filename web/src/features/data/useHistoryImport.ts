import { useQueryClient } from '@tanstack/react-query';
import { useRef, useState } from 'react';
import type { ApiClient } from '../../api/client';
import type {
  HistoryFile,
  HistoryImportResult,
  HistoryPreview,
  OldAppImportResult,
  OldAppPreview,
} from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useNotice } from '../../ui/Notice';
import {
  MAX_FILE_BYTES,
  rejectionOf,
  tooLargeText,
  type CsvApp,
  type OldApp,
  type Pick,
  type Picks,
  type Rejection,
  type SourceApp,
} from './importText';
import { oldAppRejection } from './oldAppText';

export type WeightUnit = HistoryPreview['weight_unit'];

/** A file the server has read and the lifter is looking at. */
export interface OpenFile {
  app: CsvApp;
  file: File;
  text: string;
  preview: HistoryPreview;
  picks: Picks;
  unit: WeightUnit;
  /** Takes in workouts that are nothing but a walk too. */
  includeWalks: boolean;
  /** The server is counting again after the lifter changed what comes in. */
  isRecounting: boolean;
  isSaving: boolean;
}

/** An export of the old app the server has read, which brings a program and settings as well. */
export interface OpenOldApp {
  app: OldApp;
  file: File;
  export: unknown;
  preview: OldAppPreview;
  isSaving: boolean;
}

/** Where the import is: choosing a file, reading it, checking it, or done. */
export type ImportStage =
  | { at: 'choose'; rejected: { app: SourceApp; file: File; why: Rejection } | null }
  | { at: 'reading'; app: SourceApp; file: File }
  | ({ at: 'preview' } & OpenFile)
  | ({ at: 'oldApp' } & OpenOldApp)
  | { at: 'done'; app: CsvApp; result: HistoryImportResult }
  | { at: 'oldAppDone'; app: OldApp; result: OldAppImportResult };

const IMPORT = '/v1/history-import';
const PREVIEW = `${IMPORT}/preview`;

const OLD_APP_IMPORT = '/v1/old-app-import';

const timeZone = () => Intl.DateTimeFormat().resolvedOptions().timeZone;

const bodyOf = (app: CsvApp, text: string, includeWalks = false): HistoryFile => ({
  ...{ format: app.format, text, picked: {}, time_zone: timeZone() },
  include_walks: includeWalks,
});

/** Has the server read the file, and gives what to look at before it is taken in. */
async function readFile(api: ApiClient, app: SourceApp, file: File): Promise<ImportStage> {
  const text = await file.text();
  if (app.format !== 'oldApp') {
    const preview = await api.post<HistoryPreview>(PREVIEW, bodyOf(app, text));
    return {
      ...{ at: 'preview', app, file, text, preview },
      ...{ picks: new Map(), unit: preview.weight_unit },
      ...{ includeWalks: false, isRecounting: false, isSaving: false },
    };
  }
  let parsed: unknown;
  try {
    parsed = JSON.parse(text);
    const body = { export: parsed, time_zone: timeZone() };
    const preview = await api.post<OldAppPreview>(`${OLD_APP_IMPORT}/preview`, body);
    return { at: 'oldApp', app, file, export: parsed, preview, isSaving: false };
  } catch (error) {
    return { at: 'choose', rejected: { app, file, why: oldAppRejection(parsed, error) } };
  }
}

/** Takes the open file in; the stage that says what came. */
async function takeIn(
  api: ApiClient,
  open: Extract<ImportStage, { at: 'preview' | 'oldApp' }>,
): Promise<ImportStage> {
  if (open.at === 'oldApp') {
    const body = { export: open.export, time_zone: timeZone() };
    const result = await api.post<OldAppImportResult>(OLD_APP_IMPORT, body);
    return { at: 'oldAppDone', app: open.app, result };
  }
  const { app, text, picks, unit, includeWalks } = open;
  const result = await api.post<HistoryImportResult>(IMPORT, {
    ...bodyOf(app, text, includeWalks),
    weight_unit: unit,
    picked: Object.fromEntries([...picks].map(([name, { id }]) => [name, id])),
  } satisfies HistoryFile);
  return { at: 'done', app, result };
}

export function useHistoryImport() {
  const { api } = useAuth();
  const notice = useNotice();
  const client = useQueryClient();
  const [stage, setStage] = useState<ImportStage>({ at: 'choose', rejected: null });
  /** The file asked for last: an answer about an earlier one comes too late. */
  const latest = useRef<File | null>(null);

  const open = async (app: SourceApp, file: File) => {
    latest.current = file;
    const reject = (why: Rejection) =>
      latest.current === file && setStage({ at: 'choose', rejected: { app, file, why } });
    if (file.size > MAX_FILE_BYTES) return void reject({ text: tooLargeText, other: null });
    setStage({ at: 'reading', app, file });
    try {
      const next = await readFile(api, app, file);
      if (latest.current === file) setStage(next);
    } catch (error) {
      if (app.format !== 'oldApp') reject(rejectionOf(app, error));
    }
  };

  const change = (next: Partial<OpenFile>) =>
    setStage((now) => (now.at === 'preview' ? { ...now, ...next } : now));

  /** Takes the file's `name` in as `pick`, or as the server found when it is null. */
  const pick = (name: string, choice: Pick | null) => {
    if (stage.at !== 'preview') return;
    const picks = new Map(stage.picks);
    if (choice) picks.set(name, choice);
    else picks.delete(name);
    change({ picks });
  };

  /** Takes the walks in or leaves them out; the server counts what comes in then. */
  const setIncludeWalks = async (includeWalks: boolean) => {
    if (stage.at !== 'preview' || stage.isSaving || stage.isRecounting) return;
    const { app, file, text } = stage;
    change({ includeWalks, isRecounting: true });
    try {
      const preview = await api.post<HistoryPreview>(PREVIEW, bodyOf(app, text, includeWalks));
      if (latest.current === file) change({ preview, isRecounting: false });
    } catch (error) {
      if (latest.current === file) change({ includeWalks: !includeWalks, isRecounting: false });
      notice.error(error);
    }
  };

  const save = async () => {
    if ((stage.at !== 'preview' && stage.at !== 'oldApp') || stage.isSaving) return;
    if (stage.at === 'preview' && stage.isRecounting) return;
    setStage({ ...stage, isSaving: true });
    try {
      setStage(await takeIn(api, stage));
      await client.invalidateQueries();
    } catch (error) {
      setStage({ ...stage, isSaving: false });
      notice.error(error);
    }
  };

  const startOver = () => {
    latest.current = null;
    setStage({ at: 'choose', rejected: null });
  };

  const setUnit = (unit: WeightUnit) => change({ unit });
  return { stage, open, pick, save, startOver, setUnit, setIncludeWalks };
}

export type HistoryImport = ReturnType<typeof useHistoryImport>;
