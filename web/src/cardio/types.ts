import type { components } from '../api/generated/schema';

type Schemas = components['schemas'];

export type CardioCatalogue = Schemas['CardioCatalogue'];
export type CardioActivity = CardioCatalogue['activities'][number];
export type ActivityId = CardioActivity['id'];
export type CardioTemplate = CardioCatalogue['templates'][number]['id'];
export type CardioRequest = Schemas['CardioSessionRequestInput'];
export type CardioSession = Schemas['CardioSession'];
export type CardioBlock = NonNullable<CardioRequest['blocks']>[number];
export type StepBlock = Extract<CardioBlock, { type: 'step' }>;
export type IntervalBlock = Extract<CardioBlock, { type: 'intervals' }>;
export type CardioPart = Schemas['CardioPartInput'];
export type NewBlock = NonNullable<CardioRequest['add']>;
export type PartKind = CardioSession['parts'][number]['kind'];
export type ZonePick = CardioCatalogue['builder']['zones'][number];
export type CardioSettings = Schemas['CardioSettings'];
export type CardioSettingsChange = Schemas['CardioSettingsChangeInput'];
export type CardioWeek = Schemas['CardioWeek'];
export type CardioDetails = Schemas['CardioDetailsInput'];
export type NewCardioSession = Schemas['NewCardioSessionInput'];
