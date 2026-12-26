import type { components } from './generated/schema';

type Schemas = components['schemas'];

export type Problem = Schemas['Problem'];
export type Workout = Schemas['Workout'];
export type WorkoutExercise = Schemas['WorkoutExercise'];
export type LoggedSet = Schemas['LoggedSet'];
export type WorkoutPage = Schemas['WorkoutPage'];
export type Routine = Schemas['Routine'];
export type RoutineFolder = Schemas['RoutineFolder'];
export type Program = Schemas['Program'];
export type ProgramSummary = Schemas['ProgramSummary'];
export type CatalogPlan = Schemas['CatalogPlan'];
export type CatalogPlanDay = Schemas['CatalogPlanDay'];
export type CatalogPlanDetail = Schemas['CatalogPlanDetail'];
export type CatalogPlanAdded = Schemas['CatalogPlanAdded'];
/** A newer version of a ready-made program than the lifter's copy is, and what it changes. */
export type AvailableProgramUpdate = Schemas['AvailableProgramUpdate'];
export type ProgramUpdate = Schemas['ProgramUpdate'];
export type PlanChange = Schemas['PlanChange'];
export type PlanLoad = Schemas['PlanLoad'];
export type Exercise = Schemas['Exercise'];
export type CatalogExercise = Schemas['PicturedExercise'];
export type ExerciseDetail = Schemas['ExerciseDetail'];
export type PlannedSession = Schemas['PlannedSession'];
export type WeekPlan = Schemas['WeekPlan'];
export type BodyRecovery = Schemas['BodyRecovery'];
export type WeekPlanDay = Schemas['WeekPlanDay'];
export type WeekPlanItem = Schemas['WeekPlanItem'];
export type SmartProposal = Schemas['SmartProposal'];
/** Whether cardio is still needed today, and the session for it. */
export type CardioToday = Schemas['CardioToday'];
export type SuggestedCardio = Schemas['SuggestedCardio'];
export type SmartWorkout = Schemas['SmartWorkout'];
export type SmartLift = Schemas['SmartLift'];
export type SmartPlan = Schemas['SmartPlan'];
export type SmartWish = Schemas['SmartWishInput'];
export type SmartChange = Schemas['SmartChangeInput'];
export type SmartSubstitutes = Schemas['SmartSubstitutes'];
export type AdaptedDay = Schemas['AdaptedDay'];
export type WeekPlanTotals = Schemas['WeekPlanTotals'];
export type WeekPlanProposal = Schemas['WeekPlanProposal'];
export type RoutineWeek = Schemas['RoutineWeek'];
export type RoutineWeekDay = Schemas['RoutineWeekDay'];
export type TrainingProfile = Schemas['TrainingProfile'];
export type WeighIn = Schemas['WeighIn'];
export type BodyMeasurement = Schemas['BodyMeasurement'];
export type WellnessDay = Schemas['WellnessDay'];
export type WellnessScores = Schemas['WellnessScores'];
export type ReadinessDetails = Schemas['WellnessReadinessDetails'];
export type SleepDetails = Schemas['WellnessSleepDetails'];
export type StrainDetails = Schemas['WellnessStrain'];
export type LoadDetails = Schemas['WellnessLoad'];
export type EnergyDetails = Schemas['WellnessEnergy'];
export type MarkerDetails = Schemas['WellnessMarker'];
export type AgeDetails = Schemas['WellnessAge'];
export type Tonight = Schemas['Tonight'];
export type CheckInAnswers = Schemas['CheckInAnswersInput'];
/** What the day's Readiness asks of the plan and what the lifter answered. */
export type ReadinessToday = Schemas['ReadinessToday'];
export type TodayPlan = Schemas['TodayPlan'];
export type Gym = Schemas['Gym'];
export type ApiKey = Schemas['ApiKey'];
export type CreatedApiKey = Schemas['CreatedApiKey'];
/** What an app that wants to connect asks for, and an app that is connected (ADR 0008). */
export type OAuthConsent = Schemas['OAuthConsent'];
export type ConnectedApp = Schemas['ConnectedApp'];
export type AccountDeletion = Schemas['AccountDeletion'];
export type SyncOverview = Schemas['SyncOverview'];
export type ExerciseHistory = Schemas['ExerciseHistory'];
export type RecordsSummary = Schemas['RecordsSummary'];
export type WeeklyVolume = Schemas['WeeklyVolume'];
export type PlanVolume = Schemas['PlanVolume'];
export type PlanWeekVolume = PlanVolume['weeks'][number];
export type PlanCheck = Schemas['PlanCheck'];
export type PlanFinding = Schemas['PlanFinding'];
export type PlanCheckWeek = Schemas['PlanCheckWeek'];
export type WeeklyCardio = Schemas['WeeklyCardio'];
export type PlannedSetDocument = Schemas['PlannedSetDocument'];
export type SlotDocument = Schemas['SlotDocument'];
export type EasedPlan = Schemas['EasedPlan'];
export type RoutineDocument = Schemas['RoutineDocument'];
export type ProgramDocument = Schemas['ProgramDocument'];
export type ProgramWeekDocument = Schemas['ProgramWeekDocument'];
export type PlannedSessionDocument = Schemas['PlannedSessionDocument'];
export type CoachingPerson = Schemas['CoachingPerson'];
export type CoachProfile = Schemas['CoachProfile'];
export type ActiveCoach = Schemas['ActiveCoach'];
export type CoachRelationship = Schemas['CoachRelationship'];
export type CoachInvite = Schemas['CoachInvite'];
export type CreatedCoachInvite = Schemas['CreatedCoachInvite'];
export type CoachInvitePreview = Schemas['CoachInvitePreview'];
export type CoachInviteAccepted = Schemas['CoachInviteAccepted'];
export type CoachNotification = Schemas['CoachNotification'];
export type CoachNotificationList = Schemas['CoachNotificationList'];
export type Instance = Schemas['Instance'];
export type AccountCapabilities = Schemas['AccountCapabilities'];
export type Capability = Schemas['Capability'];
export type CapabilityName = Capability['name'];
export type Share = Schemas['Share'];
export type PlanSummary = Schemas['PlanSummary'];
export type PublicShare = Schemas['PublicShare'];
export type PublicShareSummary = Schemas['PublicShareSummary'];
export type PublicExercise = Schemas['PublicExercise'];
export type PlanFile = Schemas['PlanFile'];
export type PlanImportResult = Schemas['PlanImportResult'];

