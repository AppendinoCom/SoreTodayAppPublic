import { AuthorizePage } from '../features/connect/authorize/AuthorizePage';
import { ConnectPage } from '../features/connect/ConnectPage';
import { DevelopersPage } from '../features/developers/DevelopersPage';
import { DataPage, DeleteDataSection, ImportExportSection } from '../features/data/DataSections';
import { ImportPage } from '../features/data/ImportPage';
import { SetupImport } from '../features/data/SetupImport';
import { RecordsPage } from '../features/exercises/RecordsPage';
import { ExercisePage } from '../features/exercises/ExercisePage';
import { ExerciseList } from '../features/exercises/ExerciseList';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { useEffect, useState } from 'react';
import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom';
import { ApiProblem } from '../api/client';
import { AuthProvider, useAuth } from '../auth/AuthProvider';
import { LoginPage } from '../auth/LoginPage';
import { takeReturnTo } from '../auth/returnTo';
import { BodyPage } from '../features/body/BodyPage';
import { ClientScope } from '../coaching/ClientScope';
import { CoachPage } from '../features/coaching/CoachPage';
import { ClientPage } from '../features/coaching/clients/ClientPage';
import { InvitePage } from '../features/coaching/InvitePage';
import { GymEditorPage } from '../features/gyms/GymEditorPage';
import { PlanCheckPage } from '../features/plan-check/PlanCheckPage';
import { PlanItemPage } from '../features/plan/PlanItemPage';
import { WeeklyPlanPage } from '../features/plan/WeeklyPlanPage';
import { LivePage } from '../features/live/LivePage';
import { ProfilePage } from '../features/profile/ProfilePage';
import { ProgramPlanPage } from '../features/programs/ProgramPlanPage';
import { ProgramUpdatePage } from '../features/programs/update/ProgramUpdatePage';
import { ProgramEditorPage } from '../features/programs/ProgramEditorPage';
import { ProgramsPage } from '../features/programs/ProgramsPage';
import { ActivityPage } from '../features/progress/ActivityPage';
import { CardioPage } from '../features/progress/CardioPage';
import { MusclePage } from '../features/progress/MusclePage';
import { MusclesPage } from '../features/progress/MusclesPage';
import { ProgressPage } from '../features/progress/ProgressPage';
import { hostedWeb } from '../hosted';
import { RoutinePlanPage } from '../features/routines/RoutinePlanPage';
import { RoutineEditorPage } from '../features/routines/RoutineEditorPage';
import { ReadyMadePage } from '../features/ready-made/ReadyMadePage';
import { ReadyPlanPage } from '../features/ready-made/ReadyPlanPage';
import { RoutinesPage } from '../features/routines/RoutinesPage';
import { LibraryPage } from '../features/sharing/LibraryPage';
import { MySharesPage } from '../features/sharing/MySharesPage';
import { SharedPlanPage } from '../features/sharing/SharedPlanPage';
import { CardioTodayPage } from '../features/smart/cardio/CardioTodayPage';
import { SmartPage } from '../features/smart/SmartPage';
import { SetupPage } from '../features/start/SetupPage';
import { SyncPage, SyncSection } from '../features/sync/SyncPage';
import { TodayPage } from '../features/today/TodayPage';
import { MarkerPage } from '../features/wellness/MarkerPage';
import { WellnessPage } from '../features/wellness/WellnessPage';
import { ClientWorkoutPage } from '../features/workouts/ClientWorkoutPage';
import { WorkoutDetailPage } from '../features/workouts/WorkoutDetailPage';
import { PreferencesProvider } from '../prefs/PreferencesProvider';
import { NoticeProvider } from '../ui/Notice';
import { PageLoader } from '../ui/States';
import { AppShell } from './AppShell';
import { AuthCallbackPage } from './AuthCallbackPage';
import { RequireAuth } from './RequireAuth';
import { ThemeProvider } from './ThemeProvider';
import { WorkoutsLayout } from './WorkoutsLayout';

function shouldRetry(failureCount: number, error: unknown): boolean {
  if (error instanceof ApiProblem && error.status >= 400 && error.status < 500) return false;
  return failureCount < 1;
}

const queryClient = new QueryClient({
  defaultOptions: {
    queries: { retry: shouldRetry, refetchOnWindowFocus: false, staleTime: 5_000 },
    mutations: { retry: false },
  },
});

function PublicOnly({ children }: { children: React.ReactNode }) {
  const { ready, session } = useAuth();
  const [returnTo, setReturnTo] = useState<string | null>(null);
  useEffect(() => {
    if (ready && session) setReturnTo(takeReturnTo());
  }, [ready, session]);
  if (!ready) return <PageLoader />;
  if (session) return returnTo === null ? <PageLoader /> : <Navigate to={returnTo} replace />;
  return <>{children}</>;
}

function WorkoutsRoutes() {
  return (
    <Route path="workouts" element={<WorkoutsLayout />}>
      <Route index element={<Navigate to="programs" replace />} />
      <Route path="programs" element={<ProgramsPage />} />
      <Route path="programs/new" element={<ProgramEditorPage />} />
      <Route path="programs/:id" element={<ProgramEditorPage />} />
      <Route path="programs/:id/plan" element={<ProgramPlanPage />} />
      <Route path="programs/:id/update" element={<ProgramUpdatePage />} />
      <Route path="programs/:id/check" element={<PlanCheckPage kind="program" />} />
      <Route path="routines" element={<RoutinesPage />} />
      <Route path="routines/new" element={<RoutineEditorPage />} />
      <Route path="routines/:id" element={<RoutineEditorPage />} />
      <Route path="routines/:id/plan" element={<RoutinePlanPage />} />
      <Route path="routines/:id/check" element={<PlanCheckPage kind="routine" />} />
      <Route path="ready-made" element={<ReadyMadePage />} />
      <Route path="ready-made/:id" element={<ReadyPlanPage />} />
      <Route path="plan" element={<WeeklyPlanPage />} />
      <Route path="plan/check" element={<PlanCheckPage kind="week" />} />
      <Route path="plan/new" element={<PlanItemPage />} />
      <Route path="plan/:id" element={<PlanItemPage />} />
      <Route path="smart" element={<SmartPage />} />
      <Route path="cardio" element={<CardioTodayPage />} />
      <Route path="shared" element={<MySharesPage />} />
    </Route>
  );
}

