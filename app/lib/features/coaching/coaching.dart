/// The lifter's side of coaching (docs/adr/0001-coaching-links.md): while a
/// coach manages the plan, the app says so where the plan would be edited
/// and offers no editing there.
library;

export 'coach_plan_notices.dart' show CoachPlanNotices;
export 'managed_plan.dart'
    show ManagedPlanNote, ManagedPlanScreen, watchPlanManager;