export type CollectionName = SyncOverview['collections'][number]['collection'];
export type CollectionOverview = SyncOverview['collections'][number];

export interface ApiErrorBody {
  code?: string;
  title?: string;
  status?: number;
  request_id?: string;
  /** With `capability_required`: what the account may not use on this server. */
  capability?: string;
  /** With it, from a server that says more: the page where the account sees what it has. */
  help_url?: string;
  /** With `history_missing_column`: the column, and the app the file looks to be from. */
  column?: string;
  looks_like?: HistoryFormat;
  /** With `history_too_long`. */
  max_rows?: number;
}

/** What a file of another app would bring into the log, and what taking it in wrote. */
export type HistoryPreview = Schemas['HistoryPreview'];
export type HistoryFile = Schemas['HistoryFileInput'];
export type HistoryFormat = HistoryPreview['format'];
export type HistoryImportResult = Schemas['HistoryImportResult'];
export type OldAppPreview = Schemas['OldAppPreview'];
export type OldAppImportResult = Schemas['OldAppImportResult'];
export type ImportedName = Schemas['ImportedName'];
export type HistoryDeletion = Schemas['HistoryDeletion'];
export type DataDeletion = Schemas['DataDeletion'];
export type WellnessDeletion = Schemas['WellnessDeletion'];

export type JsonValue =
  string | number | boolean | null | JsonValue[] | { [key: string]: JsonValue };