const dataPage = <DataPage />;

/** The settings hold what the sync and data features own; only here do they meet. */
const settingsPage = (
  <ProfilePage
    server={{
      sync: <SyncSection />,
      data: <ImportExportSection />,
      delete: <DeleteDataSection />,
    }}
    phonePages={{ sync: <SyncPage />, data: dataPage, delete: dataPage }}
  />
);

function SettingsRoutes() {
  return (
    <Route path="profile">
      <Route path=":section?" element={settingsPage} />
      <Route path="api" element={<Navigate to="/developers" replace />} />
      <Route path="backup" element={<Navigate to="/profile/data" replace />} />
      <Route path="import" element={<ImportPage />} />
      <Route path="gym/new" element={<GymEditorPage />} />
      <Route path="gym/:gymId" element={<GymEditorPage />} />
    </Route>
  );
}

function CoachingRoutes() {
  return (
    <>
      <Route path="coaching" element={<CoachPage />} />
      <Route path="coaching/clients/:clientId" element={<ClientPage />} />
      <Route path="coaching/clients/:clientId" element={<ClientScope />}>
        <Route path="workouts/:id" element={<ClientWorkoutPage />} />
        <Route path="plan/new" element={<PlanItemPage />} />
        <Route path="plan/:id" element={<PlanItemPage />} />
      </Route>
      <Route path="invite/:token" element={<InvitePage />} />
    </>
  );
}

/** Addresses the portal had before; links to them are in mails and bookmarks. */
function OldAddresses() {
  return (
    <>
      <Route path="/calendar" element={<Navigate to="/workouts/plan" replace />} />
      <Route path="/history" element={<Navigate to="/progress?view=history" replace />} />
      <Route path="/exercises" element={<Navigate to="/progress?view=exercises" replace />} />
      <Route path="/records" element={<Navigate to="/progress/records" replace />} />
      <Route path="/settings" element={<Navigate to="/profile" replace />} />
    </>
  );
}

/** Pages without the portal around them: signing in, letting an app in, and what anyone may read. */
function OutsideShell() {
  return (
    <>
      <Route
        path="/login"
        element={
          <PublicOnly>
            <LoginPage />
          </PublicOnly>
        }
      />
      <Route path="/auth/callback" element={<AuthCallbackPage />} />
      <Route path="/p/:slug" element={<SharedPlanPage />} />
      <Route path="/library" element={<LibraryPage />} />
      <Route
        path="/authorize"
        element={
          <RequireAuth>
            <AuthorizePage />
          </RequireAuth>
        }
      />
    </>
  );
}

function AppRoutes() {
  return (
    <Routes>
      {OutsideShell()}
      <Route
        element={
          <RequireAuth>
            <PreferencesProvider>
              <AppShell />
            </PreferencesProvider>
          </RequireAuth>
        }
      >
        <Route index element={<TodayPage />} />
        <Route path="setup" element={<SetupPage Importer={SetupImport} />} />
        {WorkoutsRoutes()}
        <Route path="progress" element={<ProgressPage exercises={<ExerciseList />} />} />
        <Route path="progress/history/:id" element={<WorkoutDetailPage />} />
        <Route path="workout/:id" element={<LivePage />} />
        <Route path="progress/exercises/:id" element={<ExercisePage />} />
        <Route path="progress/records" element={<RecordsPage />} />
        <Route path="progress/muscles" element={<MusclesPage />} />
        <Route path="progress/muscles/:muscle" element={<MusclePage />} />
        <Route path="progress/activity" element={<ActivityPage />} />
        <Route path="progress/cardio" element={<CardioPage />} />
        <Route path="wellness" element={<WellnessPage />} />
        <Route path="wellness/:marker" element={<MarkerPage />} />
        <Route path="body" element={<BodyPage />} />
        <Route path="connect" element={<ConnectPage />} />
        <Route path="developers" element={<DevelopersPage />} />
        {CoachingRoutes()}
        {SettingsRoutes()}
        {hostedWeb.pages.map(({ path, element }) => (
          <Route key={path} path={path} element={element} />
        ))}
        <Route path="sync" element={<Navigate to="/profile/sync" replace />} />
        <Route path="programs" element={<Navigate to="/workouts/programs" replace />} />
        <Route path="programs/:id" element={<Navigate to="/workouts/programs" replace />} />
        <Route path="routines" element={<Navigate to="/workouts/routines" replace />} />
        <Route path="routines/:id" element={<Navigate to="/workouts/routines" replace />} />
        <Route path="plan" element={<Navigate to="/workouts/plan" replace />} />
      </Route>
      {OldAddresses()}
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
}

export function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <AuthProvider>
        <ThemeProvider>
          <NoticeProvider>
            <BrowserRouter>
              <AppRoutes />
            </BrowserRouter>
          </NoticeProvider>
        </ThemeProvider>
      </AuthProvider>
    </QueryClientProvider>
  );
}