export type DayNote = Schemas['DayNote'];
export type CoachOverview = Schemas['CoachOverview'];
export type CoachClientSummary = Schemas['CoachClientSummary'];
export type CoachFeedEvent = Schemas['CoachFeedEvent'];
export type CoachClientCalendar = Schemas['CoachClientCalendar'];
export type CoachClientNote = Schemas['CoachClientNote'];
export type ProgramRunView = Schemas['ProgramRunView'];
/** What was done of an exercise the last time. */
export type LastTime = Schemas['LastTime'];

export type RunDays = Schemas['RunDays'];
export type WorkoutRecords = Schemas['WorkoutRecords'];
export type ProgramWeekView = Schemas['ProgramWeekView'];
export type RunDay = Schemas['RunDay'];
export type RunDayRef = Schemas['RunDayRef'];
export type WeekLeftover = Schemas['WeekLeftover'];
/** What a skip gives back: the run's days and the days it skipped, for an undo. */
export type RunDaysSkipped = RunDays & { skipped: { week_number: number; day_id: string }[] };
export type CoachAssignResult = Schemas['CoachAssignResult'];
export type RecentTraining = Schemas['RecentTraining'];
export type StatsPeriod = Schemas['TrainingOverTime']['period'];
export type TrainingOverTime = Schemas['TrainingOverTime'];
export type TrainingTotals = TrainingOverTime['totals'];
export type TrainingBucket = TrainingOverTime['series'][number];
export type TrainingProgress = Schemas['TrainingProgress'];
export type TrainingInsight = Schemas['TrainingInsight'];
export type StrengthTrend = Schemas['StrengthTrend'];
export type ActivityYear = Schemas['ActivityYear'];
export type RepLoads = Schemas['RepLoads'];
export type MusclesOverTime = Schemas['MusclesOverTime'];
export type MuscleRow = MusclesOverTime['muscles'][number];
export type MuscleOverTime = Schemas['MuscleOverTime'];
export type ExercisesOverTime = Schemas['ExercisesOverTime'];
export type ExerciseRow = ExercisesOverTime['exercises'][number];
export type ExerciseProgress = Schemas['ExerciseProgress'];
export type ExerciseSession = ExerciseProgress['sessions'][number];
/** How a guided cardio session kept to its range. */
export type GuidedResult = Schemas['GuidedResult'];
export type RecordEvents = Schemas['RecordEvents'];
export type RecordEvent = RecordEvents['events'][number];
export type RecordKind = RecordEvent['kind'];
export type CardioOverTime = Schemas['CardioOverTime'];
export type CardioModality = CardioOverTime['modalities'][number];
export type BodyWeightTrend = Schemas['BodyWeightTrend'];
export type BodyMeasurementTrend = Schemas['BodyMeasurementTrend'];
export type MeasureSeries = BodyMeasurementTrend['series'][number];
/** A workout laid out to be trained (`GET /v1/workouts/:id/sheet`). */
export type LiveWorkout = Schemas['LiveWorkout'];
export type LiveExercise = Schemas['LiveExercise'];
export type CardioGuide = Schemas['CardioGuide'];
export type LiveSet = Schemas['LiveSet'];
export type SetValues = Schemas['SetValues'];
/** What an exercise of a workout can be swapped for (`GET /v1/workouts/:id/alternatives`). */
export type ExerciseAlternatives = Schemas['ExerciseAlternatives'];
export type ExerciseAlternative = Schemas['ExerciseAlternative'];
/** What a workout came to (`GET /v1/workouts/:id/summary`). */
export type WorkoutSummary = Schemas['WorkoutSummary'];
/** A note of the lifter on an exercise. */
export type ExerciseNote = Schemas['ExerciseNote'];
export type WorkoutRecord = Schemas['WorkoutRecord'];
/** One change of a workout in progress, by the place it is made at. */
export type SheetChange = Schemas['SheetChangeInput'];
export type GymWeights = Schemas['GymWeights'];
export type GymNow = Schemas['GymNow'];
export type GettingStarted = Schemas['GettingStarted'];
export type EquipmentCatalogue = Schemas['EquipmentCatalogue'];
export type ExercisesOutOfReach = Schemas['ExercisesOutOfReach'];
