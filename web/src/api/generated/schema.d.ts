export interface paths {
  '/health': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Liveness and the database connection */
    get: operations['health'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/sync/push': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Send changed rows; the server keeps the latest write of each row */
    post: operations['syncPush'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/sync/erase': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Erases the content of what is already deleted, after a lifter deleted their history or wellness data on a device; live rows stay */
    post: operations['syncErase'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/sync/overview': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** What the server holds: live rows and the latest write of each collection */
    get: operations['syncOverview'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/sync/pull': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Rows changed since the cursor, oldest change first */
    get: operations['syncPull'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/workouts': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Workouts with their exercises and sets, latest first */
    get: operations['listWorkouts'];
    put?: never;
    /**
     * Start a workout: free, from a routine, a day of the active program, or a past one
     * @description A program day with an unfinished workout is gone on with: that workout is answered. So is the workout with the given `id` when it is there already.
     */
    post: operations['startWorkout'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/workouts/{id}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** One workout with its exercises and sets */
    get: operations['getWorkout'];
    put?: never;
    post?: never;
    /** Delete a workout with everything logged in it */
    delete: operations['deleteWorkout'];
    options?: never;
    head?: never;
    /** Change the name or times of a workout */
    patch: operations['changeWorkout'];
    trace?: never;
  };
  '/v1/workouts/{id}/finish': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Finish a workout, now or at the given moment */
    post: operations['finishWorkout'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/workouts/{id}/pause': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Pause a workout: its clock stops until it is resumed */
    post: operations['pauseWorkout'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/workouts/{id}/resume': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Resume a paused workout; its time leaves the pause out */
    post: operations['resumeWorkout'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/workouts/{id}/sets': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Log a set; the exercise joins the workout with its first set */
    post: operations['logSet'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/sets/{id}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    post?: never;
    /** Remove a logged set; later sets of its kind move up */
    delete: operations['removeSet'];
    options?: never;
    head?: never;
    /** Change a logged set; fields left out stay, null clears one */
    patch: operations['changeSet'];
    trace?: never;
  };
  '/v1/workouts/running': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The unfinished workout started in the last 12 hours, on any device */
    get: operations['getRunningWorkout'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/workouts/{id}/sheet': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** A workout laid out to be trained: its plan, every set, what was done last time */
    get: operations['getWorkoutSheet'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/workouts/{id}/sheet/changes': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /**
     * Log, add, remove or skip sets and exercises of a workout, by their place in it
     * @description Changes are applied in order, all or none. Each says what the workout should be like afterwards, so sending one again after a lost answer changes nothing.
     */
    post: operations['changeWorkoutSheet'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/workouts/{id}/alternatives': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** What to do in a slot of a workout instead of its exercise, by plan and by gym */
    get: operations['getExerciseAlternatives'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/workouts/{id}/summary': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** What a workout came to: totals, records, sets per muscle, the time before */
    get: operations['getWorkoutSummary'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/workouts/{id}/routine': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    /** Bring the routine a workout was trained from up to what was done in it */
    put: operations['updateRoutineFromWorkout'];
    /** Keep a workout outside a program as a new routine */
    post: operations['saveWorkoutAsRoutine'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/exercises/last-time': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The sets of the last workout each of the exercises was logged in; one never logged is left out */
    get: operations['lastTimeOfExercises'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/routines': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The lifter's routines outside programs, in their order */
    get: operations['listRoutines'];
    put?: never;
    /** Create a routine; it goes to the end of the list */
    post: operations['createRoutine'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/routines/{id}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** One routine */
    get: operations['getRoutine'];
    put?: never;
    post?: never;
    /** Delete a routine; workouts started from it keep their copy of the plan */
    delete: operations['deleteRoutine'];
    options?: never;
    head?: never;
    /** Change a routine: name, slots (replaced whole), progression, place in the list or folder */
    patch: operations['changeRoutine'];
    trace?: never;
  };
  '/v1/routine-folders': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The folders of the lifter's routines, in their order, with their routines */
    get: operations['listRoutineFolders'];
    put?: never;
    /** Create a routine folder; it goes after the others */
    post: operations['createRoutineFolder'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/routine-folders/{id}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** One routine folder */
    get: operations['getRoutineFolder'];
    put?: never;
    post?: never;
    /** Delete a routine folder; its routines stay, in no folder */
    delete: operations['deleteRoutineFolder'];
    options?: never;
    head?: never;
    /** Rename a routine folder or move it among the folders */
    patch: operations['changeRoutineFolder'];
    trace?: never;
  };
  '/v1/routines/order': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    /** Put the folders and the routines in order, moving routines between folders; what is left out stays after the rest */
    put: operations['arrangeRoutines'];
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/catalog/plans': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Ready-made programs, folders of routines and starter routines, and which of them the lifter has */
    get: operations['listCatalogPlans'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/catalog/plans/{id}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** One ready-made plan with the days of one of its weeks */
    get: operations['getCatalogPlan'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/catalog/plans/{id}/add': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /**
     * Make a ready-made plan, or one routine of a folder, the lifter's own
     * @description A program is added under its own id and once; asking again changes nothing and answers 200 with `already_owned`. A lifter who follows no program starts it at once. A folder, a starter program and a starter routine are added as a copy each time. Exercises the lifter has stay as they are, their notes too.
     */
    post: operations['addCatalogPlan'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/catalog/updates': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The ready-made programs of the lifter a newer version is there for */
    get: operations['listProgramUpdates'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/programs/{id}/update': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** What the newer version would change in the lifter's copy of a program */
    get: operations['previewProgramUpdate'];
    put?: never;
    /**
     * Bring the newer version of a ready-made program in, with all or some of it
     * @description Logged workouts, the lifter's notes, videos and swaps stay. Answers 409 `loses_edits` when the lifter's own changes would now be lost and they did not agree to that.
     */
    post: operations['updateProgram'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/programs': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The lifter's programs with where they stand in each */
    get: operations['listPrograms'];
    put?: never;
    /** Create a program; its document carries the id */
    post: operations['createProgram'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/programs/{id}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** One program: its document, the original, the run and the lifter's changes */
    get: operations['getProgram'];
    put?: never;
    post?: never;
    /**
     * Delete a program with its run and changes; workouts keep their own copy
     * @description Answers 409 `program_is_active` for the program being followed: stop it first.
     */
    delete: operations['deleteProgram'];
    options?: never;
    head?: never;
    /**
     * Change a program: rename it or replace its whole document
     * @description A day with a workout stays in the program (`trained_day`) and a week trained in the current cycle keeps its number (`trained_week`), so the log stays with them.
     */
    patch: operations['changeProgram'];
    trace?: never;
  };
  '/v1/programs/{id}/weeks/{week}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** One week of a program: its days as the lifter trains them, their changes included */
    get: operations['getProgramWeek'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/exercises': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The lifter's own exercises and the ones they changed; the bundled library is in the app */
    get: operations['listExercises'];
    put?: never;
    /** Create an exercise of your own, to use in routines and workouts */
    post: operations['createExercise'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/exercises/search': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Find exercises by name, muscle or equipment among the lifter's and the bundled library's */
    get: operations['searchExercises'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/exercises/catalog': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Every exercise the lifter can pick: their own over the bundled library's */
    get: operations['listExerciseCatalog'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/exercises/{id}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** One exercise with its steps and where its progress counts from; of the library too */
    get: operations['getExercise'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    /** Change or archive an exercise of your own; any other takes only another `video_url` */
    patch: operations['changeExercise'];
    trace?: never;
  };
  '/v1/exercises/{id}/loads': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** What to load for 1 to 12 reps of an exercise at a one-rep max, by the gym trained at, the plates and the step of the settings */
    get: operations['loadsForReps'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/exercises/{id}/library': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    /** Say which library exercise an own or a program one is: its picture, steps and what it lacks come from there */
    put: operations['pairExercise'];
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/exercises/{id}/reference': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    /** Count the workouts of an exercise for tips from a moment on, or all of them */
    put: operations['setProgressReference'];
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/exercises/{id}/notes': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Your notes on an exercise; the first is the one a workout shows */
    get: operations['listExerciseNotes'];
    put?: never;
    /** Write a note on an exercise; it goes first */
    post: operations['addExerciseNote'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/exercises/{id}/notes/order': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    /** Put your notes on an exercise in another order */
    put: operations['orderExerciseNotes'];
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/exercises/{id}/notes/{noteId}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    post?: never;
    /** Delete a note on an exercise */
    delete: operations['deleteExerciseNote'];
    options?: never;
    head?: never;
    /** Rewrite a note on an exercise */
    patch: operations['updateExerciseNote'];
    trace?: never;
  };
  '/v1/exercises/{id}/history': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Records of an exercise and its sessions, latest first; warm-ups do not count */
    get: operations['exerciseHistory'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/stats/records': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The bests of every exercise the lifter has one at, the newest record first; warm-ups do not count */
    get: operations['recordsSummary'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/stats/weekly-volume': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /**
     * Sets per muscle and week of the lifter's calendar, as the app counts them
     * @description The app’s muscle volume: warm-ups count nothing, and neither does a set that covers a distance (a run or a row trains no muscle set by set) or a muscle name the app does not know. Clients show `sets`; they do not compute it again.
     */
    get: operations['weeklyVolume'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/stats/weekly-cardio': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /**
     * Cardio time and distance per exercise and week of the lifter's calendar
     * @description An exercise counts as cardio in a workout when a work set of it covers a distance. Warm-ups count nothing.
     */
    get: operations['weeklyCardio'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/stats/recent': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Workouts, work sets and records of the last days of the lifter's calendar */
    get: operations['recentTraining'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/stats/plan-volume': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /**
     * Sets per muscle and length of the days a program document asks for, week by week
     * @description Reads the document in the body and stores nothing, so an editor can ask about a draft. Sets are counted by the rule of the weekly volume of the log.
     */
    post: operations['planVolume'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/stats/training': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /**
     * Workouts, time, sets, volume, records and plan adherence over a period
     * @description Counts by the rules of the app. The period is whole weeks up to today and is compared with as many days right before it.
     */
    get: operations['trainingOverTime'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/stats/progress': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /**
     * Whether the lifter progresses toward their goal, and what stands out
     * @description The verdict, the key lifts and the muscles compare the last four weeks with the four before, as the app does; the insights are about the period.
     */
    get: operations['trainingProgress'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/stats/activity': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The training days of a year, each shaded by its work sets */
    get: operations['activityYear'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/stats/muscles': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /**
     * Sets, frequency, recovery and progress of every muscle, against the program too
     * @description Counts by the rules of the app. The period is whole weeks up to today and is compared with as many days right before it.
     */
    get: operations['musclesOverTime'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/stats/recovery': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /**
     * How fresh the legs, the pushing and the pulling muscles are right now
     * @description By the rules of the app: from what the last two weeks of the log worked.
     */
    get: operations['bodyRecovery'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/stats/muscles/{muscle}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /**
     * One muscle and the exercises and workouts its sets came from
     * @description Counts by the rules of the app. The period is whole weeks up to today and is compared with as many days right before it.
     */
    get: operations['muscleOverTime'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/stats/exercises': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /**
     * Every exercise of the log with its sessions, best set and change in a period
     * @description Counts by the rules of the app. The period is whole weeks up to today and is compared with as many days right before it.
     */
    get: operations['exercisesOverTime'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/stats/exercises/{id}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Every session of an exercise with its sets, its records and how it moves */
    get: operations['exerciseProgress'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/stats/record-events': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Every record that fell in a period and what it beat, newest first */
    get: operations['recordEvents'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/stats/workout-records': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** How many records each workout set, for a list of workouts */
    get: operations['workoutRecords'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/stats/cardio': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /**
     * Cardio of a period: time, distance and zones over time, and each activity
     * @description Counts by the rules of the app. The period is whole weeks up to today and is compared with as many days right before it.
     */
    get: operations['cardioOverTime'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/body-weights/trend': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Body weight over a period: moving average, changes, range and the way to the goal */
    get: operations['bodyWeightTrend'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/body-measurements/trend': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Every kind of body measurement over time, with its changes, and body composition */
    get: operations['bodyMeasurementTrend'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/plan/today': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** What to train on a day: the program day up next and the routine of the standing week */
    get: operations['planToday'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/plan-check': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /**
     * How the plan the lifter follows measures up against their goal
     * @description Graded by the goal and experience of the training profile, the time for a session once there is one, and the plan itself: sets per muscle, days, movements, reps, session size and time, progression and lighter weeks. The app's plan check, in its words.
     */
    get: operations['checkCurrentPlan'];
    put?: never;
    /**
     * How a program or a routine nobody saved yet measures up
     * @description Graded by the goal and experience of the training profile, the time for a session once there is one, and the plan itself: sets per muscle, days, movements, reps, session size and time, progression and lighter weeks. The app's plan check, in its words.
     */
    post: operations['checkPlanDraft'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/routine-week/check': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /**
     * How the lifter's week of routines measures up against their goal
     * @description Graded by the goal and experience of the training profile, the time for a session once there is one, and the plan itself: sets per muscle, days, movements, reps, session size and time, progression and lighter weeks. The app's plan check, in its words.
     */
    get: operations['checkRoutineWeek'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/programs/{id}/check': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /**
     * How a program measures up against the lifter's goal
     * @description Graded by the goal and experience of the training profile, the time for a session once there is one, and the plan itself: sets per muscle, days, movements, reps, session size and time, progression and lighter weeks. The app's plan check, in its words.
     */
    get: operations['checkProgram'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/routines/{id}/check': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /**
     * What one session of a routine can say: sets per muscle, its size and time
     * @description Graded by the goal and experience of the training profile, the time for a session once there is one, and the plan itself: sets per muscle, days, movements, reps, session size and time, progression and lighter weeks. The app's plan check, in its words.
     */
    get: operations['checkRoutine'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/planned-sessions': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The weekly plan: strength sessions, cardio sessions and rest days by day, each day in its order */
    get: operations['listPlannedSessions'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/planned-sessions/{id}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** One item of the weekly plan */
    get: operations['getPlannedSession'];
    /** Plan a strength or cardio session or a rest day on a day, or replace the item */
    put: operations['putPlannedSession'];
    post?: never;
    /** Take an item off the weekly plan */
    delete: operations['deletePlannedSession'];
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/week-plan': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** A week of lifting, cardio and rest: what is planned, where each item stands and what the planner proposes for the rest of this week */
    get: operations['getWeekPlan'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/week-plan/accept': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Keep the planner's proposal for the rest of this week, or plan the rest of an accepted week again; the lifter's own items stay */
    post: operations['acceptWeekPlan'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/week-plan/changes': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Move or remove an item of this week, or swap two of its days */
    post: operations['changeWeekPlan'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/week-plan/proposals': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Take what an activity that matters proposes about a program day, decline it, or take the answer back */
    post: operations['answerWeekPlanProposal'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/smart-workout': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /**
     * Put a workout together for the gym, the time, the goal, recovery and the week; nothing is written
     * @description The same wish on the same day gives the same workout; `shuffles` asks for another one. When today is already covered the workout is for the next lifting day, unless `again_today`.
     */
    post: operations['proposeSmartWorkout'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/smart-workout/changes': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** A proposed workout with one thing changed; nothing is written */
    post: operations['changeSmartWorkout'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/smart-workout/substitutes': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** What could stand in for an exercise of a proposed workout, best first */
    post: operations['listSmartWorkoutSubstitutes'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/smart-workout/start': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Start a proposed workout as it stands */
    post: operations['startSmartWorkout'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/smart-workout/routine': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Keep a proposed workout as a routine */
    post: operations['saveSmartWorkout'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/smart-workout/cardio': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /**
     * Whether cardio is still needed today, and the session for it with its paces
     * @description Once today is covered it has the session of the next cardio day and what more today would be. Start one with POST /v1/workouts and `cardio`.
     */
    get: operations['getCardioToday'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/smart-workout/program-day': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The program day up next made fit for the gym: the same sets, other exercises */
    get: operations['getAdaptedProgramDay'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/smart-workout/program-day/start': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /**
     * Start a program day with other exercises in some of its slots, this once
     * @description The program itself stays as it is. The day of a paused program becomes a workout of its own, so the program does not move.
     */
    post: operations['startAdaptedProgramDay'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/routine-week': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The lifter's own week of routines: every week, and this one with its moves */
    get: operations['getRoutineWeek'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/routine-week/weekdays/{weekday}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    /** Put a routine on a weekday of every week, or make it a rest day */
    put: operations['setRoutineWeekday'];
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/routine-week/moves': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Move the workout of a day of this week to another day; only this week changes */
    post: operations['moveRoutineDay'];
    /** Undo this week's moves */
    delete: operations['undoRoutineMoves'];
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/cardio/catalogue': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The ways to do cardio, the templates of a session and what its blocks can be */
    get: operations['getCardioCatalogue'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/cardio/session': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /**
     * Work out a cardio session: its blocks, parts, length and what a slot stores
     * @description Stores nothing. Start from a template, the blocks as edited, a slot of a plan or a planned activity; `add` and `move` change the blocks first. Put `sets` into the slot to save it.
     */
    post: operations['buildCardioSession'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/cardio/settings': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The cardio week the lifter wants, the activities they do and their heart zones */
    get: operations['getCardioSettings'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    /** Change the cardio settings; fields left out stay */
    patch: operations['changeCardioSettings'];
    trace?: never;
  };
  '/v1/cardio/week': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** A week's cardio: the target, what is done, still planned and left */
    get: operations['getCardioWeek'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/cardio/log': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Log a cardio session done earlier as a finished workout */
    post: operations['logCardio'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/workout-exercises/{id}/cardio': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    /** Add details (incline, heart rate, calories…) to a logged cardio exercise */
    patch: operations['addCardioDetails'];
    trace?: never;
  };
  '/v1/body-weights': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Weigh-ins, latest day first */
    get: operations['listBodyWeights'];
    put?: never;
    /** Log the body weight of a day in kilograms; it replaces that day's weigh-in */
    post: operations['logBodyWeight'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/body-weights/{id}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    post?: never;
    /** Delete a weigh-in */
    delete: operations['deleteBodyWeight'];
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/training-profile': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The training profile: goal, experience, days a week, session length, split */
    get: operations['getTrainingProfile'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    /** Change fields of the training profile, for example the goal */
    patch: operations['updateTrainingProfile'];
    trace?: never;
  };
  '/v1/getting-started': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Whether the first start is still ahead, and which first steps are done */
    get: operations['getGettingStarted'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/body-measurements': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Body measurements, latest day first */
    get: operations['listBodyMeasurements'];
    put?: never;
    /** Log a body measurement (centimetres, percent for body_fat); it replaces that day's measurement of the kind */
    post: operations['logBodyMeasurement'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/body-measurements/{id}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    post?: never;
    /** Delete a body measurement */
    delete: operations['deleteBodyMeasurement'];
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/wellness/tonight': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Tonight: sleep needed, the sleep debt and when to be in bed, by the rules of the app */
    get: operations['getTonight'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/wellness/check-ins/{day}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    /** Answer the morning check-in of a day, or change it: every answer is replaced. The day's scores count it once the phone has worked them out again */
    put: operations['putCheckIn'];
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/wellness/days': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Wellness days, newest first: the night's sleep and the body's signals from the phone's health store, the scores the phone computed (Sleep, Readiness, Strain and load, Energy, biomarkers, biological age) with what they are made of, and the morning check-in */
    get: operations['listWellnessDays'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/wellness/readiness': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** What today's Readiness asks of the plan, by the rules of the app, and the lifter's answer. The score is the phone's: a day it has not sent asks nothing */
    get: operations['getReadinessToday'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/wellness/readiness/answer': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    /** Answer what today's Readiness asks: keep the weights, go lighter, move the session to tomorrow, rest or train as planned; the day's first workout is then started that way, on whichever device */
    put: operations['answerReadiness'];
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/wellness/readiness/eased': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** What the lifter's answer to today's Readiness makes of a plan: its exercises as a workout started now would have them. Changes nothing */
    post: operations['previewEasedPlan'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/settings': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /**
     * The lifter's synced app settings as key/value rows
     * @description A coach acting for the client (`X-SoreToday-Client`) gets no `readinessPlan.<day>` rows: they hold the morning’s Readiness band and score.
     */
    get: operations['listSettings'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    /** Change synced app settings (app focus, units, Wellness, timers, plates…); null forgets a key */
    patch: operations['changeSettings'];
    trace?: never;
  };
  '/v1/gyms': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The lifter's gyms in their order; `GET /v1/gyms/active` is the one trained at */
    get: operations['listGyms'];
    put?: never;
    /** Create a gym after the others; the first one becomes the gym trained at */
    post: operations['createGym'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/gyms/equipment': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** What a gym can have: the items by category, ready-made lists and usual weights */
    get: operations['getEquipmentCatalogue'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/gyms/active/out-of-reach': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The exercises the gym trained at now has no equipment for, and what it lacks */
    get: operations['listExercisesOutOfReach'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/gyms/active': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Where the lifter trains now: weights, bands and swaps are chosen by this gym */
    get: operations['getActiveGym'];
    /** Say where the lifter trains: usually, for today only, or on a day away */
    put: operations['chooseGym'];
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/gyms/{id}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    post?: never;
    /** Delete a gym; workouts and programs stay. When it was the usual gym, the first of the others takes its place */
    delete: operations['deleteGym'];
    options?: never;
    head?: never;
    /** Change the name, equipment, weights or note of a gym */
    patch: operations['changeGym'];
    trace?: never;
  };
  '/v1/gyms/{id}/duplicate': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Copy a gym with its equipment, weights and note; the copy goes after the others */
    post: operations['duplicateGym'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/backup': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Everything the server holds for the lifter, in the app's backup format */
    get: operations['exportBackup'];
    put?: never;
    /** Import the app's backup file into the account through the sync rules; fails whole if the server holds newer rows */
    post: operations['importBackup'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/history-import/preview': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** What taking in another app's export (Hevy, Strong, FitNotes, Fitbod, this app's CSV) would bring; writes nothing */
    post: operations['previewHistoryImport'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/history-import': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Takes another app's export into the log, all or nothing; the same file again adds nothing */
    post: operations['importHistory'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/old-app-import/preview': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** What taking in an export of the old SoreToday app ("Export progress") would bring; writes nothing */
    post: operations['previewOldAppImport'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/old-app-import': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Takes the program, log, notes and settings of the old SoreToday app in and makes its program the one the lifter follows; the same file again adds nothing */
    post: operations['importOldApp'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/csv-export/{file}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The lifter's log as a CSV file: one row per logged set, weigh-in or body measurement */
    get: operations['exportCsv'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/training-history': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    post?: never;
    /** Deletes every workout with its sets and the progress baselines, on every device with its next sync; programs, exercises, notes and settings stay */
    delete: operations['deleteTrainingHistory'];
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/wellness-data': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    post?: never;
    /** Deletes every wellness day, check-in and Readiness answer, on every device with its next sync; workouts and body weight stay */
    delete: operations['deleteWellnessData'];
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/account/data': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    post?: never;
    /** Deletes programs, routines, exercises, workouts, notes, gyms, body weight, measurements and wellness data, on every device with its next sync; the settings and the account stay */
    delete: operations['deleteAccountData'];
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/api-keys': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The lifter's API keys, newest first, revoked ones included */
    get: operations['listApiKeys'];
    put?: never;
    /** Make an API key for the public API and the MCP server (signed-in session only) */
    post: operations['createApiKey'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/api-keys/{id}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    post?: never;
    /** Revoke an API key; it stops working at once */
    delete: operations['revokeApiKey'];
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/account': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    post?: never;
    /** Delete the account: every row of the lifter for good, then the sign-in where the server may */
    delete: operations['deleteAccount'];
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/account/apple-sign-in': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /**
     * Hand over the code of a Sign in with Apple, so deleting the account can revoke it
     * @description The code works once and for five minutes. `apple_code_refused` (400): Apple did not take it; `apple_client_unknown` (400): not an app of this server; `apple_unavailable` (502); `apple_sign_in_unavailable` (503): this server has no Sign in with Apple key.
     */
    post: operations['keepAppleSignIn'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/oauth/consent': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** What an app that wants to connect asks for (signed-in session only) */
    post: operations['getOAuthConsent'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/oauth/decision': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Let an app connect, or not; answers where to send the lifter back to */
    post: operations['decideOAuthConsent'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/oauth/connections': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The apps the lifter let in by signing in, newest first */
    get: operations['listConnectedApps'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/oauth/connections/{id}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    post?: never;
    /** Disconnect an app; it loses access at once */
    delete: operations['disconnectApp'];
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/access': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** What the token or key of this request may do */
    get: operations['getAccess'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/day-notes': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** A coach's notes for the client's days, with when the client read each */
    get: operations['listDayNotes'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/day-notes/{id}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    /** Write a note for a client's day, or change it (the coach only) */
    put: operations['putDayNote'];
    post?: never;
    /** Take a note off a client's day (the coach only) */
    delete: operations['deleteDayNote'];
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/day-notes/{id}/read': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Mark a coach's note read (the client only); the coach sees when */
    post: operations['markDayNoteRead'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/coach/profile': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Own member id and the coach managing this account, if any */
    get: operations['getCoachProfile'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    /** Change the display name shown to a coach or client */
    patch: operations['changeCoachProfile'];
    trace?: never;
  };
  '/v1/coach/relationships': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Coaching links where the caller is coach or client */
    get: operations['listCoachRelationships'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/coach/relationships/request': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Ask a member, by their member id, to become their coach */
    post: operations['requestCoaching'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/coach/relationships/{id}/accept': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Accept a coach’s pending request (the client only) */
    post: operations['acceptCoaching'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/coach/relationships/{id}/decline': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Decline a coach’s pending request (the client only) */
    post: operations['declineCoaching'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/coach/relationships/{id}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    post?: never;
    /** Cancel a request or end an active coaching link (either side) */
    delete: operations['endCoaching'];
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/coach/notifications': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Notifications about coaching requests, joined and leaving clients, finished workouts and missed planned sessions */
    get: operations['listCoachNotifications'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/coach/notifications/read': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Mark given notifications, or all of them, as read */
    post: operations['markCoachNotificationsRead'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/coach/invites': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Invite links the caller made, newest first */
    get: operations['listCoachInvites'];
    put?: never;
    /** Make an invite link; the token and URL are shown only in this answer */
    post: operations['createCoachInvite'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/coach/invites/{id}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    post?: never;
    /** Revoke a pending invite link */
    delete: operations['revokeCoachInvite'];
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/coach/invites/preview': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Who invited the signed-in lifter, before they confirm */
    post: operations['previewCoachInvite'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/coach/invites/accept': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Confirm the coaching link after opening an invite link */
    post: operations['acceptCoachInvite'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/coach/overview': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Every client's last workout, week, records and program, and what happened lately */
    get: operations['getCoachOverview'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/coach/clients/{clientId}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** One client's last workout, week, records and program */
    get: operations['getCoachClient'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/coach/clients/{clientId}/calendar': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** A client's workouts, planned sessions and the coach's day notes between two days */
    get: operations['getCoachClientCalendar'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/program-runs': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Runs of programs: the active one first, with cycle, week, pause and pointer */
    get: operations['listProgramRuns'];
    put?: never;
    /** Follow a program: start it, switch to it where it was left, or restart it in a new cycle */
    post: operations['startProgramRun'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/program-runs/{programId}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    post?: never;
    /** Stop following the program; its run keeps where it was */
    delete: operations['stopProgramRun'];
    options?: never;
    head?: never;
    /** Pause the run of a program, or go on with it; one that starts later starts now */
    patch: operations['pauseProgramRun'];
    trace?: never;
  };
  '/v1/program-runs/{programId}/cycles': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Start the next cycle of a program from its first day; what was logged before stays in the history */
    post: operations['startNextProgramCycle'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/program-runs/{programId}/restart': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Start the current cycle over: DELETES every workout logged in it, begun or finished, and its skips; only for the lifter themself */
    post: operations['restartProgramCycle'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/program-runs/{programId}/days': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Every day of the run's current cycle with where it stands (done, skipped, up next…) and the leftover of a week */
    get: operations['listProgramRunDays'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/program-runs/{programId}/skip': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Skip a day of the run, or the rest of its week; up next moves on. A client managed by a coach may skip, and a coach may skip for a client */
    post: operations['skipProgramRunDay'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/program-runs/{programId}/unskip': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Take skips back: train a skipped day anyway, or undo a skip */
    post: operations['unskipProgramRunDays'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/program-runs/{programId}/next': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Train this day next: up next moves to it until a workout of the program is started; a skipped day is taken back first. A client managed by a coach may do it */
    post: operations['moveProgramRunUpNext'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/coach/assign': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Give one of your programs, some routines or a folder to several clients at once */
    post: operations['assignPlanToClients'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/coach/clients/{clientId}/notes': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Private notes about a client, newest first; only the coach sees them */
    get: operations['listCoachClientNotes'];
    put?: never;
    /** Keep a private note about a client */
    post: operations['addCoachClientNote'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/coach/clients/{clientId}/notes/{noteId}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    post?: never;
    /** Delete a private note about a client */
    delete: operations['deleteCoachClientNote'];
    options?: never;
    head?: never;
    /** Change a private note about a client */
    patch: operations['changeCoachClientNote'];
    trace?: never;
  };
  '/v1/account/capabilities': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** What this account may do on this server; clients show, hide or disable features by it */
    get: operations['getAccountCapabilities'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/shares': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The lifter's public links, newest first */
    get: operations['listShares'];
    put?: never;
    /** Share a snapshot of a program, some routines or a folder on a public link */
    post: operations['createShare'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/shares/{id}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    post?: never;
    /** Revoke a share: the link and its page are gone at once */
    delete: operations['revokeShare'];
    options?: never;
    head?: never;
    /** Rename a share, change the name shown as author, list or unlist it */
    patch: operations['changeShare'];
    trace?: never;
  };
  '/v1/shares/{id}/refresh': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Take the snapshot again from the program, routines or folder as they are now */
    post: operations['refreshShare'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/public/shares': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** The public library: listed shares, newest first, no sign-in */
    get: operations['listPublicShares'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/public/shares/{slug}': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** A shared plan by the slug of its link, no sign-in; a revoked one is not found */
    get: operations['getPublicShare'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/plan-imports': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    get?: never;
    put?: never;
    /** Copy a share, a plan file or a program of SoreToday v2 into the account: programs, routines and folders, and the exercises it lacks */
    post: operations['importPlan'];
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/plan-file': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** A plan file of a program, some routines or a folder, as the app shares one */
    get: operations['getPlanFile'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
  '/v1/instance': {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    /** Who this server is and how to sign in to it */
    get: operations['getInstance'];
    put?: never;
    post?: never;
    delete?: never;
    options?: never;
    head?: never;
    patch?: never;
    trace?: never;
  };
}
export type webhooks = Record<string, never>;
export interface components {
  schemas: {
    Access: {
      /** @enum {string} */
      kind: 'session' | 'api_key' | 'connected_app';
      scopes: ('read' | 'write')[];
      /** @description The address a connected app’s token is for; null for a session or a key */
      resource: string | null;
      expires_at: string | null;
    };
    AccountCapabilities: {
      /**
       * @description open: everyone may do everything on this server; managed: each account what it has
       * @enum {string}
       */
      mode: 'open' | 'managed';
      capabilities: components['schemas']['Capability'][];
    };
    AccountDeletion: {
      deleted_rows: number;
      /**
       * @description The sign-in with its e-mail address. deleted: gone too; not_configured: the server may not delete it, so it stays until the owner does; failed: it was tried and did not work
       * @enum {string}
       */
      auth_user: 'deleted' | 'not_configured' | 'failed';
    };
    ActiveCoach: {
      /** Format: uuid */
      user_id: string;
      /** @description Shareable member id */
      member_id: string;
      display_name: string | null;
      /** Format: uuid */
      relationship_id: string;
      since: string;
    };
    ActivityYear: {
      year: number;
      /** @description Newest first */
      years: number[];
      /**
       * Format: date
       * @example 2026-12-05
       */
      today: string;
      /** @description The columns of the map */
      week_starts: string[];
      workouts: number;
      training_days: number;
      average_per_week: number;
      /** @description Weeks in a row with a workout */
      longest_run: number;
      current_run: number;
      /** @description Workouts of the running week and month, and ever */
      counts: {
        week: number;
        month: number;
        total: number;
      };
      /** @description The least work sets of the shades 2, 3 and 4 */
      thresholds: number[];
      days: {
        /**
         * Format: date
         * @example 2026-12-05
         */
        day: string;
        workout_ids: string[];
        sets: number;
        level: number;
      }[];
    };
    AdaptedDay: {
      program_id: string;
      program_name: string;
      cycle: number;
      week_number: number;
      day_id: string;
      day_name: string | null;
      /** @description The program is paused: the day is then trained as a workout of its own */
      is_paused: boolean;
      gym: {
        id: string;
        name: string;
      } | null;
      exercise_count: number;
      /** @description The exercises the gym cannot do, and what stands in for each */
      swaps: {
        slot_id: string;
        from: components['schemas']['AdaptedExercise'];
        /** @description Null when nothing the gym has trains the same muscle */
        to: components['schemas']['AdaptedExercise'] | null;
        /** @description Ids of the equipment the gym lacks for it */
        missing: string[];
      }[];
    };
    AdaptedDayOffer: {
      /** @description Null without a program day, or when the gym can do it as it is planned */
      offer: components['schemas']['AdaptedDay'] | null;
    };
    AdaptedExercise: {
      exercise_id: string;
      name: string;
      /** @description The library exercise whose movement it shows: the one it is, is paired with or is named like; null for one the library does not have, `-` when the lifter said it is none of them */
      movement_id: string | null;
      thumbnail_url: string | null;
    };
    ApiKey: {
      /** Format: uuid */
      id: string;
      name: string;
      /** @description Visible start of the key, to tell keys apart */
      prefix: string;
      /** @description `write` always comes with `read` */
      scopes: ('read' | 'write')[];
      created_at: string;
      /** @description Kept to within a minute */
      last_used_at: string | null;
      revoked_at: string | null;
    };
    /** @description The app's backup file (app/lib/domain/export/backup_codec.dart); the app imports it */
    AppBackup: {
      /** @constant */
      format: 'soretoday.backup';
      version: number;
      exportedAt: string;
    } & {
      [key: string]: unknown;
    };
    AppBackupFileInput: {
      /** @constant */
      format: 'soretoday.backup';
      version: number;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      exportedAt: string;
      /** @default {} */
      settings: {
        [key: string]: unknown;
      };
      exercises: ({
        id: string;
        name: string;
      } & {
        [key: string]: unknown;
      })[];
      programs: ({
        program: {
          id: string;
          name: string;
        } & {
          [key: string]: unknown;
        };
      } & {
        [key: string]: unknown;
      })[];
      routines: ({
        routine: {
          id: string;
          name: string;
        } & {
          [key: string]: unknown;
        };
        createdAt: string;
        updatedAt: string;
      } & {
        [key: string]: unknown;
      })[];
      routineFolders?: ({
        id: string;
        name: string;
      } & {
        [key: string]: unknown;
      })[];
      workouts: ({
        id: string;
        startedAt: string;
        exercises: ({
          exercise: string;
          sets: ({
            index: number;
            at: string;
          } & {
            [key: string]: unknown;
          })[];
        } & {
          [key: string]: unknown;
        })[];
      } & {
        [key: string]: unknown;
      })[];
      notes: ({
        exercise: string;
        text: string;
        createdAt: string;
      } & {
        [key: string]: unknown;
      })[];
      progressResets: {
        [key: string]: string;
      };
      gyms: ({
        id: string;
        name: string;
        equipment: string[];
      } & {
        [key: string]: unknown;
      })[];
      weekPlan?: {
        [key: string]: string;
      };
      dayMoves?: ({
        from: string;
        to: string;
        movedAt: string;
      } & {
        [key: string]: unknown;
      })[];
      weighIns?: ({
        id: string;
        day: string;
        kg: number;
      } & {
        [key: string]: unknown;
      })[];
      bodyMeasurements?: ({
        id: string;
        day: string;
        kind: string;
        value: number;
      } & {
        [key: string]: unknown;
      })[];
      plannedSessions?: ({
        id: string;
        day: string;
        kind: string;
        order: number;
        document: {
          [key: string]: unknown;
        };
        createdAt: string;
        updatedAt: string;
      } & {
        [key: string]: unknown;
      })[];
      wellnessDays?: ({
        day: string;
      } & {
        [key: string]: unknown;
      })[];
      wellnessCheckIns?: ({
        day: string;
      } & {
        [key: string]: unknown;
      })[];
    } & {
      [key: string]: unknown;
    };
    AppleSignInInput: {
      /** @description authorizationCode of the Apple ID credential */
      code: string;
      /** @description Bundle id of the app that got the code */
      client_id: string;
    };
    AvailableProgramUpdate: {
      /** @description The lifter's copy */
      program_id: string;
      /** @description The ready-made plan it is of */
      plan_id: string;
      /** @description The newer version */
      version: string;
      /** @description The lifter chose to keep their version when this one was offered (the setting `programUpdates.kept`); a version after it is offered again */
      is_kept: boolean;
    };
    BackupImport: {
      imported_rows: number;
      unchanged_rows: number;
    };
    BatchTooLargeProblem: {
      type: string;
      title: string;
      status: number;
      /** @constant */
      code: 'batch_too_large';
      request_id: string;
      max_rows: number;
    };
    BodyMeasurement: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /** @description What was measured, e.g. waist or body_fat */
      kind: string;
      /** @description Centimetres; percent for body_fat */
      value: number;
      id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
    };
    BodyMeasurementData: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /** @description What was measured, e.g. waist or body_fat */
      kind: string;
      /** @description Centimetres; percent for body_fat */
      value: number;
    };
    BodyMeasurementDataInput: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /** @description What was measured, e.g. waist or body_fat */
      kind: string;
      /** @description Centimetres; percent for body_fat */
      value: number;
    };
    BodyMeasurementTrend: {
      period: components['schemas']['StatsPeriod'];
      /** @description Head to toe; only the kinds ever measured */
      series: {
        /** @description What was measured, e.g. waist or body_fat */
        kind: string;
        latest: {
          /**
           * Format: date
           * @example 2026-12-05
           */
          day: string;
          value: number;
        };
        since_previous: {
          change: number;
          /**
           * Format: date
           * @example 2026-12-05
           */
          since: string;
        } | null;
        since_start: {
          change: number;
          /**
           * Format: date
           * @example 2026-12-05
           */
          since: string;
        } | null;
        /** @description Since the last one before the period, else since the first in it; null without a measurement in it */
        over_period: {
          change: number;
          /**
           * Format: date
           * @example 2026-12-05
           */
          since: string;
        } | null;
        lowest: {
          /**
           * Format: date
           * @example 2026-12-05
           */
          day: string;
          value: number;
        };
        highest: {
          /**
           * Format: date
           * @example 2026-12-05
           */
          day: string;
          value: number;
        };
        /** @description Of the whole log, oldest first */
        points: {
          /**
           * Format: date
           * @example 2026-12-05
           */
          day: string;
          value: number;
          id: string;
        }[];
      }[];
      /** @description The days of the period with both a weigh-in and a body fat, oldest first */
      composition: {
        /**
         * Format: date
         * @example 2026-12-05
         */
        day: string;
        kilograms: number;
        /** @description Percent */
        body_fat: number;
        /** @description Kilograms */
        fat_mass: number;
        /** @description Kilograms */
        lean_mass: number;
      }[];
    };
    BodyRecovery: {
      /** @description Legs first */
      parts: {
        /**
         * @description Legs; chest, shoulders and triceps (`push`); back and biceps (`pull`)
         * @enum {string}
         */
        part: 'legs' | 'push' | 'pull';
        /** @description 0 just trained hard, 1 fresh */
        freshness: number;
        /** @description When its last tired muscle is fresh again; null when none is tired */
        ready_at: string | null;
        /** @description That moment as a day of the lifter */
        ready_on: string | null;
      }[];
      /** @description The muscles that still recover, the most tired first */
      tired: {
        muscle: string;
        freshness: number;
        ready_at: string | null;
        ready_on: string | null;
      }[];
    };
    BodyWeightData: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      kilograms: number;
    };
    BodyWeightDataInput: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      kilograms: number;
    };
    BodyWeightTrend: {
      period: components['schemas']['StatsPeriod'];
      latest: {
        id: string;
        /**
         * Format: date
         * @example 2026-12-05
         */
        day: string;
        kilograms: number;
        /** @description The mean of the weigh-ins of the seven days up to it */
        average: number;
      } | null;
      /** @description The weigh-ins of the period, oldest first */
      points: {
        id: string;
        /**
         * Format: date
         * @example 2026-12-05
         */
        day: string;
        kilograms: number;
        /** @description The mean of the weigh-ins of the seven days up to it */
        average: number;
      }[];
      week_change: {
        /** @description Kilograms, between the moving averages */
        change: number;
        /**
         * Format: date
         * @example 2026-12-05
         */
        since: string;
        /**
         * @description Against the goal
         * @enum {string}
         */
        direction: 'toward' | 'away' | 'neutral';
      } | null;
      month_change: {
        /** @description Kilograms, between the moving averages */
        change: number;
        /**
         * Format: date
         * @example 2026-12-05
         */
        since: string;
        /**
         * @description Against the goal
         * @enum {string}
         */
        direction: 'toward' | 'away' | 'neutral';
      } | null;
      /** @description Of the last four weeks; null with too few weigh-ins */
      rate: {
        kilograms_per_week: number;
        weigh_ins: number;
        days: number;
      } | null;
      goal: {
        goal: number;
        left: number;
        /** @description At the present rate; null when it does not lead there */
        weeks: number | null;
      } | null;
      range: {
        weigh_ins: number;
        average: number;
        lowest: {
          /**
           * Format: date
           * @example 2026-12-05
           */
          day: string;
          kilograms: number;
        };
        highest: {
          /**
           * Format: date
           * @example 2026-12-05
           */
          day: string;
          kilograms: number;
        };
        /** @description From the first weigh-in to the last */
        change: number | null;
      } | null;
      range_before: {
        weigh_ins: number;
        average: number;
        lowest: {
          /**
           * Format: date
           * @example 2026-12-05
           */
          day: string;
          kilograms: number;
        };
        highest: {
          /**
           * Format: date
           * @example 2026-12-05
           */
          day: string;
          kilograms: number;
        };
        /** @description From the first weigh-in to the last */
        change: number | null;
      } | null;
      range_ever: {
        weigh_ins: number;
        average: number;
        lowest: {
          /**
           * Format: date
           * @example 2026-12-05
           */
          day: string;
          kilograms: number;
        };
        highest: {
          /**
           * Format: date
           * @example 2026-12-05
           */
          day: string;
          kilograms: number;
        };
        /** @description From the first weigh-in to the last */
        change: number | null;
      } | null;
      /** @description Of the period, oldest first */
      weeks: {
        /**
         * Format: date
         * @example 2026-12-05
         */
        from: string;
        /**
         * Format: date
         * @description The last day, included
         * @example 2026-12-05
         */
        to: string;
        weigh_ins: number;
        average: number;
        /** @description Against the last one before it with a weigh-in */
        change: number | null;
      }[];
      /** @description Of the period, oldest first */
      months: {
        /**
         * Format: date
         * @example 2026-12-05
         */
        from: string;
        /**
         * Format: date
         * @description The last day, included
         * @example 2026-12-05
         */
        to: string;
        weigh_ins: number;
        average: number;
        /** @description Against the last one before it with a weigh-in */
        change: number | null;
      }[];
    };
    Capability: {
      /**
       * @description sync: data on the server and the web portal; api: API keys, the public API and MCP; coach: managing clients; coach_api: the same with an API key or through MCP; publish: public links
       * @enum {string}
       */
      name: 'sync' | 'api' | 'coach' | 'coach_api' | 'publish';
      granted: boolean;
      /** @description Why the account has it; null when it does not */
      source: ('instance' | 'subscription' | 'coach' | 'grant' | 'trial') | null;
      /** @description When the grant ends; null when it does not, or when a trial has not begun yet */
      until: string | null;
    };
    CardioAdvice: {
      /**
       * Format: date
       * @description The day cardio is next suggested for
       * @example 2026-12-05
       */
      day: string;
      /** @enum {string} */
      reason:
        | 'inProgress'
        | 'nothingYet'
        | 'plannedToday'
        | 'doneToday'
        | 'trainedToday'
        | 'afterLifting'
        | 'weekNeedsToday';
      /** @description The cardio workout in progress */
      workout_id: string | null;
      /** @description The plan’s cardio on a later day */
      planned: components['schemas']['SmartPlannedItem'] | null;
      /** @description More cardio today is easy only */
      easy_only: boolean;
      /** @description Only because of the day’s Readiness answer */
      for_readiness: boolean;
      done_today: components['schemas']['SmartDoneToday'][];
    };
    CardioCatalogue: {
      activities: {
        /**
         * @description A way to do cardio, by its catalogue id
         * @enum {string}
         */
        id:
          | 'run'
          | 'treadmill'
          | 'rowing'
          | 'bike'
          | 'air-bike'
          | 'elliptical'
          | 'stairs'
          | 'ski-erg'
          | 'jump-rope'
          | 'walk'
          | 'swim'
          | 'cycle'
          | 'hike'
          | 'other';
        name: string;
        /** @description The exercise a session of it is stored under */
        exercise_id: string;
        /** @description The activity it is planned as in the weekly plan (`document.activity`) */
        planned_as: {
          type: string;
          /**
           * @description A way to do cardio, by its catalogue id
           * @enum {string}
           */
          modality?:
            | 'run'
            | 'treadmill'
            | 'rowing'
            | 'bike'
            | 'air-bike'
            | 'elliptical'
            | 'stairs'
            | 'ski-erg'
            | 'jump-rope'
            | 'walk'
            | 'swim'
            | 'cycle'
            | 'hike'
            | 'other';
        };
        /** @enum {string} */
        pace_style: 'perDistance' | 'per500m' | 'per100m' | 'speed' | 'none';
        has_distance: boolean;
        has_stroke: boolean;
        /** @description The number fields a finished session is logged with, in order */
        metrics: (
          | 'poolLength'
          | 'laps'
          | 'elevation'
          | 'incline'
          | 'level'
          | 'cadence'
          | 'strokeRate'
          | 'effort'
          | 'heartRate'
          | 'calories'
        )[];
        /** @description Catalogue items it is done on; empty needs none */
        equipment: string[];
        /** @description Whether it can be a short block after lifting */
        after_lifting: boolean;
      }[];
      templates: {
        /** @enum {string} */
        id: 'easy' | 'fatBurn' | 'tempo' | 'intervals' | 'hiit' | 'runWalk' | 'custom';
        /** @description Its usual length, any other fits too; null when it has one of its own */
        minutes: number | null;
      }[];
      /** @description What a block of a session can be set to */
      builder: {
        /** @description The heart-rate zones a part can aim at, one or two next to each other */
        zones: {
          from: number;
          to: number;
          /** @description What a target of it stores next to `zoneTo` */
          effort: number;
        }[];
        /** @description Usual lengths of a single part */
        long_seconds: number[];
        /** @description Usual lengths of work and rest */
        short_seconds: number[];
        seconds: {
          min: number;
          max: number;
        };
        /** @description In the lifter's unit, km or miles */
        distance: {
          min: number;
          max: number;
        };
        rounds: {
          min: number;
          max: number;
        };
      };
      settings: {
        weekly: {
          min: number;
          max: number;
          step: number;
        };
        after_lifting: {
          min: number;
          max: number;
          step: number;
        };
        standalone: {
          min: number;
          max: number;
          step: number;
        };
      };
    };
    /** @description Cardio details (incline, level, cadence, heart rate, calories; pool, lengths and stroke of a swim; climb; effort; splits of a GPS-recorded outing; time in heart-rate zones; the route itself stays on the phone); null for most sets */
    CardioDetails: {
      /** @description Treadmill or walk incline, % */
      incline?: number;
      /** @description Machine level or resistance */
      level?: number;
      /** @description Steps, strokes or revolutions a minute */
      cadence?: number;
      /** @description Average heart rate, beats a minute */
      hr?: number;
      /** @description Calories the machine shows */
      kcal?: number;
      /** @description Metres climbed on a ride or a hike */
      elev?: number;
      /** @description Pool length of a swim, metres */
      pool?: number;
      /** @description Pool lengths swum */
      laps?: number;
      /**
       * @description Swimming stroke used most
       * @enum {string}
       */
      stroke?: 'freestyle' | 'breaststroke' | 'backstroke' | 'butterfly' | 'mixed';
      /** @description How hard it felt, 1 to 10 (a session without pace or machine) */
      effort?: number;
      /** @description Moving seconds of each split of a GPS-recorded outing; the last may be partial */
      splits?: number[];
      /** @description Length of a split in metres: 1000 (km) or 1609 (mile) */
      splitM?: number;
      /** @description Seconds a watch measured in each heart-rate zone, zone 1 first */
      zones?: number[];
      /** @description Highest heart rate a watch measured, beats a minute */
      hrMax?: number;
    };
    CardioDetailsChangeInput: {
      /** @description Only this set; without it the whole session, its totals on the last set */
      set_id?: string | null;
      /** @description A field left out keeps what the set has, null takes it off */
      details: {
        incline?: number | null;
        level?: number | null;
        cadence?: number | null;
        hr?: number | null;
        kcal?: number | null;
        elev?: number | null;
        pool?: number | null;
        laps?: number | null;
        stroke?: ('freestyle' | 'breaststroke' | 'backstroke' | 'butterfly' | 'mixed') | null;
        effort?: number | null;
        /** @description Moving seconds of each split of a GPS-recorded outing; the last may be partial */
        splits?: number[];
        /** @description Length of a split in metres: 1000 (km) or 1609 (mile) */
        splitM?: number;
        /** @description Seconds a watch measured in each heart-rate zone, zone 1 first */
        zones?: number[];
        /** @description Highest heart rate a watch measured, beats a minute */
        hrMax?: number;
      };
    };
    /** @description Cardio details (incline, level, cadence, heart rate, calories; pool, lengths and stroke of a swim; climb; effort; splits of a GPS-recorded outing; time in heart-rate zones; the route itself stays on the phone); null for most sets */
    CardioDetailsInput: {
      /** @description Treadmill or walk incline, % */
      incline?: number;
      /** @description Machine level or resistance */
      level?: number;
      /** @description Steps, strokes or revolutions a minute */
      cadence?: number;
      /** @description Average heart rate, beats a minute */
      hr?: number;
      /** @description Calories the machine shows */
      kcal?: number;
      /** @description Metres climbed on a ride or a hike */
      elev?: number;
      /** @description Pool length of a swim, metres */
      pool?: number;
      /** @description Pool lengths swum */
      laps?: number;
      /**
       * @description Swimming stroke used most
       * @enum {string}
       */
      stroke?: 'freestyle' | 'breaststroke' | 'backstroke' | 'butterfly' | 'mixed';
      /** @description How hard it felt, 1 to 10 (a session without pace or machine) */
      effort?: number;
      /** @description Moving seconds of each split of a GPS-recorded outing; the last may be partial */
      splits?: number[];
      /** @description Length of a split in metres: 1000 (km) or 1609 (mile) */
      splitM?: number;
      /** @description Seconds a watch measured in each heart-rate zone, zone 1 first */
      zones?: number[];
      /** @description Highest heart rate a watch measured, beats a minute */
      hrMax?: number;
    };
    CardioEaseChange: {
      /** @description The intervals one steady part took the place of */
      intervals: {
        rounds: number;
        /** @description Of one work part */
        seconds: number;
      } | null;
      /** @description The main part as it was planned */
      seconds_before: number;
      seconds_after: number;
      /** @description What it is held at now */
      zone: number;
    };
    CardioGuide: {
      /** @description A part for each of the planned sets, in order */
      parts: {
        /** @enum {string} */
        kind: 'warmup' | 'steady' | 'work' | 'recovery' | 'cooldown';
        /** @description Null for a part ended by the lifter */
        seconds: number | null;
        meters: number | null;
        /** @description Its time, or its distance at its pace */
        estimated_seconds: number;
        /** @description 1 (very easy) to 10 (all out) */
        effort: number;
        zone_from: number;
        zone_to: number;
        /** @description Seconds per kilometre, the faster end first */
        pace: number[] | null;
        /** @description Percent */
        incline: number | null;
        /** @description The round of its interval set, a rest with its work */
        round: {
          /** @description From 1 */
          at: number;
          of: number;
        } | null;
        block: {
          /** @description From 1 */
          at: number;
          of: number;
        };
      }[];
      /** @description Its hard parts are runs between walks */
      run_walk: boolean;
      /** @description Of a session started freely: one part that only the lifter ends */
      goal: {
        /** @enum {string} */
        kind: 'none' | 'time' | 'distance';
        /** @description Seconds or metres */
        value: number | null;
      } | null;
    };
    CardioOverTime: {
      period: components['schemas']['StatsPeriod'];
      now: {
        seconds: number;
        meters: number;
        sessions: number;
        /** @description Seconds in zones 1 to 5 */
        zone_seconds: number[];
      };
      before: {
        seconds: number;
        meters: number;
        sessions: number;
        /** @description Seconds in zones 1 to 5 */
        zone_seconds: number[];
      } | null;
      series: {
        seconds: number;
        meters: number;
        sessions: number;
        /** @description Seconds in zones 1 to 5 */
        zone_seconds: number[];
        /**
         * Format: date
         * @example 2026-12-05
         */
        from: string;
        /**
         * Format: date
         * @description The last day, included
         * @example 2026-12-05
         */
        to: string;
        modalities: {
          seconds: number;
          meters: number;
          sessions: number;
          /** @description Seconds in zones 1 to 5 */
          zone_seconds: number[];
          modality: string;
        }[];
      }[];
      /** @description The share of the time with a heart rate spent in the planned zone, 0 to 1 */
      on_target: number | null;
      modalities: {
        modality: string;
        name: string;
        /** @enum {string} */
        pace_style: 'perDistance' | 'per500m' | 'per100m' | 'speed' | 'none';
        seconds: number;
        meters: number;
        sessions: number;
        /** @description Seconds in zones 1 to 5 */
        zone_seconds: number[];
        before: {
          seconds: number;
          meters: number;
          sessions: number;
        } | null;
        heart_rate: number | null;
        /** @description As of all cardio, of this activity */
        on_target: number | null;
        pace: {
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          at: string;
          workout_id: string;
          /** @description Seconds per kilometre */
          pace: number;
        }[];
        best: {
          meters: number;
          seconds: number;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          at: string;
          workout_id: string;
        }[];
        longest: {
          workout_id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          at: string;
          seconds: number;
          meters: number;
        } | null;
        farthest: {
          workout_id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          at: string;
          seconds: number;
          meters: number;
        } | null;
      }[];
    };
    CardioPart: {
      seconds?: number;
      meters?: number;
      cardio: components['schemas']['CardioTargetDocument'];
    };
    CardioPartInput: {
      seconds?: number;
      meters?: number;
      cardio: components['schemas']['CardioTargetDocumentInput'];
    };
    CardioSegmentDocument: {
      seconds?: number;
      meters?: number;
      cardio: components['schemas']['CardioTargetDocument'];
    } & {
      [key: string]: unknown;
    };
    CardioSegmentDocumentInput: {
      seconds?: number;
      meters?: number;
      cardio: components['schemas']['CardioTargetDocumentInput'];
    } & {
      [key: string]: unknown;
    };
    CardioSession: {
      /**
       * @description What the session came from; `custom` for one of its own
       * @enum {string}
       */
      template: 'easy' | 'fatBurn' | 'tempo' | 'intervals' | 'hiit' | 'runWalk' | 'custom';
      /** @enum {string} */
      type: 'easy' | 'long' | 'tempo' | 'intervals' | 'hills' | 'hiit' | 'recoveryWalk' | 'runWalk';
      /** @description Only for a planned activity */
      modality:
        | (
            | 'run'
            | 'treadmill'
            | 'rowing'
            | 'bike'
            | 'air-bike'
            | 'elliptical'
            | 'stairs'
            | 'ski-erg'
            | 'jump-rope'
            | 'walk'
            | 'swim'
            | 'cycle'
            | 'hike'
            | 'other'
          )
        | null;
      blocks: (
        | {
            /** @constant */
            type: 'step';
            part: components['schemas']['CardioPart'];
            total_seconds: number;
          }
        | {
            /** @constant */
            type: 'intervals';
            work: components['schemas']['CardioPart'];
            rest: components['schemas']['CardioPart'];
            rounds: number;
            rest_after_last: boolean;
            total_seconds: number;
          }
      )[];
      /** @description Every part in the order it is done, for drawing the shape of the session */
      parts: {
        /** @description The place of its block, from 0 */
        block: number;
        /** @enum {string} */
        kind: 'warmup' | 'steady' | 'work' | 'recovery' | 'cooldown';
        seconds: number;
        zone_from: number;
        zone_to: number;
      }[];
      /** @description What a slot stores of it: put in place of its `warmups` and `sets` */
      sets: {
        warmups?: {
          seconds?: number;
          meters?: number;
          cardio: components['schemas']['CardioTargetDocument'];
          /** @description How many of it follow each other */
          x?: number;
        }[];
        sets?: {
          seconds?: number;
          meters?: number;
          cardio: components['schemas']['CardioTargetDocument'];
          /** @description How many of it follow each other */
          x?: number;
        }[];
      };
      /** @description The same parts one by one: what a planned session keeps as `cardio.segments` */
      segments: components['schemas']['CardioPart'][];
      seconds: number;
      /** @description Only when every part is set by distance */
      meters: number | null;
      /** @description Has a block, and every part a time or a distance */
      can_run: boolean;
    };
    CardioSessionRequestInput: {
      /**
       * @description Fills in blocks; next to `blocks`, what they came from
       * @enum {string}
       */
      template?: 'easy' | 'fatBurn' | 'tempo' | 'intervals' | 'hiit' | 'runWalk' | 'custom';
      /** @description Length for a template or plan */
      minutes?: number;
      /** @description A session as it was built */
      blocks?: (
        | {
            /** @constant */
            type: 'step';
            part: components['schemas']['CardioPartInput'];
          }
        | {
            /** @constant */
            type: 'intervals';
            work: components['schemas']['CardioPartInput'];
            rest: components['schemas']['CardioPartInput'];
            rounds: number;
            rest_after_last: boolean;
          }
      )[];
      /** @description A slot whose stored sets are read as blocks */
      slot?: {
        [key: string]: unknown;
      };
      /** @description A planned activity: the session the phone starts it as */
      activity?: {
        type: string;
        modality?: string;
        distanceKm?: number | null;
        effort?: string;
      } & {
        [key: string]: unknown;
      };
      /**
       * @description Adds a new block of this kind in its place
       * @enum {string}
       */
      add?: 'warmup' | 'steady' | 'intervals' | 'cooldown';
      move?: {
        from: number;
        to: number;
      };
    };
    CardioSettings: {
      /**
       * @description The training profile's; it decides the defaults
       * @enum {string}
       */
      goal: 'loseFat' | 'generalFitness' | 'buildMuscle' | 'getStronger';
      /** @enum {string} */
      focus: 'keepFit' | 'beginner' | 'fiveK' | 'tenK';
      /** @description 0 is no cardio planned */
      weekly_minutes: number;
      after_lifting: {
        on: boolean;
        minutes: number;
        /** @description null is any */
        activity:
          | (
              | 'run'
              | 'treadmill'
              | 'rowing'
              | 'bike'
              | 'air-bike'
              | 'elliptical'
              | 'stairs'
              | 'ski-erg'
              | 'jump-rope'
              | 'walk'
              | 'swim'
              | 'cycle'
              | 'hike'
              | 'other'
            )
          | null;
      };
      standalone: {
        on: boolean;
        minutes: number;
        /** @description null is any */
        activity:
          | (
              | 'run'
              | 'treadmill'
              | 'rowing'
              | 'bike'
              | 'air-bike'
              | 'elliptical'
              | 'stairs'
              | 'ski-erg'
              | 'jump-rope'
              | 'walk'
              | 'swim'
              | 'cycle'
              | 'hike'
              | 'other'
            )
          | null;
      };
      /** @description Activities the lifter does not do */
      skipped: (
        | 'run'
        | 'treadmill'
        | 'rowing'
        | 'bike'
        | 'air-bike'
        | 'elliptical'
        | 'stairs'
        | 'ski-erg'
        | 'jump-rope'
        | 'walk'
        | 'swim'
        | 'cycle'
        | 'hike'
        | 'other'
      )[];
      /** @description Whether cardio is planned at all */
      plans_cardio: boolean;
      /** @description The lifter's own zones: the lowest bpm of zones 2 to 5; null is automatic */
      heart_zones: number[] | null;
      max_heart_rate: number | null;
      birth_year: number | null;
      /** @description The cardio settings were never changed */
      is_default: boolean;
    };
    CardioSettingsChangeInput: {
      /** @enum {string} */
      focus?: 'keepFit' | 'beginner' | 'fiveK' | 'tenK';
      weekly_minutes?: number;
      after_lifting?: {
        on?: boolean;
        minutes?: number;
        /** @description null is any */
        activity?:
          | (
              | 'run'
              | 'treadmill'
              | 'rowing'
              | 'bike'
              | 'air-bike'
              | 'elliptical'
              | 'stairs'
              | 'ski-erg'
              | 'jump-rope'
              | 'walk'
              | 'swim'
              | 'cycle'
              | 'hike'
              | 'other'
            )
          | null;
      };
      standalone?: {
        on?: boolean;
        minutes?: number;
        /** @description null is any */
        activity?:
          | (
              | 'run'
              | 'treadmill'
              | 'rowing'
              | 'bike'
              | 'air-bike'
              | 'elliptical'
              | 'stairs'
              | 'ski-erg'
              | 'jump-rope'
              | 'walk'
              | 'swim'
              | 'cycle'
              | 'hike'
              | 'other'
            )
          | null;
      };
      skipped?: (
        | 'run'
        | 'treadmill'
        | 'rowing'
        | 'bike'
        | 'air-bike'
        | 'elliptical'
        | 'stairs'
        | 'ski-erg'
        | 'jump-rope'
        | 'walk'
        | 'swim'
        | 'cycle'
        | 'hike'
        | 'other'
      )[];
      heart_zones?: number[] | null;
      max_heart_rate?: number | null;
      birth_year?: number | null;
    };
    CardioTargetDocument: {
      kind?: string;
      effort?: number;
      zoneTo?: number;
      guide?: string;
      block?: number;
    } & {
      [key: string]: unknown;
    };
    CardioTargetDocumentInput: {
      kind?: string;
      effort?: number;
      zoneTo?: number;
      guide?: string;
      block?: number;
    } & {
      [key: string]: unknown;
    };
    CardioToday: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      today: string;
      advice: components['schemas']['CardioAdvice'];
      /** @description For today while cardio is still needed; null once today is covered */
      suggestion: components['schemas']['SuggestedCardio'] | null;
      /** @description What more today would be, once today is covered */
      more_today: components['schemas']['SuggestedCardio'] | null;
      /** @description The session of `advice.day`, once today is covered */
      next: components['schemas']['SuggestedCardio'] | null;
      /** @description Every activity in the order to offer them: the last ones done lead their group */
      activities: {
        /**
         * @description A way to do cardio, by its catalogue id
         * @enum {string}
         */
        activity:
          | 'run'
          | 'treadmill'
          | 'rowing'
          | 'bike'
          | 'air-bike'
          | 'elliptical'
          | 'stairs'
          | 'ski-erg'
          | 'jump-rope'
          | 'walk'
          | 'swim'
          | 'cycle'
          | 'hike'
          | 'other';
        /**
         * @description Whether the gym has what it is done on, or the lifter does not do it
         * @enum {string}
         */
        group: 'at_gym' | 'no_equipment' | 'elsewhere' | 'skipped';
        /** @description `activity` of this request takes it */
        can_suggest: boolean;
      }[];
    };
    CardioWeek: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      week_start: string;
      /** @description A quarter less in a deload week; null when no cardio is planned */
      target_minutes: number | null;
      is_deload: boolean;
      done_minutes: number;
      /** @description 0 without a distance */
      done_meters: number;
      /** @description Still planned from the day on, not done yet */
      planned_minutes: number;
      /** @description Of the target, neither done nor planned */
      left_minutes: number;
      /** @description The share the blocks after lifting take */
      after_lifting_minutes: number;
      easy_sessions: number;
      hard_sessions: number;
      easy_done: number;
      hard_done: number;
      /** @description A first week, or the first after a break: easy only */
      is_easy_start: boolean;
      /** @description Weeks with cardio right before this one, up to 12 */
      weeks_in_a_row: number;
      /** @description Seconds in zones 1 to 5 */
      zone_seconds: number[];
      /** @description The next session that fills what is left; null when nothing is */
      suggestion: {
        activity:
          | (
              | 'run'
              | 'treadmill'
              | 'rowing'
              | 'bike'
              | 'air-bike'
              | 'elliptical'
              | 'stairs'
              | 'ski-erg'
              | 'jump-rope'
              | 'walk'
              | 'swim'
              | 'cycle'
              | 'hike'
              | 'other'
            )
          | null;
        minutes: number;
        /** @enum {string} */
        effort: 'easy' | 'hard';
      } | null;
    };
    CatalogExercise: {
      /** @description `lib.<id>` for an exercise of the bundled library */
      id: string;
      name: string;
      primary_muscles: string[];
      secondary_muscles: string[];
      equipment: string[];
      /** @enum {string} */
      source: 'library' | 'program' | 'own';
      is_archived: boolean;
      /** @description How its sets are recorded: numeric, text, time, distance; null is weight and reps */
      input_mode: string | null;
      /** @description The library exercise it is or is paired with; `-` when the lifter unpaired it */
      library_id: string | null;
    };
    CatalogPlan: {
      id: string;
      /**
       * @description What adding it makes: `program` a program under this id, `folder` a folder of routines, `starter_program` and `starter_routine` a copy of a small plan
       * @enum {string}
       */
      form: 'program' | 'folder' | 'starter_program' | 'starter_routine';
      /** @enum {string} */
      type: 'program' | 'specialization' | 'routines';
      name: string;
      summary: string;
      version: string | null;
      /** @description 0 for a plan without weeks */
      weeks: number;
      /** @description How many days a week of the plan takes where it is not seven, e.g. 10 */
      cycle_days: number | null;
      /** @description Training days a week; null for a single routine */
      days_per_week: {
        fewest: number;
        most: number;
      } | null;
      /** @description Empty when it is not known */
      levels: ('beginner' | 'intermediate' | 'advanced')[];
      /** @enum {string} */
      audience: 'all' | 'women' | 'men';
      goals: ('hypertrophy' | 'powerbuilding' | 'oneLift' | 'comeback' | 'shortOnTime')[];
      split: ('fullBody' | 'upperLower' | 'pushPullLegs' | 'bodyPart')[];
      equipment: string[];
      /**
       * @description `owner`: only the accounts of the owner of this server see it
       * @enum {string}
       */
      visibility: 'owner' | 'everyone';
      /** @description Whether the lifter has it, or something left of a copy of it */
      is_owned: boolean;
      /** @description The lifter's program made of it */
      owned_program_id: string | null;
    };
    CatalogPlanAddInput: {
      /** @description Id of the one day of a folder to add, in no folder; left out: the whole plan */
      routine?: string;
    } | null;
    CatalogPlanAdded: {
      /**
       * @description `started`: added, and the program the lifter follows now
       * @enum {string}
       */
      outcome: 'added' | 'started' | 'already_owned';
      program_id: string | null;
      folder_id: string | null;
      routine_ids: string[];
      /** @description How many exercises the lifter did not have before */
      exercises: number;
    };
    CatalogPlanDay: {
      id: string;
      name: string;
      note?: string;
      effort?: unknown;
      progression?: unknown;
      /** @description As the week has them; none on a day of rest */
      slots: components['schemas']['SlotDocument'][];
    };
    CatalogPlanDetail: {
      id: string;
      /**
       * @description What adding it makes: `program` a program under this id, `folder` a folder of routines, `starter_program` and `starter_routine` a copy of a small plan
       * @enum {string}
       */
      form: 'program' | 'folder' | 'starter_program' | 'starter_routine';
      /** @enum {string} */
      type: 'program' | 'specialization' | 'routines';
      name: string;
      summary: string;
      version: string | null;
      /** @description 0 for a plan without weeks */
      weeks: number;
      /** @description How many days a week of the plan takes where it is not seven, e.g. 10 */
      cycle_days: number | null;
      /** @description Training days a week; null for a single routine */
      days_per_week: {
        fewest: number;
        most: number;
      } | null;
      /** @description Empty when it is not known */
      levels: ('beginner' | 'intermediate' | 'advanced')[];
      /** @enum {string} */
      audience: 'all' | 'women' | 'men';
      goals: ('hypertrophy' | 'powerbuilding' | 'oneLift' | 'comeback' | 'shortOnTime')[];
      split: ('fullBody' | 'upperLower' | 'pushPullLegs' | 'bodyPart')[];
      equipment: string[];
      /**
       * @description `owner`: only the accounts of the owner of this server see it
       * @enum {string}
       */
      visibility: 'owner' | 'everyone';
      /** @description Whether the lifter has it, or something left of a copy of it */
      is_owned: boolean;
      /** @description The lifter's program made of it */
      owned_program_id: string | null;
      description: string | null;
      techniques: {
        id: string;
        name: string;
        description: string | null;
      }[];
      /** @description Every week; ask for one with `week` */
      week_list: {
        number: number;
        label: string | null;
        note: string | null;
        /** @enum {string} */
        kind: 'normal' | 'intro' | 'deload';
      }[];
      /** @description The week asked for, with the days it trains; the routines of a folder */
      week: {
        number: number;
        label: string | null;
        note: string | null;
        /** @enum {string} */
        kind: 'normal' | 'intro' | 'deload';
        days: components['schemas']['CatalogPlanDay'][];
      };
      /** @description The exercises of the week, then those offered instead of them and those named by `percentOf` */
      exercises: components['schemas']['PlanExercise'][];
    };
    CheckInAnswersInput: {
      /** @description 1 (none) to 5 (very sore) */
      soreness: number;
      /** @description How rested: 1 (drained) to 5 (fresh) */
      rested: number;
      /** @description 1 (calm) to 5 (very stressed) */
      stress: number;
      /** @description For a night no watch recorded, with the wake time */
      bedtime?: string;
      /** @description On the wall clock, `23:05` */
      wakeTime?: string;
      /** @description 1 (poor) to 5 (great), with the two times */
      sleepQuality?: number;
      /** @description 30 to 130 bpm */
      restingHr?: number;
      /** @description 5 to 250 ms */
      hrv?: number;
    };
    CheckInDocument: {
      /** @description 1 (none) to 5 (very sore) */
      soreness: number;
      /** @description How rested: 1 (drained) to 5 (fresh) */
      rested: number;
      /** @description 1 (calm) to 5 (very stressed) */
      stress: number;
      /**
       * Format: date-time
       * @description When it was last saved
       */
      answeredAt: string;
      /** @description A night logged by hand: bedtime on the wall clock */
      bedtime?: string;
      wakeTime?: string;
      /** @description 1 (poor) to 5 (great), with the two times */
      sleepQuality?: number;
      /** @description Typed by the lifter, bpm */
      restingHr?: number;
      /** @description Typed by the lifter, ms */
      hrv?: number;
    } & {
      [key: string]: unknown;
    };
    CheckInDocumentInput: {
      /** @description 1 (none) to 5 (very sore) */
      soreness: number;
      /** @description How rested: 1 (drained) to 5 (fresh) */
      rested: number;
      /** @description 1 (calm) to 5 (very stressed) */
      stress: number;
      /**
       * Format: date-time
       * @description When it was last saved
       */
      answeredAt: string;
      /** @description A night logged by hand: bedtime on the wall clock */
      bedtime?: string;
      wakeTime?: string;
      /** @description 1 (poor) to 5 (great), with the two times */
      sleepQuality?: number;
      /** @description Typed by the lifter, bpm */
      restingHr?: number;
      /** @description Typed by the lifter, ms */
      hrv?: number;
    } & {
      [key: string]: unknown;
    };
    ChoiceScaleDocument: {
      /** @enum {string} */
      laterIs?: 'harder' | 'easier';
      /** @enum {string} */
      source?: 'own' | 'gymBands';
      /** @enum {string} */
      band?: 'assistance' | 'resistance' | 'addedToWeight';
      target?: string;
      values: ({
        label: string;
        color?: string;
        aka?: string[];
      } & {
        [key: string]: unknown;
      })[];
    } & {
      [key: string]: unknown;
    };
    ChoiceScaleDocumentInput: {
      /** @enum {string} */
      laterIs?: 'harder' | 'easier';
      /** @enum {string} */
      source?: 'own' | 'gymBands';
      /** @enum {string} */
      band?: 'assistance' | 'resistance' | 'addedToWeight';
      target?: string;
      values: ({
        label: string;
        color?: string;
        aka?: string[];
      } & {
        [key: string]: unknown;
      })[];
    } & {
      [key: string]: unknown;
    };
    CoachAssignInputInput: {
      /** @description Id of one of the coach's programs */
      program?: string;
      /** @description Ids of the coach's routines */
      routines?: string[];
      /** @description Id of one of the coach's routine folders */
      folder?: string;
      /** @description User ids of active clients */
      client_ids: string[];
    };
    CoachAssignResult: {
      results: {
        /** Format: uuid */
        client_user_id: string;
        programs: number;
        routines: number;
        folders: number;
        program_ids: string[];
        routine_ids: string[];
        folder_ids: string[];
      }[];
    };
    CoachClientCalendar: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      from: string;
      /**
       * Format: date
       * @example 2026-12-05
       */
      to: string;
      workouts: {
        id: string;
        title: string;
        /**
         * Format: date
         * @example 2026-12-05
         */
        day: string;
        started_at: string;
        finished: boolean;
      }[];
      planned: components['schemas']['CoachPlannedSession'][];
      notes: components['schemas']['DayNote'][];
    };
    CoachClientNote: {
      /** Format: uuid */
      id: string;
      body: string;
      created_at: string;
      updated_at: string;
    };
    CoachClientNoteTextInput: {
      body: string;
    };
    CoachClientProgram: {
      id: string;
      name: string;
      cycle: number;
      /** @description The week the client is in, from 1 */
      week: number;
      /** @description Weeks in the program; null without weeks */
      weeks: number | null;
      paused: boolean;
      /** @description The day the run begins when that is still to come; null once begun */
      starts_on: string | null;
      /** @description The client is in the last or second-to-last week */
      ends_soon: boolean;
    };
    CoachClientSummary: {
      client: components['schemas']['CoachedClient'];
      last_workout: components['schemas']['CoachOverviewWorkout'] | null;
      week: components['schemas']['CoachClientWeek'];
      program: components['schemas']['CoachClientProgram'] | null;
    };
    CoachClientWeek: {
      /**
       * Format: date
       * @description Monday of the week, UTC
       * @example 2026-12-05
       */
      start: string;
      /** @description Finished workouts started this week */
      done: number;
      /** @description Strength and cardio sessions planned this week; rest days are not counted */
      planned: number;
      /** @description Records set this week, one per exercise and kind, by the app's record rules */
      records: number;
    };
    CoachFeedEvent: {
      /**
       * @description day_skipped: the client skipped a day of their program run (title is its name)
       * @enum {string}
       */
      kind: 'workout_finished' | 'planned_missed' | 'day_skipped';
      at: string;
      client: components['schemas']['CoachedClient'];
      title: string | null;
      program_name: string | null;
      week_number: number | null;
      workout_id: string | null;
      records: number | null;
      planned_id: string | null;
      day: string | null;
    };
    CoachInvite: {
      /** Format: uuid */
      id: string;
      email: string | null;
      /** @enum {string} */
      status: 'pending' | 'accepted' | 'revoked' | 'expired';
      created_at: string;
      expires_at: string;
      accepted_at: string | null;
      revoked_at: string | null;
      relationship_id: string | null;
    };
    CoachInviteAccepted: {
      relationship: components['schemas']['CoachRelationship'];
      already_connected: boolean;
    };
    CoachInviteCreateInput: {
      /** @description Optional hint; no e-mail is sent */
      email?: string | null;
      /** @description Default 14 */
      expires_in_days?: number;
    };
    CoachInvitePreview: {
      /** Format: uuid */
      id: string;
      email: string | null;
      expires_at: string;
      coach: components['schemas']['CoachingPerson'];
      already_connected: boolean;
    };
    CoachInviteTokenInput: {
      token: string;
    };
    CoachNotification: {
      /** Format: uuid */
      id: string;
      /** @enum {string} */
      kind:
        | 'coach_request'
        | 'client_joined'
        | 'request_declined'
        | 'coach_ended'
        | 'client_left'
        | 'workout_finished'
        | 'planned_missed';
      payload: {
        [key: string]: unknown;
      };
      created_at: string;
      read_at: string | null;
    };
    CoachNotificationList: {
      notifications: components['schemas']['CoachNotification'][];
      unread_count: number;
    };
    CoachNotificationsReadInput: {
      /** @description Leave out to mark every notification */
      ids?: string[];
    };
    CoachOverview: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      today: string;
      /**
       * Format: date
       * @example 2026-12-05
       */
      week_start: string;
      clients: components['schemas']['CoachClientSummary'][];
      /** @description Finished workouts, planned sessions that passed undone and skipped program days, last 14 days, newest first */
      feed: components['schemas']['CoachFeedEvent'][];
    };
    CoachOverviewWorkout: {
      id: string;
      /** @description The workout's name, or its program day */
      title: string;
      started_at: string;
      completed_at: string | null;
      records: number;
    };
    CoachPlannedSession: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /**
       * @description strength or cardio session, or rest: an explicit rest day
       * @enum {string}
       */
      kind: 'strength' | 'cardio' | 'rest';
      /**
       * @description Place within the day, from 0
       * @default 0
       */
      sort_order: number;
      /** @default {} */
      document: components['schemas']['PlannedSessionDocument'];
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      created_at: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      edited_at: string;
      id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
      /**
       * @description missed: its day passed and nothing was trained; the feed and the notifications go by the same rule
       * @enum {string}
       */
      status: 'done' | 'missed' | 'today' | 'upcoming' | 'skipped';
    };
    CoachProfile: {
      /** Format: uuid */
      user_id: string;
      member_id: string;
      display_name: string | null;
      coach: components['schemas']['ActiveCoach'] | null;
      /** @description Active clients this lifter coaches */
      clients: number;
      /** @description Whether the coach side shows: the setting coaching.coachMode is on, or there is an active client */
      coach_mode: boolean;
    };
    CoachProfileChangeInput: {
      display_name?: string | null;
    };
    CoachRelationship: {
      /** Format: uuid */
      id: string;
      /** @enum {string} */
      status: 'pending' | 'active' | 'ended' | 'declined';
      /** @enum {string} */
      initiated_by: 'coach' | 'invite';
      created_at: string;
      accepted_at: string | null;
      ended_at: string | null;
      coach: components['schemas']['CoachingPerson'];
      client: components['schemas']['CoachingPerson'];
    };
    CoachRequestInputInput: {
      /** @description The client’s member id, with or without the dash */
      member_id: string;
    };
    CoachUnreadCount: {
      unread_count: number;
    };
    CoachedClient: {
      /** Format: uuid */
      user_id: string;
      member_id: string;
      display_name: string | null;
      /** Format: uuid */
      relationship_id: string;
      /** @description When the coaching link became active */
      since: string;
    };
    CoachingPerson: {
      /** Format: uuid */
      user_id: string;
      /** @description Shareable member id */
      member_id: string;
      display_name: string | null;
    };
    /** @enum {string} */
    Collection:
      | 'exercises'
      | 'gyms'
      | 'settings'
      | 'programs'
      | 'program_runs'
      | 'slot_changes'
      | 'routine_folders'
      | 'routines'
      | 'workouts'
      | 'workout_exercises'
      | 'logged_sets'
      | 'exercise_notes'
      | 'progress_resets'
      | 'week_plan_days'
      | 'day_moves'
      | 'planned_sessions'
      | 'day_notes'
      | 'body_weights'
      | 'body_measurements'
      | 'wellness_days'
      | 'wellness_check_ins';
    ConnectedApp: {
      /** Format: uuid */
      id: string;
      client_name: string;
      redirect_host: string;
      /** @description `write` always comes with `read`; empty for a checked app */
      scopes: ('read' | 'write')[];
      created_at: string;
      /** @description Kept to within a minute */
      last_used_at: string | null;
      /** @description The key of an app the owner of this server has checked; null for any other */
      verified: string | null;
    };
    CreatedApiKey: {
      /** Format: uuid */
      id: string;
      name: string;
      /** @description Visible start of the key, to tell keys apart */
      prefix: string;
      /** @description `write` always comes with `read` */
      scopes: ('read' | 'write')[];
      created_at: string;
      /** @description Kept to within a minute */
      last_used_at: string | null;
      revoked_at: string | null;
      /** @description The key itself. Shown only now: store it, the server cannot show it again */
      key: string;
    };
    CreatedCoachInvite: {
      /** Format: uuid */
      id: string;
      email: string | null;
      /** @enum {string} */
      status: 'pending' | 'accepted' | 'revoked' | 'expired';
      created_at: string;
      expires_at: string;
      accepted_at: string | null;
      revoked_at: string | null;
      relationship_id: string | null;
      /** @description The secret in the link; shown only once */
      token: string;
      /** @description Web invite link */
      url: string;
    };
    DataDeletion: {
      /** @description Rows deleted, without what hangs under them */
      deleted_rows: number;
      /** @description A coach manages the plan: the programs, routines, planned days and exercises stay */
      kept_coach_plan: boolean;
    };
    DayMoveData: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      from_day: string;
      /**
       * Format: date
       * @example 2026-12-05
       */
      to_day: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      moved_at: string;
    };
    DayMoveDataInput: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      from_day: string;
      /**
       * Format: date
       * @example 2026-12-05
       */
      to_day: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      moved_at: string;
    };
    DayNote: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /**
       * @description The planned session of that day the note is about; null for the whole day
       * @default null
       */
      planned_session_id: string | null;
      /** @description The note as the coach wrote it */
      body: string;
      /**
       * Format: uuid
       * @description User id of the coach who wrote it
       */
      author_id: string;
      /**
       * @description Display name of the coach when the note was written
       * @default null
       */
      author_name: string | null;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      written_at: string;
      /**
       * @description When the client marked it read; a new text clears it
       * @default null
       */
      read_at: string | null;
      id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
    };
    DayNoteData: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /**
       * @description The planned session of that day the note is about; null for the whole day
       * @default null
       */
      planned_session_id: string | null;
      /** @description The note as the coach wrote it */
      body: string;
      /**
       * Format: uuid
       * @description User id of the coach who wrote it
       */
      author_id: string;
      /**
       * @description Display name of the coach when the note was written
       * @default null
       */
      author_name: string | null;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      written_at: string;
      /**
       * @description When the client marked it read; a new text clears it
       * @default null
       */
      read_at: string | null;
    };
    DayNoteDataInput: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /**
       * @description The planned session of that day the note is about; null for the whole day
       * @default null
       */
      planned_session_id: string | null;
      /** @description The note as the coach wrote it */
      body: string;
      /**
       * Format: uuid
       * @description User id of the coach who wrote it
       */
      author_id: string;
      /**
       * @description Display name of the coach when the note was written
       * @default null
       */
      author_name: string | null;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      written_at: string;
      /**
       * @description When the client marked it read; a new text clears it
       * @default null
       */
      read_at: string | null;
    };
    DayNotePutInput: {
      /**
       * Format: date
       * @description The client's calendar day
       * @example 2026-12-05
       */
      day: string;
      /** @description A planned session of that day the note is about; left out for the whole day */
      planned_session_id?: string | null;
      body: string;
    };
    EasedPlan: {
      /** @description The same exercises with the sets they get; null when they stay as planned */
      slots: components['schemas']['SlotDocument'][] | null;
    };
    EasedPlanRequestInput: {
      slots: components['schemas']['SlotDocumentInput'][];
    };
    EquipmentCatalogue: {
      categories: {
        id: string;
        name: string;
        items: {
          id: string;
          name: string;
          /** @description Which part of `GymWeights` it is loaded with */
          weights: ('dumbbells' | 'kettlebells' | 'plates' | 'stack' | 'bands') | null;
          /** @description Other words to find it by, in lower case */
          words: string[];
        }[];
      }[];
      /** @description Ready-made lists to start a gym from */
      presets: {
        id: string;
        name: string;
        hint: string;
        equipment: string[];
      }[];
      /** @description Ready-made gyms to train at for one day, for `PUT /v1/gyms/active` */
      travel: {
        id: string;
        name: string;
      }[];
      /** @description What a gym that does not say is taken to have, in kilograms */
      usual_weights: {
        dumbbells: number[];
        kettlebells: number[];
        stack: {
          min: number;
          max: number;
          step: number;
        };
      };
    };
    EraseRequestInput: {
      /** @description `history`: deleted workouts with their exercises and sets, and deleted progress baselines; `wellness`: deleted days, check-ins and Readiness answers; `everything`: both, and every other deleted row but the settings */
      parts: ('history' | 'wellness' | 'everything')[];
    };
    Exercise: {
      name: string;
      /** @default [] */
      primary_muscles: string[];
      /** @default [] */
      secondary_muscles: string[];
      /** @default [] */
      equipment: string[];
      /** @default null */
      video_url: string | null;
      /** @default null */
      note: string | null;
      /** @default [] */
      substitution_ids: string[];
      /**
       * @description How sets are recorded by default: numeric, text, time, distance; null is weight and reps
       * @default null
       */
      input_mode: string | null;
      /** @enum {string} */
      source: 'library' | 'program' | 'own';
      /** @default null */
      library_id: string | null;
      /** @default [] */
      instructions: string[];
      /** @default false */
      is_archived: boolean;
      id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
    };
    ExerciseAlternative: {
      exercise_id: string;
      name: string;
      primary_muscles: string[];
      equipment: string[];
      /** @description The library exercise whose movement it shows: the one it is, is paired with or is named like; null for one the library does not have, `-` when the lifter said it is none of them */
      movement_id: string | null;
      thumbnail_url: string | null;
      /** @description The lifter has logged sets of it */
      trained: boolean;
      /** @description Ids of the equipment it needs that the gym does not have; none without a gym */
      missing: string[];
    };
    ExerciseAlternatives: {
      /** @description Where the lifter trains today; null without a gym, then nothing is ruled out */
      gym: {
        id: string;
        name: string;
      } | null;
      /** @description The exercise the program itself has in the slot; null outside a program */
      original_exercise_id: string | null;
      /** @description What is done in the slot now */
      current: components['schemas']['ExerciseAlternative'] | null;
      /** @description The program's own exercise when another is done, then the plan's alternatives */
      planned: components['schemas']['ExerciseAlternative'][];
      /** @description Others for the same muscle that the gym allows, best first */
      suggested: components['schemas']['ExerciseAlternative'][];
    };
    ExerciseChangeInput: {
      name?: string;
      /** @description Muscle names as the library spells them */
      primary_muscles?: string[];
      secondary_muscles?: string[];
      equipment?: string[];
      /** @description How its sets are logged by default: weight and reps (numeric, also null), a load in words, time, or time and distance */
      input_mode?: ('numeric' | 'text' | 'time' | 'distance') | null;
      /** @description Null or blank for none */
      note?: string | null;
      /** @description A link to a video of it */
      video_url?: string | null;
      /** @description An archived exercise leaves the lists */
      is_archived?: boolean;
    };
    ExerciseData: {
      name: string;
      /** @default [] */
      primary_muscles: string[];
      /** @default [] */
      secondary_muscles: string[];
      /** @default [] */
      equipment: string[];
      /** @default null */
      video_url: string | null;
      /** @default null */
      note: string | null;
      /** @default [] */
      substitution_ids: string[];
      /**
       * @description How sets are recorded by default: numeric, text, time, distance; null is weight and reps
       * @default null
       */
      input_mode: string | null;
      /** @enum {string} */
      source: 'library' | 'program' | 'own';
      /** @default null */
      library_id: string | null;
      /** @default [] */
      instructions: string[];
      /** @default false */
      is_archived: boolean;
    };
    ExerciseDataInput: {
      name: string;
      /** @default [] */
      primary_muscles: string[];
      /** @default [] */
      secondary_muscles: string[];
      /** @default [] */
      equipment: string[];
      /** @default null */
      video_url: string | null;
      /** @default null */
      note: string | null;
      /** @default [] */
      substitution_ids: string[];
      /**
       * @description How sets are recorded by default: numeric, text, time, distance; null is weight and reps
       * @default null
       */
      input_mode: string | null;
      /** @enum {string} */
      source: 'library' | 'program' | 'own';
      /** @default null */
      library_id: string | null;
      /** @default [] */
      instructions: string[];
      /** @default false */
      is_archived: boolean;
    };
    ExerciseDetail: {
      name: string;
      /** @default [] */
      primary_muscles: string[];
      /** @default [] */
      secondary_muscles: string[];
      /** @default [] */
      equipment: string[];
      /** @default null */
      video_url: string | null;
      /** @default null */
      note: string | null;
      /** @default [] */
      substitution_ids: string[];
      /**
       * @description How sets are recorded by default: numeric, text, time, distance; null is weight and reps
       * @default null
       */
      input_mode: string | null;
      /** @enum {string} */
      source: 'library' | 'program' | 'own';
      /** @default null */
      library_id: string | null;
      /** @default [] */
      instructions: string[];
      /** @default false */
      is_archived: boolean;
      id: string;
      /** @description Null for an exercise of the library the lifter never changed */
      updated_at: string | null;
      /** @description Tips and the values shown in empty sets count from the last workout started by then; null: from all of them */
      counts_from: string | null;
    };
    ExerciseHistory: {
      exercise: {
        id: string;
        name: string | null;
      };
      records: {
        heaviestWeight: {
          value: number;
          workoutId: string;
          startedAt: string;
        } | null;
        /** @description Epley estimate from sets of up to 12 reps */
        bestOneRepMax: {
          value: number;
          workoutId: string;
          startedAt: string;
        } | null;
        mostReps: {
          value: number;
          workoutId: string;
          startedAt: string;
        } | null;
        /** @description Weight × reps of the work sets of one workout */
        bestSessionVolume: {
          value: number;
          workoutId: string;
          startedAt: string;
        } | null;
        longestSeconds: {
          value: number;
          workoutId: string;
          startedAt: string;
        } | null;
        longestMeters: {
          value: number;
          workoutId: string;
          startedAt: string;
        } | null;
        /** @description Seconds per kilometre of the fastest work set with a time and a distance; lower is better */
        fastestPace: {
          value: number;
          workoutId: string;
          startedAt: string;
        } | null;
      };
      /** @description The heaviest weight for each number of reps, 1 to 12, as the app shows them; a set counts for its reps and every lower count */
      repRecords: {
        reps: number;
        /** @description Kilograms */
        weight: number;
        /** @description Reps of the set behind it; more than `reps` where a longer set was heavier */
        setReps: number;
        workoutId: string;
        startedAt: string;
      }[];
      sessions: {
        workoutId: string;
        startedAt: string;
        /** @description Sets that are not warm-ups and hold reps, a weight, a distance, or a time (not a hold) */
        workSets: number;
        topWeight: number | null;
        topReps: number | null;
        bestOneRepMax: number | null;
        volume: number;
        /** @description Distance of the work sets together */
        meters: number | null;
        /** @description Time of the work sets together */
        seconds: number | null;
        /** @description Seconds per kilometre over the work sets with a time and a distance */
        pace: number | null;
      }[];
      session_count: number;
    };
    ExerciseNote: {
      id: string;
      text: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      created_at: string;
      edited_at: string | null;
      /** @description Where in the program it was written */
      cycle: number | null;
      week_number: number | null;
    };
    ExerciseNoteData: {
      exercise_id: string;
      body: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      created_at: string;
      /** @default null */
      edited_at: string | null;
      /** @default null */
      program_id: string | null;
      /** @default null */
      cycle: number | null;
      /** @default null */
      week_number: number | null;
      /** @default null */
      day_id: string | null;
      /**
       * @description The note's place among the exercise's notes, from 0; the first is the one a workout shows. Null for a note never placed: those follow the placed ones, newest first
       * @default null
       */
      sort_order: number | null;
    };
    ExerciseNoteDataInput: {
      exercise_id: string;
      body: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      created_at: string;
      /** @default null */
      edited_at: string | null;
      /** @default null */
      program_id: string | null;
      /** @default null */
      cycle: number | null;
      /** @default null */
      week_number: number | null;
      /** @default null */
      day_id: string | null;
      /**
       * @description The note's place among the exercise's notes, from 0; the first is the one a workout shows. Null for a note never placed: those follow the placed ones, newest first
       * @default null
       */
      sort_order: number | null;
    };
    ExerciseOutOfReach: {
      exercise_id: string;
      /** @description What the gym lacks for it */
      equipment: string[];
    };
    ExercisePercentLoad: {
      /** @description The `exercise` of the slot */
      exercise_id: string;
      /** @description Whose one-rep max it counts from: `percentOf` of the slot, else its exercise */
      max_of: string;
      /** @description The best Epley estimate of the last 120 days, of sets up to 12 reps; null while the log tells none */
      one_rep_max_kg: number | null;
      /** @description Each percentage with its weight, taken down to what the lifter can load in the gym they train at; empty while no weight can be told (no maximum yet, a bodyweight exercise) */
      loads: {
        /** @description As the planned set has it: `75`, `75-80` */
        percent: string;
        from_kg: number;
        /** @description The same as `from_kg` for a single percentage */
        to_kg: number;
      }[];
      /** @description The exercise the maximum is of */
      max_of_name: string | null;
    };
    ExerciseProgress: {
      period: components['schemas']['StatsPeriod'];
      /** @description The exercise over the period; null when it was never trained */
      summary: {
        exercise_id: string;
        name: string | null;
        muscles: string[];
        is_cardio: boolean;
        /**
         * Format: date-time
         * @example 2026-12-05T10:00:00.000000Z
         */
        last_at: string;
        sessions_ever: number;
        /** @description In the period, as everything below */
        sessions: number;
        sessions_before: number | null;
        sets: number;
        volume: number;
        meters: number;
        seconds: number;
        top: {
          weight: number | null;
          reps: number | null;
          seconds: number | null;
          meters: number | null;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          started_at: string;
          workout_id: string;
        } | null;
        one_rep_max: number | null;
        /** @description Seconds per kilometre of the fastest session */
        pace: number | null;
        /** @description Of the estimated max between the halves of the period */
        change: number | null;
        /** @enum {string} */
        measure: 'oneRepMax' | 'weight' | 'reps' | 'seconds' | 'meters';
        /** @description What `measure` names, of each session */
        series: {
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          at: string;
          workout_id: string;
          value: number;
        }[];
      } | null;
      exercise_id: string;
      name: string | null;
      muscles: string[];
      is_cardio: boolean;
      records: {
        heaviest_weight: {
          value: number;
          workout_id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          started_at: string;
        } | null;
        best_one_rep_max: {
          value: number;
          workout_id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          started_at: string;
        } | null;
        most_reps: {
          value: number;
          workout_id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          started_at: string;
        } | null;
        best_session_volume: {
          value: number;
          workout_id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          started_at: string;
        } | null;
        longest_seconds: {
          value: number;
          workout_id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          started_at: string;
        } | null;
        longest_meters: {
          value: number;
          workout_id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          started_at: string;
        } | null;
        fastest_pace: {
          value: number;
          workout_id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          started_at: string;
        } | null;
      };
      rep_records: {
        reps: number;
        weight: number;
        set_reps: number;
        workout_id: string;
        /**
         * Format: date-time
         * @example 2026-12-05T10:00:00.000000Z
         */
        started_at: string;
      }[];
      /** @description The bests of an exercise whose load is picked from a list, such as a band */
      list_records: {
        hardest: {
          /** @description The value of the list, by its name now */
          label: string;
          /** @description Of a band, `#RRGGBB` */
          color: string | null;
          reps: number | null;
          workout_id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          started_at: string;
          /** @description Kilograms: the middle of what the band pulls, or bodyweight less it where it helps; null when a number is missing */
          estimated_weight: number | null;
        };
        /** @description One per value, the hardest first */
        most_reps: {
          /** @description The value of the list, by its name now */
          label: string;
          /** @description Of a band, `#RRGGBB` */
          color: string | null;
          reps: number | null;
          workout_id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          started_at: string;
        }[];
        steps: components['schemas']['ListSteps'];
      } | null;
      /** @description Newest first */
      events: {
        workout_id: string;
        /**
         * Format: date-time
         * @example 2026-12-05T10:00:00.000000Z
         */
        started_at: string;
        exercise_id: string;
        /** @enum {string} */
        kind: 'weight' | 'oneRepMax' | 'reps' | 'volume' | 'distance' | 'duration' | 'pace';
        /** @description Kilograms, reps, metres or seconds; for a pace seconds per kilometre */
        value: number;
        /** @description The best it beat */
        previous: number;
        /** @description Of the set behind that best: as many reps with more weight are a record too */
        previous_weight: number | null;
        weight: number | null;
        reps: number | null;
        seconds: number | null;
        meters: number | null;
      }[];
      stalled: {
        exercise_id: string;
        best: number;
        /**
         * Format: date-time
         * @example 2026-12-05T10:00:00.000000Z
         */
        since: string;
        weeks: number;
        sessions_since: number;
      } | null;
      trend: {
        exercise_id: string;
        /** @enum {string} */
        measure: 'oneRepMax' | 'highReps';
        earlier: {
          weight: number;
          reps: number;
          /** @description Counted into the estimate when every set compared has it */
          rir: number | null;
          /** @description Estimated one-rep max; a score to compare with for high reps */
          estimate: number;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          at: string;
        };
        recent: {
          weight: number;
          reps: number;
          /** @description Counted into the estimate when every set compared has it */
          rir: number | null;
          /** @description Estimated one-rep max; a score to compare with for high reps */
          estimate: number;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          at: string;
        };
        sessions: number;
        counts_rir: boolean;
        /** @description 0.04 is 4 % up */
        change: number;
        /** @enum {string} */
        direction: 'up' | 'flat' | 'down';
      } | null;
      /** @description Newest first */
      sessions: {
        workout_id: string;
        /**
         * Format: date-time
         * @example 2026-12-05T10:00:00.000000Z
         */
        started_at: string;
        is_in_period: boolean;
        name: string | null;
        program: {
          program_id: string;
          name: string | null;
          cycle: number;
          week_number: number;
          day_id: string;
        } | null;
        /** @enum {string} */
        week_kind: 'normal' | 'intro' | 'deload';
        work_sets: number;
        top_weight: number | null;
        top_reps: number | null;
        best_one_rep_max: number | null;
        most_reps: number | null;
        total_reps: number;
        volume: number;
        meters: number | null;
        seconds: number | null;
        pace: number | null;
        records: ('weight' | 'oneRepMax' | 'reps' | 'volume' | 'distance' | 'duration' | 'pace')[];
        sets: {
          type: string;
          weight: number | null;
          weight_text: string | null;
          reps: number | null;
          seconds: number | null;
          meters: number | null;
          rir: number | null;
          heart_rate: number | null;
        }[];
      }[];
    };
    ExercisesOutOfReach: {
      exercises: components['schemas']['ExerciseOutOfReach'][];
    };
    ExercisesOverTime: {
      period: components['schemas']['StatsPeriod'];
      /** @description Every exercise ever logged, the one trained last first */
      exercises: {
        exercise_id: string;
        name: string | null;
        muscles: string[];
        is_cardio: boolean;
        /**
         * Format: date-time
         * @example 2026-12-05T10:00:00.000000Z
         */
        last_at: string;
        sessions_ever: number;
        /** @description In the period, as everything below */
        sessions: number;
        sessions_before: number | null;
        sets: number;
        volume: number;
        meters: number;
        seconds: number;
        top: {
          weight: number | null;
          reps: number | null;
          seconds: number | null;
          meters: number | null;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          started_at: string;
          workout_id: string;
        } | null;
        one_rep_max: number | null;
        /** @description Seconds per kilometre of the fastest session */
        pace: number | null;
        /** @description Of the estimated max between the halves of the period */
        change: number | null;
        /** @enum {string} */
        measure: 'oneRepMax' | 'weight' | 'reps' | 'seconds' | 'meters';
        /** @description What `measure` names, of each session */
        series: {
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          at: string;
          workout_id: string;
          value: number;
        }[];
      }[];
    };
    ForbiddenProblem: {
      type: string;
      title: string;
      status: number;
      /** @description Machine-readable error code; clients translate it to user text */
      code: string;
      request_id: string;
      /**
       * @description With capability_required: what the account may not use on this server
       * @enum {string}
       */
      capability?: 'sync' | 'api' | 'coach' | 'coach_api' | 'publish';
      /** @description With capability_required: where the lifter sees and changes what they may use */
      help_url?: string;
    };
    GettingStarted: {
      /** @description The first start is still ahead: not finished or skipped on any device, and no workout, program or routine yet */
      setup_needed: boolean;
      /** @description The step the first start was left at */
      setup_step: string | null;
      /** @description Whether Home lists the first steps: until the first workout, or until hidden */
      list_shown: boolean;
      /** @description gym: has a gym; plan: follows a program or has a routine; history: brought it along or starts fresh; workout: finished one */
      steps: {
        /** @enum {string} */
        step: 'gym' | 'plan' | 'history' | 'workout';
        done: boolean;
      }[];
    };
    GuidedResult: {
      /**
       * @description What the session was for
       * @enum {string}
       */
      intent: 'fatBurn' | 'endurance' | 'tempo' | 'intervals';
      /** @description In the zones its main parts asked for */
      in_range_seconds: number;
      /** @description Of the main parts with a heart rate */
      measured_seconds: number;
    };
    Gym: {
      name: string;
      /**
       * @description Ids of the equipment catalogue (such as dumbbell, leg-press); any id is kept
       * @default []
       */
      equipment: string[];
      /** @default 0 */
      position: number;
      /** @default null */
      note: string | null;
      /** @default null */
      weights: components['schemas']['GymWeights'] | null;
      id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
      /** @description The equipment as items of the catalogue, in its order: a word of an older gym stands for its items, an id this server does not know is left out */
      items: string[];
    };
    GymBand: {
      /** @description #RRGGBB */
      color: string;
      /** @description What the lifter calls it, e.g. "Light" */
      name?: string;
      /** @description Least pull, in kilograms */
      minKg?: number;
      /** @description Most pull, in kilograms */
      maxKg?: number;
      /** @description How many; one when absent */
      count?: number;
    } & {
      [key: string]: unknown;
    };
    GymBandInput: {
      /** @description #RRGGBB */
      color: string;
      /** @description What the lifter calls it, e.g. "Light" */
      name?: string;
      /** @description Least pull, in kilograms */
      minKg?: number;
      /** @description Most pull, in kilograms */
      maxKg?: number;
      /** @description How many; one when absent */
      count?: number;
    } & {
      [key: string]: unknown;
    };
    GymChangeInput: {
      name?: string;
      /** @description Ids of `GET /v1/gyms/equipment`; an unknown id is kept as it is */
      equipment?: string[];
      /** @description Null or blank for none */
      note?: string | null;
      /** @description Which weights the gym has, replaced as a whole; null when it does not say */
      weights?: components['schemas']['GymWeightsInput'] | null;
    };
    GymChoiceInput:
      | {
          /** @description Null for no gym: every exercise is offered */
          gym_id: string | null;
          /**
           * @description For today only; null or the usual gym then ends a choice made for today
           * @default false
           */
          only_today: boolean;
        }
      | {
          /** @enum {string} */
          travel: 'hotel' | 'bodyweight' | 'outdoors';
        };
    GymData: {
      name: string;
      /**
       * @description Ids of the equipment catalogue (such as dumbbell, leg-press); any id is kept
       * @default []
       */
      equipment: string[];
      /** @default 0 */
      position: number;
      /** @default null */
      note: string | null;
      /** @default null */
      weights: components['schemas']['GymWeights'] | null;
    };
    GymDataInput: {
      name: string;
      /**
       * @description Ids of the equipment catalogue (such as dumbbell, leg-press); any id is kept
       * @default []
       */
      equipment: string[];
      /** @default 0 */
      position: number;
      /** @default null */
      note: string | null;
      /** @default null */
      weights: components['schemas']['GymWeightsInput'] | null;
    };
    GymNow: {
      /** @description The gym trained at now; null when none is chosen and every exercise is offered */
      gym: {
        id: string;
        name: string;
        items: string[];
        weights: components['schemas']['GymWeights'] | null;
      } | null;
      usual_gym_id: string | null;
      /** @description Chosen for today only; tomorrow it is the usual gym again */
      only_today: boolean;
      /** @description Which ready-made gym it is, on a day away */
      travel: string | null;
    };
    GymPlates: {
      /** @description The barbell */
      bar?: number;
      /** @description The empty handle of one loadable dumbbell */
      dumbbell?: number;
      /** @description A second bar, such as an EZ bar */
      otherBar?: number;
      /** @description One plate of each size */
      plates?: number[];
    } & {
      [key: string]: unknown;
    };
    GymPlatesInput: {
      /** @description The barbell */
      bar?: number;
      /** @description The empty handle of one loadable dumbbell */
      dumbbell?: number;
      /** @description A second bar, such as an EZ bar */
      otherBar?: number;
      /** @description One plate of each size */
      plates?: number[];
    } & {
      [key: string]: unknown;
    };
    GymStack: {
      min: number;
      max: number;
      step: number;
    } & {
      [key: string]: unknown;
    };
    GymStackInput: {
      min: number;
      max: number;
      step: number;
    } & {
      [key: string]: unknown;
    };
    GymWeightCount: {
      kg: number;
      count: number;
    } & {
      [key: string]: unknown;
    };
    GymWeightCountInput: {
      kg: number;
      count: number;
    } & {
      [key: string]: unknown;
    };
    /** @description Weights the gym has, in kilograms */
    GymWeights: {
      /** @description Each fixed dumbbell, once per pair */
      dumbbells?: number[];
      /** @description Each kettlebell weight, once */
      kettlebells?: number[];
      /** @description How many kettlebells of a weight there are; a weight not listed counts one. Absent when the gym has not said, and then nothing is limited by how many there are */
      kettlebellCounts?: components['schemas']['GymWeightCount'][];
      plates?: components['schemas']['GymPlates'];
      stack?: components['schemas']['GymStack'];
      /** @description The bands, lightest first: the order is the ladder a set picks a band from. Absent when the gym has not listed them (bands of any colour) */
      bands?: components['schemas']['GymBand'][];
    } & {
      [key: string]: unknown;
    };
    /** @description Weights the gym has, in kilograms */
    GymWeightsInput: {
      /** @description Each fixed dumbbell, once per pair */
      dumbbells?: number[];
      /** @description Each kettlebell weight, once */
      kettlebells?: number[];
      /** @description How many kettlebells of a weight there are; a weight not listed counts one. Absent when the gym has not said, and then nothing is limited by how many there are */
      kettlebellCounts?: components['schemas']['GymWeightCountInput'][];
      plates?: components['schemas']['GymPlatesInput'];
      stack?: components['schemas']['GymStackInput'];
      /** @description The bands, lightest first: the order is the ladder a set picks a band from. Absent when the gym has not listed them (bands of any colour) */
      bands?: components['schemas']['GymBandInput'][];
    } & {
      [key: string]: unknown;
    };
    HistoryDeletion: {
      deleted_workouts: number;
      /** @description Progress baselines (`progress_resets`) that went with them */
      deleted_baselines: number;
    };
    HistoryFileInput: {
      /**
       * @description The app the file was exported from; `soretoday` is this app’s own workouts.csv
       * @enum {string}
       */
      format: 'hevy' | 'strong' | 'fitnotes' | 'fitbod' | 'soretoday';
      /** @description The CSV file, as it is */
      text: string;
      /**
       * @description The unit of the weights where the file does not say it; the lifter’s own if left out
       * @enum {string}
       */
      weight_unit?: 'kg' | 'lb';
      /** @description The zone of the clock the workouts were logged by, such as `Europe/Bratislava` */
      time_zone: string;
      /**
       * @description Exercises the lifter chose for names of the file, by the name
       * @default {}
       */
      picked: {
        [key: string]: string;
      };
      /**
       * @description Takes in workouts that are nothing but a walk too. Only `fitbod` has them: it keeps every walk of the phone as a workout
       * @default false
       */
      include_walks: boolean;
    };
    HistoryImportResult: {
      added_workouts: number;
      updated_workouts: number;
      set_count: number;
      created_exercises: number;
      note_count: number;
    };
    HistoryPreview: {
      /** @enum {string} */
      format: 'hevy' | 'strong' | 'fitnotes' | 'fitbod' | 'soretoday';
      /**
       * @description The unit the weights were read in
       * @enum {string}
       */
      weight_unit: 'kg' | 'lb';
      /** @description Whether the file says its unit; when not, ask */
      is_unit_stated: boolean;
      /** @description Workouts that are not in the log yet */
      new_workouts: number;
      /** @description Workouts an earlier import of the file brought; they are written again as the file has them */
      known_workouts: number;
      /** @description Workouts of this app’s own export that are still in the log; they are left out */
      own_workouts: number;
      set_count: number;
      note_count: number;
      /** @description Rows with no date, no exercise or nothing measured */
      skipped_rows: number;
      /** @description Workouts of the file that are nothing but a walk; they come in only with `include_walks` */
      walk_workouts: number;
      first_day: string | null;
      last_day: string | null;
      /** @description The exercises of the file, A to Z */
      names: components['schemas']['ImportedName'][];
    };
    HistoryProblem: {
      type: string;
      title: string;
      status: number;
      /** @description `history_empty`, `history_missing_column`, `history_no_sets`, `history_too_long`, `history_unreadable` or `unknown_exercise` */
      code: string;
      request_id: string;
      /** @description With history_missing_column: the column */
      column?: string;
      /**
       * @description With history_missing_column: the app the file looks to be from
       * @enum {string}
       */
      looks_like?: 'hevy' | 'strong' | 'fitnotes' | 'fitbod' | 'soretoday';
      /** @description With history_too_long */
      max_rows?: number;
    };
    ImportedName: {
      /** @description As the file writes it */
      name: string;
      set_count: number;
      exercise_id: string;
      /** @description The exercise it is taken in as */
      exercise_name: string;
      /**
       * @description `matched` in the library or among the lifter’s exercises, `picked` by the lifter, or `created`: nothing fits, a new exercise of their own is made
       * @enum {string}
       */
      origin: 'matched' | 'picked' | 'created';
    };
    Instance: {
      /** @description Shown to the lifter before they sign in here */
      name: string;
      api_version: number;
      commit: string | null;
      auth: {
        /** @constant */
        kind: 'supabase';
        url: string;
        /** @description Public by design; null when the operator has not set it (no sign-in from the app) */
        publishable_key: string | null;
        providers: ('email' | 'apple' | 'google')[];
      };
      urls: {
        web: string;
        mcp: string | null;
        /** @description Where a lifter manages the account on this instance */
        account: string;
        /** @description Source code of the running version (AGPL-3.0 §13) */
        source: string | null;
      };
      /** @description An app connects to the MCP server by signing in; otherwise it needs an API key */
      mcp_sign_in: boolean;
      entitlements: {
        /** @enum {string} */
        mode: 'open' | 'managed';
      };
    };
    LastTime: {
      exercise_id: string;
      workout_id: string;
      /**
       * Format: date-time
       * @description Start of the workout
       * @example 2026-12-05T10:00:00.000000Z
       */
      started_at: string;
      program_id: string | null;
      cycle: number | null;
      /** @description The week of the program it was in */
      week_number: number | null;
      /** @description Warm-ups first, in the order of the sheet */
      sets: components['schemas']['LoggedSet'][];
    };
    LastTimes: {
      exercises: components['schemas']['LastTime'][];
    };
    ListSteps: {
      /** @description The list, the easiest value first */
      values: {
        label: string;
        color: string | null;
      }[];
      /** @description The hardest set of each of the last twelve workouts, the earliest first */
      points: {
        /** @description Its place in `values` */
        value: number;
        reps: number | null;
        workout_id: string;
        /**
         * Format: date-time
         * @example 2026-12-05T10:00:00.000000Z
         */
        started_at: string;
      }[];
    };
    LiveExercise: {
      /** @description Tells the exercises of the workout apart: `<slot id>/<exercise id>` */
      key: string;
      /** @description Its name in `order_exercises` */
      place: string;
      exercise_id: string;
      /** @description The slot its sets are logged under */
      slot_id: string | null;
      /** @description Its slot of the plan; null outside the plan */
      slot: components['schemas']['SlotDocument'] | null;
      name: string | null;
      equipment: string[];
      primary_muscles: string[];
      /** @description `numeric`, `time`, `text`, `distance` or `choice` */
      input_mode: string;
      /** @description With `choice`, what the load is picked from, in order; the bands of the gym trained at now where the plan or the exercise goes by bands */
      choices:
        | {
            label: string;
            /** @description #RRGGBB */
            color: string | null;
            /** @description Other names a logged set may carry for it */
            aka: string[];
          }[]
        | null;
      /** @description The named technique of its last sets, as the program explains it */
      technique: {
        name: string;
        description: string | null;
      } | null;
      /** @description The weight entered is added to the lifter's own */
      bodyweight: boolean;
      /** @description What plates go on; null where they make no sense */
      bar:
        | ('barbell' | 'dumbbell' | 'otherBar' | 'ezBar' | 'smithMachine' | 'trapBar' | 'none')
        | null;
      skipped: boolean;
      /** @description Completed with sets left undone */
      completed_at: string | null;
      /** @description Done in place of the slot's exercise in this workout */
      swapped: boolean;
      removable: boolean;
      /** @description Where a change of its plan can be kept for later workouts; null for today only */
      lasting: ('routine' | 'program') | null;
      /** @description When it was trained last before this workout; null the first time */
      last_time?: {
        /**
         * Format: date-time
         * @description The start of the workout
         * @example 2026-12-05T10:00:00.000000Z
         */
        at: string;
        /** @description Of a program that goes by weeks */
        week: number | null;
      } | null;
      /** @description The heaviest weight lifted in it before this workout; a heavier set with reps is a record */
      best_weight: number | null;
      /** @description Earlier workouts are left out of its suggestions; null counts them all */
      counts_from: string | null;
      /** @description What the last working set is held against; null with nothing to compare */
      week_before: components['schemas']['WeekBefore'] | null;
      /** @description The lifter's notes on it, the first shown */
      notes: components['schemas']['ExerciseNote'][];
      extra_sets: {
        [key: string]: number;
      };
      removed_sets: {
        [key: string]: number[];
      };
      /** @description Trained as a week that is not to be pushed: its effort is a limit, not a goal */
      easy_week: ('intro' | 'deload') | null;
      /** @description The highest RIR its sets aim for in such a week */
      effort_limit: number | null;
      /** @description Days since anything was trained, when no weight should go up */
      break_days: number | null;
      /** @description The next step of its progression rule; null without one and in an easy week */
      progression: components['schemas']['ProgressionStep'] | null;
      /** @description What the planned `percent`s come to for the lifter; null where its plan has none */
      percent_load: components['schemas']['ExercisePercentLoad'] | null;
      /** @description How its planned sets are led as one cardio session; null for plain sets */
      guide: components['schemas']['CardioGuide'] | null;
      /** @description Every set asked for or logged, in order */
      lines: components['schemas']['LiveSet'][];
    };
    LiveSet: {
      /** @description Kind of set; known values: warmup, working, drop, partial, hold, myoRep, extension */
      type: string;
      /** @description Place among the sets of its type, from 0 */
      set_index: number;
      /** @description On top of the plan: added by the lifter, or logged beyond it */
      extra: boolean;
      /** @description False for the last set that counts */
      removable: boolean;
      planned: components['schemas']['PlannedSetDocument'] | null;
      logged: components['schemas']['LoggedSet'] | null;
      /** @description The same set in the last workout the exercise was trained in */
      previous: components['schemas']['SetValues'] | null;
      /** @description What to fill the fields with without a `tip`: what the plan itself asks for as a percentage of a known one-rep max, else the best earlier set of this place */
      suggested: components['schemas']['SetValues'] | null;
      /** @description What to do in this set and why, by the lifter's past, today's sets, the week, the gym and the progression rule; null where nothing can be said and in a finished workout */
      tip: components['schemas']['SetTip'] | null;
    };
    LiveWorkout: {
      id: string;
      /** @description Its own name, else that of its program day */
      name: string | null;
      program_name: string | null;
      program_id: string | null;
      week_number: number | null;
      day_id: string | null;
      routine_id: string | null;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      started_at: string;
      completed_at: string | null;
      paused_at: string | null;
      paused_seconds: number;
      /** @description The lifter's note on this workout */
      note: string | null;
      /** @description The note of its routine or program day */
      plan_note: string | null;
      /** @description Outside a program: its plan is its own and changes with it */
      is_free: boolean;
      /** @description Whether its program or routine tracks effort; null follows the setting */
      effort: ('on' | 'off') | null;
      /** @description How it was eased for the day's Readiness; null for a coach acting for the client */
      readiness: {
        /** @enum {string} */
        level: 'hold' | 'lighter';
        score: number | null;
        /** @description Only its cardio was made easier */
        cardio_only: boolean;
        /** @description What easing changed in its first eased cardio session; null without one */
        cardio_change: components['schemas']['CardioEaseChange'] | null;
      } | null;
      /** @description Logged sets, warm-ups and the parts of a cardio session left out */
      done_sets: number;
      /** @description Sets asked for, warm-ups and the parts of a cardio session left out */
      total_sets: number;
      exercises: components['schemas']['LiveExercise'][];
    };
    LoggedSet: {
      workout_exercise_id: string;
      /** @description Kind of set; known values: warmup, working, drop, partial, hold, myoRep, extension */
      type: string;
      set_index: number;
      /** @default null */
      weight: number | null;
      /** @default null */
      weight_text: string | null;
      /** @default null */
      reps: number | null;
      /** @default null */
      seconds: number | null;
      /**
       * @description Reps in reserve; null when the set has none (always for a warm-up)
       * @default null
       */
      rir: number | null;
      /** @default null */
      rest_seconds_actual: number | null;
      /**
       * @description Distance of the set in meters (cardio); null when it has none
       * @default null
       */
      meters: number | null;
      /** @default null */
      cardio: components['schemas']['CardioDetails'] | null;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      logged_at: string;
      /** @default null */
      modified_at: string | null;
      id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
    };
    LoggedSetData: {
      workout_exercise_id: string;
      /** @description Kind of set; known values: warmup, working, drop, partial, hold, myoRep, extension */
      type: string;
      set_index: number;
      /** @default null */
      weight: number | null;
      /** @default null */
      weight_text: string | null;
      /** @default null */
      reps: number | null;
      /** @default null */
      seconds: number | null;
      /**
       * @description Reps in reserve; null when the set has none (always for a warm-up)
       * @default null
       */
      rir: number | null;
      /** @default null */
      rest_seconds_actual: number | null;
      /**
       * @description Distance of the set in meters (cardio); null when it has none
       * @default null
       */
      meters: number | null;
      /** @default null */
      cardio: components['schemas']['CardioDetails'] | null;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      logged_at: string;
      /** @default null */
      modified_at: string | null;
    };
    LoggedSetDataInput: {
      workout_exercise_id: string;
      /** @description Kind of set; known values: warmup, working, drop, partial, hold, myoRep, extension */
      type: string;
      set_index: number;
      /** @default null */
      weight: number | null;
      /** @default null */
      weight_text: string | null;
      /** @default null */
      reps: number | null;
      /** @default null */
      seconds: number | null;
      /**
       * @description Reps in reserve; null when the set has none (always for a warm-up)
       * @default null
       */
      rir: number | null;
      /** @default null */
      rest_seconds_actual: number | null;
      /**
       * @description Distance of the set in meters (cardio); null when it has none
       * @default null
       */
      meters: number | null;
      /** @default null */
      cardio: components['schemas']['CardioDetailsInput'] | null;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      logged_at: string;
      /** @default null */
      modified_at: string | null;
    };
    /** @description A session of the plan, a program day by its name, or a routine of the week */
    MissedSession: {
      /**
       * @description strength or cardio session, or rest: an explicit rest day
       * @enum {string}
       */
      kind: 'strength' | 'cardio' | 'rest';
      document: components['schemas']['PlannedSessionDocument'];
    };
    MuscleOverTime: {
      muscle: string;
      /** @enum {string} */
      region: 'chest' | 'back' | 'shoulders' | 'arms' | 'core' | 'legs';
      now: {
        sets: number;
        sets_per_week: number;
        /** @description Of all sets, 0 to 1 */
        share: number;
        /** @description Days with at least one set of it */
        days_per_week: number;
      };
      before: {
        sets: number;
        sets_per_week: number;
        /** @description Of all sets, 0 to 1 */
        share: number;
        /** @description Days with at least one set of it */
        days_per_week: number;
      } | null;
      /** @description Sets in each of `buckets` */
      series: number[];
      last_trained_on: string | null;
      days_since: number | null;
      /** @description What its range is for: itself, the whole `Back` for its two parts, or nothing */
      graded_as: string | null;
      /** @description Sets a week `aim` asks for; null for a muscle mostly worked along the way */
      range: number[] | null;
      /** @description Where the whole weeks of the period stand against `range`; null before the first */
      load: {
        /** @enum {string} */
        state: 'farBelow' | 'below' | 'within' | 'above' | 'farAbove';
        sets_per_week: number;
        weeks: number;
      } | null;
      /** @description The last four weeks, whatever the period */
      recent: {
        /** @description Of what it is graded as */
        sets_per_week: number;
        load: ('farBelow' | 'below' | 'within' | 'above' | 'farAbove') | null;
        /**
         * @description What the sets and the lifts say for the goal; never that the muscle grew
         * @enum {string}
         */
        outlook: 'falling' | 'over' | 'under' | 'standing' | 'met' | 'unknown' | 'untrained';
      };
      recovery: {
        /** @description 0 just trained to exhaustion, 1 recovered */
        freshness: number;
        is_ready: boolean;
        ready_at: string | null;
      };
      /** @description How its lifts moved over the last four weeks; null when not trained on purpose */
      progress: {
        /** @enum {string} */
        status: 'declining' | 'stagnating' | 'holding' | 'progressing' | 'notEnoughData';
        change: number | null;
        /** @description Its lifts with a trend, the biggest gain first */
        lifts: components['schemas']['StrengthTrend'][];
        earlier_sets_per_week: number;
        recent_sets_per_week: number;
        no_trend_reason: ('notTrainedRecently' | 'tooFewSessions' | 'noLoads') | null;
      } | null;
      period: components['schemas']['StatsPeriod'];
      buckets: {
        /**
         * Format: date
         * @example 2026-12-05
         */
        from: string;
        /**
         * Format: date
         * @description The last day, included
         * @example 2026-12-05
         */
        to: string;
      }[];
      /** @description Whose ranges they are: the goal and level of the training profile, or the defaults */
      aim: {
        /** @enum {string} */
        goal: 'loseFat' | 'generalFitness' | 'buildMuscle' | 'getStronger';
        /** @enum {string} */
        level: 'beginner' | 'intermediate' | 'advanced';
        is_goal_set: boolean;
        is_level_set: boolean;
      };
      lifts: components['schemas']['StrengthTrend'][];
      /** @description Where its sets came from, most first */
      exercises: {
        exercise_id: string;
        exercise_name: string | null;
        is_primary: boolean;
        sets: number;
        series: number[];
        workouts: number;
        /**
         * Format: date-time
         * @example 2026-12-05T10:00:00.000000Z
         */
        last_at: string;
      }[];
      /** @description The workouts of the period that trained it, newest first */
      workouts: {
        workout_id: string;
        name: string | null;
        /**
         * Format: date-time
         * @example 2026-12-05T10:00:00.000000Z
         */
        started_at: string;
        sets: number;
      }[];
    };
    MusclesOverTime: {
      period: components['schemas']['StatsPeriod'];
      buckets: {
        /**
         * Format: date
         * @example 2026-12-05
         */
        from: string;
        /**
         * Format: date
         * @description The last day, included
         * @example 2026-12-05
         */
        to: string;
      }[];
      /** @description Whose ranges they are: the goal and level of the training profile, or the defaults */
      aim: {
        /** @enum {string} */
        goal: 'loseFat' | 'generalFitness' | 'buildMuscle' | 'getStronger';
        /** @enum {string} */
        level: 'beginner' | 'intermediate' | 'advanced';
        is_goal_set: boolean;
        is_level_set: boolean;
      };
      /** @description Every muscle of the figure, head to toe */
      muscles: {
        muscle: string;
        /** @enum {string} */
        region: 'chest' | 'back' | 'shoulders' | 'arms' | 'core' | 'legs';
        now: {
          sets: number;
          sets_per_week: number;
          /** @description Of all sets, 0 to 1 */
          share: number;
          /** @description Days with at least one set of it */
          days_per_week: number;
        };
        before: {
          sets: number;
          sets_per_week: number;
          /** @description Of all sets, 0 to 1 */
          share: number;
          /** @description Days with at least one set of it */
          days_per_week: number;
        } | null;
        /** @description Sets in each of `buckets` */
        series: number[];
        last_trained_on: string | null;
        days_since: number | null;
        /** @description What its range is for: itself, the whole `Back` for its two parts, or nothing */
        graded_as: string | null;
        /** @description Sets a week `aim` asks for; null for a muscle mostly worked along the way */
        range: number[] | null;
        /** @description Where the whole weeks of the period stand against `range`; null before the first */
        load: {
          /** @enum {string} */
          state: 'farBelow' | 'below' | 'within' | 'above' | 'farAbove';
          sets_per_week: number;
          weeks: number;
        } | null;
        /** @description The last four weeks, whatever the period */
        recent: {
          /** @description Of what it is graded as */
          sets_per_week: number;
          load: ('farBelow' | 'below' | 'within' | 'above' | 'farAbove') | null;
          /**
           * @description What the sets and the lifts say for the goal; never that the muscle grew
           * @enum {string}
           */
          outlook: 'falling' | 'over' | 'under' | 'standing' | 'met' | 'unknown' | 'untrained';
        };
        recovery: {
          /** @description 0 just trained to exhaustion, 1 recovered */
          freshness: number;
          is_ready: boolean;
          ready_at: string | null;
        };
        /** @description How its lifts moved over the last four weeks; null when not trained on purpose */
        progress: {
          /** @enum {string} */
          status: 'declining' | 'stagnating' | 'holding' | 'progressing' | 'notEnoughData';
          change: number | null;
          /** @description Its lifts with a trend, the biggest gain first */
          lifts: components['schemas']['StrengthTrend'][];
          earlier_sets_per_week: number;
          recent_sets_per_week: number;
          no_trend_reason: ('notTrainedRecently' | 'tooFewSessions' | 'noLoads') | null;
        } | null;
      }[];
      /** @description How the sets were split between the parts of the body */
      regions: {
        /** @enum {string} */
        region: 'chest' | 'back' | 'shoulders' | 'arms' | 'core' | 'legs';
        sets: number;
        /** @description Of all sets, 0 to 1 */
        share: number;
        share_before: number | null;
      }[];
      plan: {
        /** @description Program weeks begun in the period and behind */
        weeks: number;
        /** @description Sets a program week */
        muscles: {
          muscle: string;
          planned: number;
          done: number;
        }[];
      } | null;
      run: {
        program_id: string;
        program_name: string;
        cycle: number;
        /** @description The week the lifter is in, from 1 */
        week: number;
        weeks: number | null;
        paused: boolean;
        /** @description The week the lifter is in, so far */
        muscles: {
          muscle: string;
          planned: number;
          done: number;
        }[];
      } | null;
    };
    NewCardioSessionInput: {
      /**
       * @description A way to do cardio, by its catalogue id
       * @enum {string}
       */
      activity:
        | 'run'
        | 'treadmill'
        | 'rowing'
        | 'bike'
        | 'air-bike'
        | 'elliptical'
        | 'stairs'
        | 'ski-erg'
        | 'jump-rope'
        | 'walk'
        | 'swim'
        | 'cycle'
        | 'hike'
        | 'other';
      /** @description What another activity (`other`) was */
      name?: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      started_at: string;
      seconds: number;
      meters?: number | null;
      details?: components['schemas']['CardioDetailsInput'] | null;
    };
    NewExerciseInput: {
      /** @description Made by the server when left out */
      id?: string;
      name: string;
      /** @description Muscle names as the library spells them */
      primary_muscles?: string[];
      secondary_muscles?: string[];
      equipment?: string[];
      /** @description How its sets are logged by default: weight and reps (numeric, also null), a load in words, time, or time and distance */
      input_mode?: ('numeric' | 'text' | 'time' | 'distance') | null;
      /** @description Null or blank for none */
      note?: string | null;
      /** @description A link to a video of it */
      video_url?: string | null;
    };
    NewGymInput: {
      /** @description Made by the server when left out */
      id?: string;
      name: string;
      /**
       * @description Ids of `GET /v1/gyms/equipment`; an unknown id is kept as it is
       * @default []
       */
      equipment: string[];
      /** @description Null or blank for none */
      note?: string | null;
      /** @description Which weights the gym has, replaced as a whole; null when it does not say */
      weights?: components['schemas']['GymWeightsInput'] | null;
    };
    NewProgramInput: {
      /** @description The whole program document; its `id` is the row id and its `name` the row name */
      document: components['schemas']['ProgramDocumentInput'];
    };
    NewRoutineFolderInput: {
      id?: string;
      name: string;
    };
    NewRoutineInput: {
      id?: string;
      name: string;
      slots?: components['schemas']['SlotInputInput'][];
      /** @description Progression rule of the routine (e.g. linear, double); null or none for none */
      progression?: string | null;
      /** @description The lifter's note, shown at the top of each workout of it; null or blank for none */
      note?: string | null;
      /** @description Whether its workouts ask for effort: on, off, or null to follow the lifter's setting */
      effort?: ('on' | 'off') | null;
      /** @description The folder to file it in; none when left out */
      folder_id?: string | null;
      /** @description The `origin` of the routine this is a copy of, so it stays known where it came from */
      origin?: string;
    };
    NewSetInput: {
      /** @description `lib.<id>` for a library exercise, or one of the lifter's own */
      exercise_id: string;
      /** @description The slot of the plan it is done for; left out, the slot of the exercise with nothing logged yet; null for an exercise outside the plan */
      slot_id?: string | null;
      /** @description Adds to this exercise row of the workout */
      workout_exercise_id?: string;
      /**
       * @description Kind of set; known values: warmup, working, drop, partial, hold, myoRep, extension
       * @default working
       */
      type: string;
      /**
       * Format: date-time
       * @description Now when left out; in a finished workout the moment it ended
       * @example 2026-12-05T10:00:00.000000Z
       */
      logged_at?: string;
      /** @description In kilograms, whatever unit the lifter reads (setting `weightUnit`) */
      weight?: number | null;
      /** @description A load in words: "red band" */
      weight_text?: string | null;
      reps?: number | null;
      /** @description How long a hold or a cardio set lasted */
      seconds?: number | null;
      /** @description Distance (cardio) */
      meters?: number | null;
      /** @description Reps in reserve; only where it was asked for, never on a warm-up */
      rir?: number | null;
      rest_seconds_actual?: number | null;
    };
    NewShareInput: {
      /** @description Exactly one: a program, some routines in the given set, or a whole folder */
      source: {
        program_id?: string;
        routine_ids?: string[];
        folder_id?: string;
      };
      /** @description By default the program's, the folder's or the routine's name */
      name?: string;
      /** @description The name shown as author; empty or null shows none, left out the lifter's name */
      author_name?: string | null;
      /** @default false */
      listed: boolean;
    };
    OAuthConsent: {
      /** @description What the app calls itself; nobody has checked it */
      client_name: string;
      /** @description Where the lifter goes back to */
      redirect_host: string;
      /** @description The app runs on the device the browser is on */
      on_device: boolean;
      /** @description What the app asks for; empty for a checked app */
      scopes: ('read' | 'write')[];
      /** @description The key of an app the owner of this server has checked; null for any other */
      verified: string | null;
    };
    OldAppFileInput: {
      /** @description The JSON file of "Export progress" in the old SoreToday app, as it is */
      export: {
        program: unknown;
      } & {
        [key: string]: unknown;
      };
      /** @description The zone of the clock that a time without one was logged by */
      time_zone: string;
    };
    OldAppImportResult: {
      program_id: string;
      program_name: string;
      added_workouts: number;
      updated_workouts: number;
      set_count: number;
      created_exercises: number;
      note_count: number;
    };
    OldAppPreview: {
      program_id: string;
      program_name: string;
      /** @description The account has a program under this id; the one of the file takes its place */
      is_known_program: boolean;
      /** @description The cycle of the program the lifter goes on in */
      cycle: number;
      /** @description Swaps and custom exercises in the plan */
      swap_count: number;
      /** @description Workouts that are not in the log yet */
      new_workouts: number;
      /** @description Workouts an earlier import of the file brought; they are written again as the file has them */
      known_workouts: number;
      set_count: number;
      note_count: number;
      new_exercises: number;
      /** @description Settings of the old app that take the place of the ones here */
      setting_count: number;
      /** @description Sets and notes without a date, which stay out */
      skipped: number;
      first_day: string | null;
      last_day: string | null;
      /** @description What could not be carried over one to one */
      warnings: string[];
    };
    /** @description An exercise with the still of its video. How it moves the app and the web draw themselves. */
    PicturedExercise: {
      /** @description `lib.<id>` for an exercise of the bundled library */
      id: string;
      name: string;
      primary_muscles: string[];
      secondary_muscles: string[];
      equipment: string[];
      /** @enum {string} */
      source: 'library' | 'program' | 'own';
      is_archived: boolean;
      /** @description How its sets are recorded: numeric, text, time, distance; null is weight and reps */
      input_mode: string | null;
      /** @description The library exercise it is or is paired with; `-` when the lifter unpaired it */
      library_id: string | null;
      note: string | null;
      video_url: string | null;
      /** @description Its usual alternatives */
      substitution_ids: string[];
      /** @description The library exercise whose movement it shows: the one it is, is paired with or is named like; null for one the library does not have, `-` when the lifter said it is none of them */
      movement_id: string | null;
      /** @description A small still of its YouTube video */
      thumbnail_url: string | null;
      /**
       * @deprecated
       * @description Always null
       */
      image_url: null;
      /**
       * @deprecated
       * @description Always null
       */
      animation_url: null;
      /**
       * @deprecated
       * @description Always null
       */
      similar_exercise: null;
    };
    PlanChange: {
      /** @enum {string} */
      field:
        | 'added'
        | 'removed'
        | 'exercise'
        | 'reps'
        | 'effort'
        | 'percent'
        | 'warmups'
        | 'rest'
        | 'technique'
        | 'substitutions'
        | 'note'
        | 'other';
      slot_id: string;
      day_name: string;
      /** @description By name, as trained before the change */
      exercise: string;
      /** @description Weeks from 1; 1 alone in a plan without weeks */
      weeks: number[];
      /** @description What it said: one value a working set for reps, percent and effort (reps in reserve), null for a set without a target; the number of warm-ups; names of substitutions; one text otherwise, none where there is nothing to say */
      from: (string | number | null)[];
      to: (string | number | null)[];
    };
    PlanCheck: {
      subject: {
        /** @enum {string} */
        kind: 'program' | 'week' | 'routine';
        /** @description Null for the week of routines */
        id: string | null;
        name: string | null;
      };
      checked_for: {
        /** @enum {string} */
        goal: 'loseFat' | 'generalFitness' | 'buildMuscle' | 'getStronger';
        /** @enum {string} */
        level: 'beginner' | 'intermediate' | 'advanced';
        /** @description Null until the lifter saves a training profile */
        session_minutes: number | null;
      };
      /** @description No exercise in it yet, so nothing is checked */
      is_empty: boolean;
      counts: {
        /** @description Checks, each listed in `on_target` */
        on_target: number;
        /** @description Findings, each listed in `findings` */
        worth_a_look: number;
        /** @description Findings, each listed in `findings` */
        holding_back: number;
      };
      /** @description What to look at, worst first */
      findings: components['schemas']['PlanFinding'][];
      on_target: {
        /** @enum {string} */
        check:
          | 'key_lift'
          | 'muscle_volume'
          | 'muscle_frequency'
          | 'movement_patterns'
          | 'push_pull_balance'
          | 'quad_hinge_balance'
          | 'rep_range_mix'
          | 'back_to_back'
          | 'session_muscle_sets'
          | 'session_workload'
          | 'session_time'
          | 'progression'
          | 'deload'
          | 'effort_targets';
        name: string;
      }[];
      /** @description The week to show first: the first normal one */
      shown_week: number;
      /** @description Empty when `detail` is `summary` */
      weeks: components['schemas']['PlanCheckWeek'][];
      exercise_names: {
        [key: string]: string;
      };
    };
    PlanCheckRequestInput:
      | {
          program: components['schemas']['ProgramDocumentInput'];
        }
      | {
          routine: components['schemas']['RoutineDocumentInput'];
        };
    PlanCheckWeek: {
      /** @description From 1; 1 outside a program */
      week_number: number;
      /** @enum {string} */
      kind: 'normal' | 'intro' | 'deload';
      /** @description Per seven days in a week, as they are in a session */
      sets: number;
      /**
       * @description The worst of the week
       * @enum {string}
       */
      status: 'on_target' | 'worth_a_look' | 'holding_back';
      /** @description The graded muscles, big ones first, then the others the week trains */
      muscles: {
        muscle: string;
        /** @description Per seven days in a week, as they are in a session */
        sets: number;
        /** @description The range for the goal; null for a muscle not graded */
        min: number | null;
        max: number | null;
        status: ('on_target' | 'worth_a_look' | 'holding_back') | null;
        causes: {
          day_id: string;
          slot_id: string;
          /** @description Its name is in `exercise_names` */
          exercise_id: string;
          /** @description What it gives; a helper muscle takes part of a set */
          sets: number;
        }[];
      }[];
      /** @description The training days in calendar order */
      days: {
        day_id: string;
        /** @description The routine trained; null in a program */
        routine_id: string | null;
        name: string;
        /** @description Its calendar day within the week, from 0 */
        position: number;
        sets: number;
        minutes: number;
        /** @description Against the time for a session; null when not known */
        minutes_status: ('on_target' | 'worth_a_look' | 'holding_back') | null;
        muscles: {
          muscle: string;
          sets: number;
          /** @description Set when the muscle is trained hard on this day and one next to it */
          in_a_row: ('on_target' | 'worth_a_look' | 'holding_back') | null;
        }[];
      }[];
      balances: {
        /** @enum {string} */
        check:
          | 'key_lift'
          | 'muscle_volume'
          | 'muscle_frequency'
          | 'movement_patterns'
          | 'push_pull_balance'
          | 'quad_hinge_balance'
          | 'rep_range_mix'
          | 'back_to_back'
          | 'session_muscle_sets'
          | 'session_workload'
          | 'session_time'
          | 'progression'
          | 'deload'
          | 'effort_targets';
        first: {
          /** @enum {string} */
          side: 'push' | 'pull' | 'quad' | 'hinge';
          /** @description Per seven days in a week, as they are in a session */
          sets: number;
        };
        second: {
          /** @enum {string} */
          side: 'push' | 'pull' | 'quad' | 'hinge';
          /** @description Per seven days in a week, as they are in a session */
          sets: number;
        };
        /** @description Sets of the second for one of the first, a guideline */
        min: number;
        max: number;
        /**
         * @description `on_target`, `worth_a_look`, or `holding_back`: likely to cost results until changed
         * @enum {string}
         */
        status: 'on_target' | 'worth_a_look' | 'holding_back';
      }[];
      movements: {
        /** @enum {string} */
        movement:
          | 'squat'
          | 'hinge'
          | 'horizontal_push'
          | 'vertical_push'
          | 'horizontal_pull'
          | 'vertical_pull';
        name: string;
        /** @description Per seven days in a week, as they are in a session */
        sets: number;
      }[];
      /** @description Working sets of 1–5, 6–12 and 13 or more reps */
      reps: {
        heavy: number;
        moderate: number;
        light: number;
      };
      /** @description Exercises that count for muscles but not for movements and balances */
      not_classified: {
        exercise_id: string;
        name: string;
      }[];
    };
    PlanExercise: {
      id: string;
      name: string;
      primary_muscles: string[];
      secondary_muscles: string[];
      equipment: string[];
      note: string | null;
      video_url: string | null;
      library_id: string | null;
      /** @description What the plan offers instead of it where a slot has no `subs` of its own */
      substitution_ids: string[];
    };
    /** @description A plan file as the app writes it (app/lib/domain/export/plan_file.dart): routines or one program in a backup's shapes, with the exercises they use that are not in the library */
    PlanFile: {
      /** @constant */
      format: 'soretoday.plan';
      /** @enum {string} */
      kind: 'routines' | 'program';
      version: number;
      exportedAt: string;
      name?: string;
      /** @description The app's exercise JSON: id, name, muscles, … */
      exercises: unknown[];
      /** @description `{routine, createdAt, updatedAt, folderId?}` as in a backup */
      routines?: unknown[];
      /** @description `{id, name}` */
      routineFolders?: unknown[];
      /** @description `{program}`: the program document */
      programs?: unknown[];
    };
    PlanFinding: {
      /** @enum {string} */
      check:
        | 'key_lift'
        | 'muscle_volume'
        | 'muscle_frequency'
        | 'movement_patterns'
        | 'push_pull_balance'
        | 'quad_hinge_balance'
        | 'rep_range_mix'
        | 'back_to_back'
        | 'session_muscle_sets'
        | 'session_workload'
        | 'session_time'
        | 'progression'
        | 'deload'
        | 'effort_targets';
      /** @description The name of the check */
      name: string;
      /**
       * @description `on_target`, `worth_a_look`, or `holding_back`: likely to cost results until changed
       * @enum {string}
       */
      status: 'on_target' | 'worth_a_look' | 'holding_back';
      /** @description Research sets no firm standard for it; it never holds a plan back */
      is_guideline: boolean;
      /** @description What was found */
      title: string;
      /** @description Why it matters */
      text: string;
      /** @description What would help */
      fix: string | null;
      /** @description `In weeks 1–3, 5`; null for the plan as a whole and without several weeks */
      weeks: string | null;
      /** @description The program week to look at: the worst one, or the one the finding is about */
      week: number | null;
      muscle: string | null;
      /** @description A program day, or a weekday (`1` to `7`) of a week */
      day_id: string | null;
      /** @description The second of two days in a row */
      other_day_id: string | null;
      /** @description What feeds the number, most first */
      causes: {
        day_id: string;
        slot_id: string;
        /** @description Its name is in `exercise_names` */
        exercise_id: string;
        /** @description What it gives; a helper muscle takes part of a set */
        sets: number;
      }[];
    };
    /** @description Exactly one of `share`, `plan` and `legacy` */
    PlanImportInput: {
      /** @description The slug of a share to copy */
      share?: string;
      /** @description A plan file to copy */
      plan?: {
        [key: string]: unknown;
      };
      /** @description A program JSON of SoreToday v2 (`program_name`, `weeks`), always added as a new one */
      legacy?: {
        [key: string]: unknown;
      };
    };
    PlanImportResult: {
      programs: number;
      routines: number;
      folders: number;
      /** @description Exercises added; ones the account had stay as they are */
      exercises: number;
      program_ids: string[];
      routine_ids: string[];
      folder_ids: string[];
      /** @description What of a v2 program could not be carried over one to one, in English */
      warnings: string[];
    };
    PlanLoad: {
      /** @description The `exercise` of the slot */
      exercise_id: string;
      /** @description Whose one-rep max it counts from: `percentOf` of the slot, else its exercise */
      max_of: string;
      /** @description The best Epley estimate of the last 120 days, of sets up to 12 reps; null while the log tells none */
      one_rep_max_kg: number | null;
      /** @description Each percentage with its weight, taken down to what the lifter can load in the gym they train at; empty while no weight can be told (no maximum yet, a bodyweight exercise) */
      loads: {
        /** @description As the planned set has it: `75`, `75-80` */
        percent: string;
        from_kg: number;
        /** @description The same as `from_kg` for a single percentage */
        to_kg: number;
      }[];
    };
    PlanSummary: {
      /** @description Program days, or routines */
      days: number;
      /** @description Training days a week of a program; null for routines, left out of a snapshot from before it */
      days_per_week?: {
        fewest: number;
        most: number;
      } | null;
      /** @description Program weeks; 0 for routines */
      weeks: number;
      /** @description Different exercises the days name */
      exercises: number;
      /** @description Muscles most slots train first, most first; at most 4 */
      muscles: string[];
    };
    PlanVolume: {
      weeks: {
        /** @description From 1; a program without weeks has one */
        week_number: number;
        /** @enum {string} */
        kind: 'normal' | 'intro' | 'deload';
        /** @description Every set but warm-ups */
        work_sets: number;
        /** @description Most sets first */
        muscles: {
          muscle: string;
          /** @description Sets as the weekly volume counts them */
          sets: number;
        }[];
        days: {
          day_id: string;
          exercises: number;
          work_sets: number;
          /** @description Roughly how long it takes, to five minutes, as the app says; 0 for rest */
          minutes: number;
        }[];
        /** @description Muscles with at most 60 % of the sets the normal weeks before gave them on average (`usual`, at least 4); none in an intro or deload week */
        drops: {
          muscle: string;
          /** @description Sets as the weekly volume counts them */
          sets: number;
          usual: number;
        }[];
      }[];
    };
    PlanVolumeRequestInput: {
      document: components['schemas']['ProgramDocumentInput'];
    };
    PlannedActivityDocument: {
      /** @enum {string} */
      type: 'run' | 'ride' | 'swim' | 'hike' | 'sport' | 'strength' | 'hardDay' | 'rest';
      /** @description Id of the cardio modality when more exact than the type, e.g. rowing, treadmill, bike, ski-erg (a sport with a rower is a row) */
      modality?: string;
      distanceKm?: number;
      /** @enum {string} */
      effort?: 'easy' | 'moderate' | 'hard';
      /**
       * @description How much it matters: routine (default) only nudges the plan; key keeps the 48 hours before it free of heavy work for the part it loads; race also makes the lifting of the two weeks before it lighter
       * @enum {string}
       */
      importance?: 'routine' | 'key' | 'race';
      /** @description Makes the item the template of a weekly series on its weekday from its day: reads list each week as `<id>@<YYYY-MM-DD>` and never the template; put an item of that id to change, skip or move one week */
      repeat?: {
        /** @constant */
        every: 'week';
        /**
         * Format: date
         * @description The last day a week of it may fall on
         */
        until?: string;
      } & {
        [key: string]: unknown;
      };
      /** @description The lifter's answers to the app's proposals about program days this activity raised, by `day:<YYYY-MM-DD>` */
      proposals?: {
        [key: string]: 'swapped' | 'lighter' | 'applied' | 'declined';
      };
      skipped?: boolean;
      done?: boolean;
    } & {
      [key: string]: unknown;
    };
    PlannedActivityDocumentInput: {
      /** @enum {string} */
      type: 'run' | 'ride' | 'swim' | 'hike' | 'sport' | 'strength' | 'hardDay' | 'rest';
      /** @description Id of the cardio modality when more exact than the type, e.g. rowing, treadmill, bike, ski-erg (a sport with a rower is a row) */
      modality?: string;
      distanceKm?: number;
      /** @enum {string} */
      effort?: 'easy' | 'moderate' | 'hard';
      /**
       * @description How much it matters: routine (default) only nudges the plan; key keeps the 48 hours before it free of heavy work for the part it loads; race also makes the lifting of the two weeks before it lighter
       * @enum {string}
       */
      importance?: 'routine' | 'key' | 'race';
      /** @description Makes the item the template of a weekly series on its weekday from its day: reads list each week as `<id>@<YYYY-MM-DD>` and never the template; put an item of that id to change, skip or move one week */
      repeat?: {
        /** @constant */
        every: 'week';
        /**
         * Format: date
         * @description The last day a week of it may fall on
         */
        until?: string;
      } & {
        [key: string]: unknown;
      };
      /** @description The lifter's answers to the app's proposals about program days this activity raised, by `day:<YYYY-MM-DD>` */
      proposals?: {
        [key: string]: 'swapped' | 'lighter' | 'applied' | 'declined';
      };
      skipped?: boolean;
      done?: boolean;
    } & {
      [key: string]: unknown;
    };
    PlannedCardioDocument: {
      /** @enum {string} */
      type?:
        'easy' | 'long' | 'tempo' | 'intervals' | 'hills' | 'hiit' | 'recoveryWalk' | 'runWalk';
      /** @description Id of the modality, e.g. run, bike, row */
      modality?: string;
      /** @description Heart rate zone, 1 to 5 */
      zone?: number;
      /** @description A block right after the lifting of its day, not a session of its own */
      afterLifting?: boolean;
      /** @description The session as it was built from blocks: every part written out in order, warm-ups first, in the shape of the planned sets of a slot. Left out, the session is laid out from `type`, `modality` and the minutes on the day. Whoever changes the activity or the minutes writes new parts or leaves them out */
      segments?: components['schemas']['CardioSegmentDocument'][];
    } & {
      [key: string]: unknown;
    };
    PlannedCardioDocumentInput: {
      /** @enum {string} */
      type?:
        'easy' | 'long' | 'tempo' | 'intervals' | 'hills' | 'hiit' | 'recoveryWalk' | 'runWalk';
      /** @description Id of the modality, e.g. run, bike, row */
      modality?: string;
      /** @description Heart rate zone, 1 to 5 */
      zone?: number;
      /** @description A block right after the lifting of its day, not a session of its own */
      afterLifting?: boolean;
      /** @description The session as it was built from blocks: every part written out in order, warm-ups first, in the shape of the planned sets of a slot. Left out, the session is laid out from `type`, `modality` and the minutes on the day. Whoever changes the activity or the minutes writes new parts or leaves them out */
      segments?: components['schemas']['CardioSegmentDocumentInput'][];
    } & {
      [key: string]: unknown;
    };
    PlannedSession: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /**
       * @description strength or cardio session, or rest: an explicit rest day
       * @enum {string}
       */
      kind: 'strength' | 'cardio' | 'rest';
      /**
       * @description Place within the day, from 0
       * @default 0
       */
      sort_order: number;
      /** @default {} */
      document: components['schemas']['PlannedSessionDocument'];
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      created_at: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      edited_at: string;
      id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
    };
    PlannedSessionData: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /**
       * @description strength or cardio session, or rest: an explicit rest day
       * @enum {string}
       */
      kind: 'strength' | 'cardio' | 'rest';
      /**
       * @description Place within the day, from 0
       * @default 0
       */
      sort_order: number;
      /** @default {} */
      document: components['schemas']['PlannedSessionDocument'];
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      created_at: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      edited_at: string;
    };
    PlannedSessionDataInput: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /**
       * @description strength or cardio session, or rest: an explicit rest day
       * @enum {string}
       */
      kind: 'strength' | 'cardio' | 'rest';
      /**
       * @description Place within the day, from 0
       * @default 0
       */
      sort_order: number;
      /** @default {} */
      document: components['schemas']['PlannedSessionDocumentInput'];
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      created_at: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      edited_at: string;
    };
    PlannedSessionDocument: {
      /** @description Name of the routine or program day */
      title?: string;
      minutes?: number;
      /** @description Why it is planned, as a code: programSchedule, programNext, routinePlan, splitRotation, zone2Base, zone2Support, hardSession, longSession, easyWeek, restAfterHard, restBeforeHard, restDay, added, yourPlan */
      reason?: string;
      strength?: components['schemas']['PlannedStrengthDocument'];
      cardio?: components['schemas']['PlannedCardioDocument'];
      /** @description The workout started from it */
      workoutId?: string;
      /** @description The lifter put it there: the planner plans around it and never moves it */
      fixed?: boolean;
      activity?: components['schemas']['PlannedActivityDocument'];
      /** @description The template of the weekly series this item is one week of */
      seriesId?: string;
    } & {
      [key: string]: unknown;
    };
    PlannedSessionDocumentInput: {
      /** @description Name of the routine or program day */
      title?: string;
      minutes?: number;
      /** @description Why it is planned, as a code: programSchedule, programNext, routinePlan, splitRotation, zone2Base, zone2Support, hardSession, longSession, easyWeek, restAfterHard, restBeforeHard, restDay, added, yourPlan */
      reason?: string;
      strength?: components['schemas']['PlannedStrengthDocumentInput'];
      cardio?: components['schemas']['PlannedCardioDocumentInput'];
      /** @description The workout started from it */
      workoutId?: string;
      /** @description The lifter put it there: the planner plans around it and never moves it */
      fixed?: boolean;
      activity?: components['schemas']['PlannedActivityDocumentInput'];
      /** @description The template of the weekly series this item is one week of */
      seriesId?: string;
    } & {
      [key: string]: unknown;
    };
    PlannedSessionPutInput: {
      /**
       * Format: date
       * @description The lifter's calendar day
       * @example 2026-12-05
       */
      day: string;
      /**
       * @description strength or cardio session, or rest: an explicit rest day
       * @enum {string}
       */
      kind: 'strength' | 'cardio' | 'rest';
      /** @description Place within the day, from 0 */
      sort_order?: number;
      document?: components['schemas']['PlannedSessionDocumentInput'];
    };
    PlannedSetDocument: {
      type?: string;
      rir?: number | null;
      /** @description How heavy the set is, in percent of the one-rep max: `75` or a range, `75-80`; over 100 is allowed. The max is that of the slot’s exercise, or of its `percentOf`. A set may have this and a `rir`. What it comes to in kilograms is told by `percent_loads` of the routine, the program or the plan of the day */
      percent?: string;
      cardio?: components['schemas']['CardioTargetDocument'];
    } & {
      [key: string]: unknown;
    };
    PlannedSetDocumentInput: {
      type?: string;
      rir?: number | null;
      /** @description How heavy the set is, in percent of the one-rep max: `75` or a range, `75-80`; over 100 is allowed. The max is that of the slot’s exercise, or of its `percentOf`. A set may have this and a `rir`. What it comes to in kilograms is told by `percent_loads` of the routine, the program or the plan of the day */
      percent?: string;
      cardio?: components['schemas']['CardioTargetDocumentInput'];
    } & {
      [key: string]: unknown;
    };
    PlannedStrengthDocument: {
      /** @enum {string} */
      source?: 'program' | 'routine' | 'smart';
      programId?: string;
      weekNumber?: number;
      dayId?: string;
      routineId?: string;
      /** @enum {string} */
      focus?: 'fullBody' | 'upper' | 'lower' | 'push' | 'pull' | 'legs';
      /** @enum {string} */
      easyWeek?: 'intro' | 'deload';
      legHeavy?: boolean;
    } & {
      [key: string]: unknown;
    };
    PlannedStrengthDocumentInput: {
      /** @enum {string} */
      source?: 'program' | 'routine' | 'smart';
      programId?: string;
      weekNumber?: number;
      dayId?: string;
      routineId?: string;
      /** @enum {string} */
      focus?: 'fullBody' | 'upper' | 'lower' | 'push' | 'pull' | 'legs';
      /** @enum {string} */
      easyWeek?: 'intro' | 'deload';
      legHeavy?: boolean;
    } & {
      [key: string]: unknown;
    };
    Problem: {
      type: string;
      title: string;
      status: number;
      /** @description Machine-readable error code; clients translate it to user text */
      code: string;
      request_id: string;
    };
    Program: {
      name: string;
      document: components['schemas']['ProgramDocument'];
      /** @default null */
      original: components['schemas']['ProgramDocument'] | null;
      id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
      run: components['schemas']['ProgramRun'] | null;
      /** @description The lifter's changes, oldest first */
      changes: components['schemas']['SlotChange'][];
      /** @description What the log holds in place: these days stay in the program and the weeks up to `week` keep their numbers */
      trained: {
        /** @description The last week of the current cycle with a workout in it; 0 for none */
        week: number;
        /** @description The days with a workout in any cycle */
        day_ids: string[];
      };
      /** @description What the planned `percent`s come to for the lifter now, by exercise; left out of a plan without percentages. Told, never stored: not a part of the document */
      percent_loads?: components['schemas']['PlanLoad'][];
    };
    ProgramChangeInput: {
      name?: string;
      /** @description The whole program document, from now on */
      document?: components['schemas']['ProgramDocumentInput'];
      /** @description For each week of the document, the number it had before the edit, null for a new one. The lifter's changes go with their week; without it every week is taken to be where it was */
      weeks_from?: (number | null)[];
    };
    ProgramCycleRestartInput: {
      /** @description The cycle the run is in, to be sure which log goes */
      cycle: number;
    };
    ProgramData: {
      name: string;
      document: components['schemas']['ProgramDocument'];
      /** @default null */
      original: components['schemas']['ProgramDocument'] | null;
    };
    ProgramDataInput: {
      name: string;
      document: components['schemas']['ProgramDocumentInput'];
      /** @default null */
      original: components['schemas']['ProgramDocumentInput'] | null;
    };
    ProgramDocument: {
      id: string;
      name: string;
      days: components['schemas']['RoutineDocument'][];
      weeks?: components['schemas']['ProgramWeekDocument'][];
      /**
       * @description `on` or `off` whatever the lifter's setting says; left out: follows the setting
       * @enum {string}
       */
      effort?: 'on' | 'off';
    } & {
      [key: string]: unknown;
    };
    ProgramDocumentInput: {
      id: string;
      name: string;
      days: components['schemas']['RoutineDocumentInput'][];
      weeks?: components['schemas']['ProgramWeekDocumentInput'][];
      /**
       * @description `on` or `off` whatever the lifter's setting says; left out: follows the setting
       * @enum {string}
       */
      effort?: 'on' | 'off';
    } & {
      [key: string]: unknown;
    };
    ProgramRun: {
      cycle: number;
      is_active: boolean;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      started_at: string;
      /** @default null */
      paused_at: string | null;
      /** @default null */
      next_week_number: number | null;
      /** @default null */
      next_day_id: string | null;
      /** @default null */
      next_set_at: string | null;
      /**
       * @description Days the lifter chose not to train, of every cycle; up next steps over them (ADR 0007)
       * @default []
       */
      skipped_days: components['schemas']['SkippedDay'][];
      id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
    };
    ProgramRunData: {
      cycle: number;
      is_active: boolean;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      started_at: string;
      /** @default null */
      paused_at: string | null;
      /** @default null */
      next_week_number: number | null;
      /** @default null */
      next_day_id: string | null;
      /** @default null */
      next_set_at: string | null;
      /**
       * @description Days the lifter chose not to train, of every cycle; up next steps over them (ADR 0007)
       * @default []
       */
      skipped_days: components['schemas']['SkippedDay'][];
    };
    ProgramRunDataInput: {
      cycle: number;
      is_active: boolean;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      started_at: string;
      /** @default null */
      paused_at: string | null;
      /** @default null */
      next_week_number: number | null;
      /** @default null */
      next_day_id: string | null;
      /** @default null */
      next_set_at: string | null;
      /**
       * @description Days the lifter chose not to train, of every cycle; up next steps over them (ADR 0007)
       * @default []
       */
      skipped_days: components['schemas']['SkippedDayInput'][];
    };
    ProgramRunPauseInput: {
      paused: boolean;
    };
    ProgramRunStartInput: {
      program_id: string;
      /**
       * Format: date
       * @description The day the run starts; today when left out. Stored as when it started
       * @example 2026-12-05
       */
      start_day?: string;
      /** @description Start the program's next cycle from its first day instead of going on where its run was left */
      restart?: boolean;
    };
    ProgramRunView: {
      cycle: number;
      is_active: boolean;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      started_at: string;
      /** @default null */
      paused_at: string | null;
      /** @default null */
      next_week_number: number | null;
      /** @default null */
      next_day_id: string | null;
      /** @default null */
      next_set_at: string | null;
      /**
       * @description Days the lifter chose not to train, of every cycle; up next steps over them (ADR 0007)
       * @default []
       */
      skipped_days: components['schemas']['SkippedDay'][];
      program_id: string;
      program_name: string;
      updated_at: string;
    };
    ProgramSummary: {
      id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
      name: string;
      run: components['schemas']['ProgramRun'] | null;
    };
    ProgramUpdate: {
      program_id: string;
      /** @description The name of the lifter's copy */
      name: string;
      from_version: string | null;
      version: string;
      /**
       * @description `plain`: the lifter never changed the plan, it becomes the new version. `keepsEdits`: their changes stay, the rest is new. `losesEdits`: the two cannot be combined, updating replaces the lifter's changes
       * @enum {string}
       */
      kind: 'plain' | 'keepsEdits' | 'losesEdits';
      /** @description Whether the changes can be taken exercise by exercise */
      can_choose: boolean;
      weeks: {
        from: number;
        to: number;
      };
      changes: components['schemas']['PlanChange'][];
      /** @description Exercises the new version does not have; they stay unless named in `removed` */
      own: {
        slot_id: string;
        name: string;
        day_name: string;
        /** @description Weeks from 1; 1 alone in a plan without weeks */
        weeks: number[];
      }[];
      /** @description How many exercises get another video */
      new_videos: number;
      renames: {
        from: string;
        to: string;
      }[];
    };
    ProgramUpdateChoiceInput: {
      /**
       * @description `plain`: the lifter never changed the plan, it becomes the new version. `keepsEdits`: their changes stay, the rest is new. `losesEdits`: the two cannot be combined, updating replaces the lifter's changes
       * @enum {string}
       */
      agreed: 'plain' | 'keepsEdits' | 'losesEdits';
      /**
       * @description Slots that stay as they are: nothing the new version changes about them comes
       * @default []
       */
      left: string[];
      /**
       * @description Slots of `own` that go; one not named here stays
       * @default []
       */
      removed: string[];
    };
    /** @description A week of a program. `kind` is normal, intro or deload; without it the label decides ("deload" anywhere → deload, the word "intro" → intro, else normal) and an explicit kind always wins. Intro and deload weeks do not chase the RIR/RPE target; their sets count neither as progress nor as a regression. */
    ProgramWeekDocument: {
      label?: string | null;
      note?: string | null;
      /**
       * @description Left out: read from the label ("deload" → deload, the word "intro" → intro)
       * @enum {string}
       */
      kind?: 'normal' | 'intro' | 'deload';
    } & {
      [key: string]: unknown;
    };
    /** @description A week of a program. `kind` is normal, intro or deload; without it the label decides ("deload" anywhere → deload, the word "intro" → intro, else normal) and an explicit kind always wins. Intro and deload weeks do not chase the RIR/RPE target; their sets count neither as progress nor as a regression. */
    ProgramWeekDocumentInput: {
      label?: string | null;
      note?: string | null;
      /**
       * @description Left out: read from the label ("deload" → deload, the word "intro" → intro)
       * @enum {string}
       */
      kind?: 'normal' | 'intro' | 'deload';
    } & {
      [key: string]: unknown;
    };
    ProgramWeekView: {
      program_id: string;
      name: string;
      description: string | null;
      effort?: unknown;
      /** @description How many days a week of the program takes where it is not seven, e.g. 10 */
      cycle_days: number | null;
      /** @description The run the lifter's changes are counted for; 1 before any */
      cycle: number;
      techniques: {
        id: string;
        name: string;
        description: string | null;
      }[];
      /** @description Every week, by its number */
      week_list: {
        number: number;
        label: string | null;
        note: string | null;
        /** @enum {string} */
        kind: 'normal' | 'intro' | 'deload';
      }[];
      /** @description The days the week trains, with what the lifter changed in them for the run */
      week: {
        number: number;
        label: string | null;
        note: string | null;
        /** @enum {string} */
        kind: 'normal' | 'intro' | 'deload';
        days: components['schemas']['CatalogPlanDay'][];
      };
      /** @description What the planned `percent`s come to for the lifter now, by exercise; left out of a plan without percentages. Told, never stored: not a part of the document */
      percent_loads?: components['schemas']['PlanLoad'][];
    };
    ProgressReference: {
      counts_from: string | null;
    };
    ProgressReferenceInput: {
      counts_from: string | null;
    };
    ProgressResetData: {
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      reset_at: string;
    };
    ProgressResetDataInput: {
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      reset_at: string;
    };
    ProgressionStep: {
      /** @enum {string} */
      rule: 'none' | 'linear' | 'double' | 'greyskull' | 'time';
      /**
       * @description What the rule concluded from the last session
       * @enum {string}
       */
      outcome:
        | 'up'
        | 'doubleUp'
        | 'climb'
        | 'hold'
        | 'reset'
        | 'repsUp'
        | 'repsHold'
        | 'timeUp'
        | 'timeHold'
        | 'timeReset';
      /** @description What it asks for today, kilograms; null without a weight */
      weight: number | null;
      /** @description The weight of the last session */
      base_weight: number | null;
      /** @description The reps it asks for; null keeps the plan's */
      reps: number | null;
      seconds: number | null;
      base_seconds: number | null;
      /** @description The reps that earned the step */
      reached: number | null;
      /** @description Missed sessions in a row */
      misses: number;
      /** @description How many of them lower the weight */
      miss_limit: number | null;
    };
    PublicExercise: {
      name: string;
      primary_muscles: string[];
      secondary_muscles: string[];
      equipment: string[];
    };
    PublicShare: {
      slug: string;
      url: string;
      /** @enum {string} */
      kind: 'program' | 'routines';
      name: string;
      author_name: string | null;
      listed: boolean;
      summary: components['schemas']['PlanSummary'];
      created_at: string;
      updated_at: string;
      plan: components['schemas']['PlanFile'];
      /** @description Every exercise the plan names, by id: from the plan or the server library */
      exercises: {
        [key: string]: components['schemas']['PublicExercise'];
      };
    };
    PublicShareSummary: {
      slug: string;
      url: string;
      /** @enum {string} */
      kind: 'program' | 'routines';
      name: string;
      author_name: string | null;
      listed: boolean;
      summary: components['schemas']['PlanSummary'];
      created_at: string;
      updated_at: string;
    };
    PullResponse: {
      rows: {
        exercises?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['ExerciseData'] | null;
        }[];
        gyms?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['GymData'] | null;
        }[];
        settings?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['SettingData'] | null;
        }[];
        programs?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['ProgramData'] | null;
        }[];
        program_runs?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['ProgramRunData'] | null;
        }[];
        slot_changes?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['SlotChangeData'] | null;
        }[];
        routine_folders?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['RoutineFolderData'] | null;
        }[];
        routines?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['RoutineData'] | null;
        }[];
        workouts?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['WorkoutData'] | null;
        }[];
        workout_exercises?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['WorkoutExerciseData'] | null;
        }[];
        logged_sets?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['LoggedSetData'] | null;
        }[];
        exercise_notes?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['ExerciseNoteData'] | null;
        }[];
        progress_resets?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['ProgressResetData'] | null;
        }[];
        week_plan_days?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['WeekPlanDayData'] | null;
        }[];
        day_moves?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['DayMoveData'] | null;
        }[];
        planned_sessions?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['PlannedSessionData'] | null;
        }[];
        day_notes?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['DayNoteData'] | null;
        }[];
        body_weights?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['BodyWeightData'] | null;
        }[];
        body_measurements?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['BodyMeasurementData'] | null;
        }[];
        wellness_days?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['WellnessDayData'] | null;
        }[];
        wellness_check_ins?: {
          id: string;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          updated_at: string;
          deleted: boolean;
          data: components['schemas']['WellnessCheckInData'] | null;
        }[];
      };
      /** @description Pass it to the next pull */
      cursor: number;
      /** @description Pull again right away with the new cursor */
      has_more: boolean;
    };
    PushRequestInput: {
      /** @description Rows by collection: each the whole row as it stands now, or `deleted: true` */
      rows: {
        exercises?: (
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['ExerciseDataInput'];
            }
        )[];
        gyms?: (
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['GymDataInput'];
            }
        )[];
        settings?: (
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['SettingDataInput'];
            }
        )[];
        programs?: (
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['ProgramDataInput'];
              /**
               * @description All of the workout or program is in this push: everything the device has under it. Brings back one whose content was erased, and takes the place of the copies the server holds of the exercises in a workout
               * @constant
               */
              whole?: true;
            }
        )[];
        program_runs?: (
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['ProgramRunDataInput'];
            }
        )[];
        slot_changes?: (
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['SlotChangeDataInput'];
            }
        )[];
        routine_folders?: (
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['RoutineFolderDataInput'];
            }
        )[];
        routines?: (
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['RoutineDataInput'];
            }
        )[];
        workouts?: (
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['WorkoutDataInput'];
              /**
               * @description All of the workout or program is in this push: everything the device has under it. Brings back one whose content was erased, and takes the place of the copies the server holds of the exercises in a workout
               * @constant
               */
              whole?: true;
            }
        )[];
        workout_exercises?: (
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['WorkoutExerciseDataInput'];
            }
        )[];
        logged_sets?: (
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['LoggedSetDataInput'];
            }
        )[];
        exercise_notes?: (
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['ExerciseNoteDataInput'];
            }
        )[];
        progress_resets?: (
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['ProgressResetDataInput'];
            }
        )[];
        week_plan_days?: (
          | {
              /** @description Weekday: 1 is Monday, 7 is Sunday */
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              /** @description Weekday: 1 is Monday, 7 is Sunday */
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['WeekPlanDayDataInput'];
            }
        )[];
        day_moves?: (
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['DayMoveDataInput'];
            }
        )[];
        planned_sessions?: (
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['PlannedSessionDataInput'];
            }
        )[];
        day_notes?: (
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['DayNoteDataInput'];
            }
        )[];
        body_weights?: (
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['BodyWeightDataInput'];
            }
        )[];
        body_measurements?: (
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['BodyMeasurementDataInput'];
            }
        )[];
        wellness_days?: (
          | {
              /**
               * Format: date
               * @example 2026-12-05
               */
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              /**
               * Format: date
               * @example 2026-12-05
               */
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['WellnessDayDataInput'];
            }
        )[];
        wellness_check_ins?: (
          | {
              /**
               * Format: date
               * @example 2026-12-05
               */
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /** @constant */
              deleted: true;
            }
          | {
              /**
               * Format: date
               * @example 2026-12-05
               */
              id: string;
              /**
               * Format: date-time
               * @example 2026-12-05T10:00:00.000000Z
               */
              updated_at: string;
              /**
               * @default false
               * @constant
               */
              deleted: false;
              data: components['schemas']['WellnessCheckInDataInput'];
            }
        )[];
      };
    };
    PushResponse: {
      /** @description Rows taken as sent */
      applied: number;
      /** @description Rows the server already had so */
      unchanged: number;
      /** @description Rows not taken as sent; every other row sent is settled */
      rejected: {
        collection: components['schemas']['Collection'];
        id: string;
        /** @enum {string} */
        reason:
          | 'stale'
          | 'missing_parent'
          | 'has_newer_child'
          | 'adjusted'
          | 'managed_read_only'
          | 'erased';
        /** @description The row the server holds; the device takes it */
        current: components['schemas']['SyncedRow'] | null;
      }[];
      /** @description The change counter after this push */
      cursor: number;
    };
    ReadinessToday: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /** @description Null when nothing is asked: answered, a workout begun, or nothing to suggest */
      offer: {
        /**
         * @description hold: keep last time’s weights; lighter: a lighter session; restFirst: rest, or a lighter session; cardio: easier cardio, with no lifting left today
         * @enum {string}
         */
        kind: 'hold' | 'lighter' | 'restFirst' | 'cardio';
        /**
         * @description How sure the score is: checkInOnly, learning (the normal is) or full
         * @enum {string}
         */
        confidence: 'noScore' | 'checkInOnly' | 'learning' | 'full';
        /** @description What can be answered, the main one first */
        choices: ('hold' | 'lighter' | 'asPlanned' | 'move' | 'rest')[];
      } | null;
      /** @description What was answered; null once a stronger level asks again */
      answer: {
        /** @enum {string} */
        choice: 'hold' | 'lighter' | 'asPlanned' | 'move' | 'rest';
        /** @description Applied on its own, not picked */
        auto: boolean;
        /** @description About the cardio of the day alone */
        cardio_only: boolean;
      } | null;
      /** @description Whether taking the answer back brings the offer back */
      can_change: boolean;
      /** @description A workout of today was started: the answer stays */
      has_started: boolean;
      /** @description The first lifting still to do today */
      lifting: {
        /** @description The program day or the routine; null for an item without a name of its own */
        name: string | null;
        /** @description Its item of the weekly plan, when it is one */
        item_id: string | null;
      } | null;
      /** @description The first cardio still to do today */
      cardio: {
        /** @description The program day or the routine; null for an item without a name of its own */
        name: string | null;
        /** @description Its item of the weekly plan, when it is one */
        item_id: string | null;
      } | null;
    };
    RecentTraining: {
      /**
       * Format: date
       * @description First day of the span
       * @example 2026-12-05
       */
      from: string;
      /**
       * Format: date
       * @description Last day of the span, included
       * @example 2026-12-05
       */
      to: string;
      /** @description Workouts started in the span with at least one work set */
      workouts: number;
      /** @description Work sets of those workouts; warm-ups do not count */
      work_sets: number;
      /** @description Records those workouts set, one per exercise and kind, as the history counts them */
      records: number;
      /** @description The five newest records up to the last day, also from before the span */
      latest_records: {
        exercise_id: string;
        exercise_name: string | null;
        workout_id: string;
        started_at: string;
        /** @description The records the exercise set in that workout */
        kinds: ('weight' | 'oneRepMax' | 'reps' | 'volume' | 'distance' | 'duration' | 'pace')[];
        /** @description Kilograms of its heaviest work set that day */
        top_weight: number | null;
        /** @description Reps of that set */
        top_reps: number | null;
        /** @description Distance of its work sets together */
        meters: number | null;
        /** @description Time of its work sets together */
        seconds: number | null;
      }[];
    };
    RecordEvents: {
      period: components['schemas']['StatsPeriod'];
      /** @description Records of the period before */
      before: number | null;
      /** @description Newest first */
      events: {
        workout_id: string;
        /**
         * Format: date-time
         * @example 2026-12-05T10:00:00.000000Z
         */
        started_at: string;
        exercise_id: string;
        exercise_name: string | null;
        /** @enum {string} */
        kind: 'weight' | 'oneRepMax' | 'reps' | 'volume' | 'distance' | 'duration' | 'pace';
        /** @description Kilograms, reps, metres or seconds; for a pace seconds per kilometre */
        value: number;
        /** @description The best it beat */
        previous: number;
        /** @description Of the set behind that best: as many reps with more weight are a record too */
        previous_weight: number | null;
        weight: number | null;
        reps: number | null;
        seconds: number | null;
        meters: number | null;
        muscles: string[];
      }[];
    };
    RecordsSummary: {
      exercises: {
        exerciseId: string;
        name: string | null;
        records: {
          heaviestWeight: {
            value: number;
            workoutId: string;
            startedAt: string;
          } | null;
          /** @description Epley estimate from sets of up to 12 reps */
          bestOneRepMax: {
            value: number;
            workoutId: string;
            startedAt: string;
          } | null;
          mostReps: {
            value: number;
            workoutId: string;
            startedAt: string;
          } | null;
          /** @description Weight × reps of the work sets of one workout */
          bestSessionVolume: {
            value: number;
            workoutId: string;
            startedAt: string;
          } | null;
          longestSeconds: {
            value: number;
            workoutId: string;
            startedAt: string;
          } | null;
          longestMeters: {
            value: number;
            workoutId: string;
            startedAt: string;
          } | null;
          /** @description Seconds per kilometre of the fastest work set with a time and a distance; lower is better */
          fastestPace: {
            value: number;
            workoutId: string;
            startedAt: string;
          } | null;
        };
        sessionCount: number;
        /** @description Start of the latest workout it was done in */
        lastAt: string;
        /** @description Start of the workout its newest record comes from */
        latestRecordAt: string;
      }[];
    };
    RepLoads: {
      /** @description For 1 to 12 reps, by Epley, each the nearest weight that can be loaded */
      loads: {
        reps: number;
        /** @description Kilograms */
        weight: number;
      }[];
    };
    Routine: {
      name: string;
      document: components['schemas']['RoutineDocument'];
      /** @default 0 */
      sort_order: number;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      created_at: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      edited_at: string;
      /**
       * @description The folder it is filed in; null for none (or a folder that is gone)
       * @default null
       */
      folder_id: string | null;
      id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
      /** @description What the planned `percent`s come to for the lifter now, by exercise; left out of a plan without percentages. Told, never stored: not a part of the document */
      percent_loads?: components['schemas']['PlanLoad'][];
      /** @description When a workout was last started from it; null for never */
      last_trained_at: string | null;
    };
    RoutineChangeInput: {
      name?: string;
      slots?: components['schemas']['SlotInputInput'][];
      /** @description Progression rule of the routine (e.g. linear, double); null or none for none */
      progression?: string | null;
      /** @description The lifter's note, shown at the top of each workout of it; null or blank for none */
      note?: string | null;
      /** @description Whether its workouts ask for effort: on, off, or null to follow the lifter's setting */
      effort?: ('on' | 'off') | null;
      sort_order?: number;
      /** @description Another folder, or null for none */
      folder_id?: string | null;
    };
    RoutineData: {
      name: string;
      document: components['schemas']['RoutineDocument'];
      /** @default 0 */
      sort_order: number;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      created_at: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      edited_at: string;
      /**
       * @description The folder it is filed in; null for none (or a folder that is gone)
       * @default null
       */
      folder_id: string | null;
    };
    RoutineDataInput: {
      name: string;
      document: components['schemas']['RoutineDocumentInput'];
      /** @default 0 */
      sort_order: number;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      created_at: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      edited_at: string;
      /**
       * @description The folder it is filed in; null for none (or a folder that is gone)
       * @default null
       */
      folder_id: string | null;
    };
    RoutineDocument: {
      id: string;
      name: string;
      slots?: components['schemas']['SlotDocument'][];
      /**
       * @description `on` or `off` whatever the lifter's setting says; left out: follows the setting
       * @enum {string}
       */
      effort?: 'on' | 'off';
      /** @description The lifter's note on the routine, shown at the top of each workout of it */
      note?: string;
      /** @description Id of the ready-made routine or day this is a copy of (`GET /v1/catalog/plans`); it stays when the copy is renamed, edited or copied again */
      origin?: string;
    } & {
      [key: string]: unknown;
    };
    RoutineDocumentInput: {
      id: string;
      name: string;
      slots?: components['schemas']['SlotDocumentInput'][];
      /**
       * @description `on` or `off` whatever the lifter's setting says; left out: follows the setting
       * @enum {string}
       */
      effort?: 'on' | 'off';
      /** @description The lifter's note on the routine, shown at the top of each workout of it */
      note?: string;
      /** @description Id of the ready-made routine or day this is a copy of (`GET /v1/catalog/plans`); it stays when the copy is renamed, edited or copied again */
      origin?: string;
    } & {
      [key: string]: unknown;
    };
    RoutineFolder: {
      name: string;
      /**
       * @description Place among the folders, from 0
       * @default 0
       */
      sort_order: number;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      created_at: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      edited_at: string;
      id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
      /** @description The routines filed in it, in their order */
      routine_ids: string[];
    };
    RoutineFolderChangeInput: {
      name?: string;
      /** @description Place among the folders, from 0 */
      sort_order?: number;
    };
    RoutineFolderData: {
      name: string;
      /**
       * @description Place among the folders, from 0
       * @default 0
       */
      sort_order: number;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      created_at: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      edited_at: string;
    };
    RoutineFolderDataInput: {
      name: string;
      /**
       * @description Place among the folders, from 0
       * @default 0
       */
      sort_order: number;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      created_at: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      edited_at: string;
    };
    RoutineShelf: {
      /** @description The folders in their order */
      folder_ids: string[];
      /** @description The routines in their order, each with its folder or null for none */
      routines: {
        id: string;
        folder_id: string | null;
      }[];
    };
    RoutineShelfInput: {
      /** @description The folders in their order */
      folder_ids: string[];
      /** @description The routines in their order, each with its folder or null for none */
      routines: {
        id: string;
        folder_id: string | null;
      }[];
    };
    RoutineWeek: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      today: string;
      /** @description A coach plans the week: it is only read */
      is_managed: boolean;
      /** @description A program runs, so its days are trained; the week of routines waits for its end */
      follows_program: boolean;
      /** @description Every week from now on, Monday first */
      weekdays: {
        weekday: number;
        /** @description Null is a rest day */
        routine_id: string | null;
        routine_name: string | null;
      }[];
      /** @description This week with its moves, Monday first */
      days: components['schemas']['RoutineWeekDay'][];
      has_moves: boolean;
    };
    RoutineWeekDay: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /** @description Null is a rest day */
      routine_id: string | null;
      routine_name: string | null;
      /** @description The day whose workout was moved here */
      moved_from: string | null;
      /** @description The day its own workout was moved to */
      moved_to: string | null;
      is_trained: boolean;
      /** @description The days of this week its workout may go to */
      can_move_to: string[];
    };
    /** @description The workout of one day of this week goes to another; two days with one each trade */
    RoutineWeekMoveInput: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      from: string;
      /**
       * Format: date
       * @example 2026-12-05
       */
      to: string;
    };
    RoutineWeekdayWriteInput: {
      /** @description Null makes it a rest day */
      routine_id: string | null;
    };
    RunDay: {
      week_number: number;
      day_id: string;
      day_name: string | null;
      /**
       * @description skipped: the lifter chose not to train it; it is not counted as trained
       * @enum {string}
       */
      status: 'rest' | 'planned' | 'up_next' | 'in_progress' | 'done' | 'skipped';
      /** @description The workout of the day; null when never begun */
      workout_id: string | null;
    };
    RunDayRef: {
      week_number: number;
      day_id: string;
      day_name: string | null;
    };
    RunDaySkipInput: {
      week_number: number;
      day_id: string;
      /**
       * @description rest_of_week also skips every open training day after it in its week
       * @default day
       * @enum {string}
       */
      scope: 'day' | 'rest_of_week';
    };
    RunDayUnskipInput: {
      days: {
        week_number: number;
        day_id: string;
      }[];
      /**
       * @description Also answer the leftover question of the week with "carry on", so it is not asked again; false for an undo that puts the question back
       * @default true
       */
      carry_on: boolean;
    };
    RunDayUpNextInput: {
      week_number: number;
      day_id: string;
    };
    RunDays: {
      program_id: string;
      program_name: string;
      cycle: number;
      /** @description Workouts logged in the cycle, begun or finished: what restarting it would delete */
      logged_workouts: number;
      paused: boolean;
      /** @description The day it begins while that lies ahead: until then it waits like a paused one */
      starts_on: string | null;
      /** @description The day up next; null once the cycle is done */
      next: components['schemas']['RunDayRef'] | null;
      weeks: {
        week_number: number;
        days: components['schemas']['RunDay'][];
      }[];
      leftover: components['schemas']['WeekLeftover'] | null;
    };
    SetChangeInput: {
      /** @description Kind of set; known values: warmup, working, drop, partial, hold, myoRep, extension */
      type?: string;
      /** @description In kilograms, whatever unit the lifter reads (setting `weightUnit`) */
      weight?: number | null;
      /** @description A load in words: "red band" */
      weight_text?: string | null;
      reps?: number | null;
      /** @description How long a hold or a cardio set lasted */
      seconds?: number | null;
      /** @description Distance (cardio) */
      meters?: number | null;
      /** @description Reps in reserve; only where it was asked for, never on a warm-up */
      rir?: number | null;
      rest_seconds_actual?: number | null;
    };
    SetTip: {
      /**
       * @description Why; `harderChoice` is the next value of a list or the next band
       * @enum {string}
       */
      reason:
        | 'warmup'
        | 'warmupHistory'
        | 'warmupAdjusted'
        | 'historyIncrease'
        | 'historyDecrease'
        | 'aimHigher'
        | 'syncedToHeaviest'
        | 'sessionIncrease'
        | 'sessionTopHit'
        | 'sessionCarry'
        | 'sessionDecrease'
        | 'warmupIncrease'
        | 'warmupDecrease'
        | 'warmupBased'
        | 'deload'
        | 'afterBreak'
        | 'intro'
        | 'derived'
        | 'rule'
        | 'readinessHold'
        | 'readinessLighter'
        | 'percent'
        | 'harderChoice';
      /**
       * @description Against what it starts from; always steady on a warm-up
       * @enum {string}
       */
      trend: 'up' | 'down' | 'steady';
      /** @description Kilograms, a weight the gym and the plates can make */
      weight: number | null;
      /** @description The value to pick from `choices` */
      weight_text: string | null;
      /** @description The reps to aim for; both the same for a single number */
      reps_min: number | null;
      reps_max: number | null;
      /** @description The reps are a minimum: as many as possible */
      or_more: boolean;
      /** @description The time to hold, for an exercise logged by time */
      seconds: number | null;
      /** @description The effort to aim for, where the plan leaves it out on this set */
      rir: number | null;
      /** @description The weight it starts from */
      base_weight: number | null;
      base_weight_text: string | null;
      /** @description The reps done at it */
      base_reps: number | null;
      /** @description The share of the weight it starts from, where the reason is a share */
      factor: number | null;
      /** @description With the reason `percent`, what the plan asks for: `75`, `75-80` */
      percent: string | null;
      /** @description The one-rep max that percentage counts from, kilograms */
      one_rep_max: number | null;
      /** @description What to fill the empty fields of the set with to follow it */
      values: components['schemas']['SetValues'];
    };
    SetValues: {
      /** @description Kilograms */
      weight: number | null;
      weight_text: string | null;
      reps: number | null;
      seconds: number | null;
      meters: number | null;
      rir: number | null;
    };
    Setting: {
      key: string;
      /** @description Any JSON value */
      value: unknown;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
    };
    SettingData: {
      /** @description Any JSON value */
      value: unknown;
    };
    SettingDataInput: {
      /** @description Any JSON value */
      value: unknown;
    };
    SettingsChangeInput: {
      /** @description Settings by storage key; null forgets the key */
      changes: {
        [key: string]: unknown | null;
      };
    };
    SettingsList: {
      settings: components['schemas']['Setting'][];
    };
    Share: {
      /** Format: uuid */
      id: string;
      /** @description The public part of the link */
      slug: string;
      /** @description The public page of the share, for the link and its QR code */
      url: string;
      /** @enum {string} */
      kind: 'program' | 'routines';
      source: {
        program_id: string | null;
        routine_ids: string[];
        folder_id: string | null;
      };
      name: string;
      /** @description Shown as author; null shows none */
      author_name: string | null;
      /** @description In the public library; otherwise only the link finds it */
      listed: boolean;
      summary: components['schemas']['PlanSummary'];
      created_at: string;
      /** @description When the snapshot was last taken */
      updated_at: string;
    };
    ShareChangeInput: {
      name?: string;
      /** @description The name shown as author; empty or null shows none */
      author_name?: string | null;
      listed?: boolean;
    };
    SheetChangeInput:
      | {
          /** @constant */
          kind: 'log_set';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
          exercise_id: string;
          /**
           * @description null for an exercise outside the plan
           * @default null
           */
          slot_id: string | null;
          /**
           * @description Kind of set; known values: warmup, working, drop, partial, hold, myoRep, extension
           * @default working
           */
          type: string;
          /** @description Place among the sets of its type, from 0 */
          set_index: number;
          values: {
            /** @description Kilograms */
            weight?: number | null;
            weight_text?: string | null;
            reps?: number | null;
            seconds?: number | null;
            meters?: number | null;
            /** @description Never on a warm-up */
            rir?: number | null;
            /** @description Heart rate and the like; a field left out keeps what the set has, null takes it off */
            cardio?: {
              incline?: number | null;
              level?: number | null;
              cadence?: number | null;
              hr?: number | null;
              kcal?: number | null;
              elev?: number | null;
              pool?: number | null;
              laps?: number | null;
              stroke?: ('freestyle' | 'breaststroke' | 'backstroke' | 'butterfly' | 'mixed') | null;
              effort?: number | null;
              /** @description Moving seconds of each split of a GPS-recorded outing; the last may be partial */
              splits?: number[];
              /** @description Length of a split in metres: 1000 (km) or 1609 (mile) */
              splitM?: number;
              /** @description Seconds a watch measured in each heart-rate zone, zone 1 first */
              zones?: number[];
              /** @description Highest heart rate a watch measured, beats a minute */
              hrMax?: number;
            };
          };
        }
      | {
          /** @constant */
          kind: 'unlog_set';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
          exercise_id: string;
          /**
           * @description null for an exercise outside the plan
           * @default null
           */
          slot_id: string | null;
          /**
           * @description Kind of set; known values: warmup, working, drop, partial, hold, myoRep, extension
           * @default working
           */
          type: string;
          /** @description Place among the sets of its type, from 0 */
          set_index: number;
        }
      | {
          /** @constant */
          kind: 'add_set';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
          exercise_id: string;
          /**
           * @description null for an exercise outside the plan
           * @default null
           */
          slot_id: string | null;
          /**
           * @description Kind of set; known values: warmup, working, drop, partial, hold, myoRep, extension
           * @default working
           */
          type: string;
          /** @description Place among the sets of its type, from 0 */
          set_index: number;
        }
      | {
          /** @constant */
          kind: 'remove_set';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
          exercise_id: string;
          /**
           * @description null for an exercise outside the plan
           * @default null
           */
          slot_id: string | null;
          /**
           * @description Kind of set; known values: warmup, working, drop, partial, hold, myoRep, extension
           * @default working
           */
          type: string;
          /** @description Place among the sets of its type, from 0 */
          set_index: number;
        }
      | {
          /** @constant */
          kind: 'rest_taken';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
          exercise_id: string;
          /**
           * @description null for an exercise outside the plan
           * @default null
           */
          slot_id: string | null;
          /**
           * @description Kind of set; known values: warmup, working, drop, partial, hold, myoRep, extension
           * @default working
           */
          type: string;
          /** @description Place among the sets of its type, from 0 */
          set_index: number;
          seconds: number;
        }
      | {
          /** @constant */
          kind: 'skip_exercise';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
          exercise_id: string;
          /**
           * @description null for an exercise outside the plan
           * @default null
           */
          slot_id: string | null;
          skipped: boolean;
        }
      | {
          /** @constant */
          kind: 'complete_exercise';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
          exercise_id: string;
          /**
           * @description null for an exercise outside the plan
           * @default null
           */
          slot_id: string | null;
          completed: boolean;
        }
      | {
          /** @constant */
          kind: 'add_exercise';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
          exercise_id: string;
          /**
           * @description An id made by the client for the slot a free workout gets; made when left out
           * @default null
           */
          slot_id: string | null;
        }
      | {
          /** @constant */
          kind: 'remove_exercise';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
          exercise_id: string;
          /**
           * @description null for an exercise outside the plan
           * @default null
           */
          slot_id: string | null;
        }
      | {
          /** @constant */
          kind: 'reset_exercise';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
          exercise_id: string;
          /**
           * @description null for an exercise outside the plan
           * @default null
           */
          slot_id: string | null;
        }
      | {
          /** @constant */
          kind: 'reset_workout';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
        }
      | {
          /** @constant */
          kind: 'swap_exercise';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
          exercise_id: string;
          slot_id: string;
          /** @description The exercise to do in the slot instead */
          to: string;
          /**
           * @description Also in the routine or in the later weeks of the program, where `lasting` of the exercise says it can be; otherwise the change stays with this workout
           * @default false
           */
          lasting: boolean;
        }
      | {
          /** @constant */
          kind: 'edit_slot';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
          exercise_id: string;
          slot_id: string;
          /** @description The slot as it is to be planned; its exercise stays */
          slot: components['schemas']['SlotDocumentInput'];
          /**
           * @description Also in the routine or in the later weeks of the program, where `lasting` of the exercise says it can be; otherwise the change stays with this workout
           * @default false
           */
          lasting: boolean;
        }
      | {
          /** @constant */
          kind: 'save_note';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
          exercise_id: string;
          /**
           * @description The note to rewrite; null for a new one
           * @default null
           */
          note_id: string | null;
          text: string;
        }
      | {
          /** @constant */
          kind: 'delete_note';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
          exercise_id: string;
          note_id: string;
        }
      | {
          /** @constant */
          kind: 'order_notes';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
          exercise_id: string;
          note_ids: string[];
        }
      | {
          /** @constant */
          kind: 'note_workout';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
          /** @description Blank to take it off */
          text: string;
        }
      | {
          /** @constant */
          kind: 'order_exercises';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
          places: string[];
        }
      | {
          /** @constant */
          kind: 'undo_readiness';
          /**
           * Format: date-time
           * @description When the lifter did it, for a change sent later; now when left out
           * @example 2026-12-05T10:00:00.000000Z
           */
          at?: string;
        };
    SkippedDay: {
      cycle: number;
      week_number: number;
      day_id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      skipped_at: string;
    };
    SkippedDayInput: {
      cycle: number;
      week_number: number;
      day_id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      skipped_at: string;
    };
    SlotChange: {
      program_id: string;
      slot_id: string;
      cycle: number;
      week_number: number;
      day_id: string;
      /** @default null */
      patch: components['schemas']['SlotPatch'] | null;
      /** @default null */
      changed_at: string | null;
      id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
    };
    SlotChangeData: {
      program_id: string;
      slot_id: string;
      cycle: number;
      week_number: number;
      day_id: string;
      /** @default null */
      patch: components['schemas']['SlotPatch'] | null;
      /** @default null */
      changed_at: string | null;
    };
    SlotChangeDataInput: {
      program_id: string;
      slot_id: string;
      cycle: number;
      week_number: number;
      day_id: string;
      /** @default null */
      patch: components['schemas']['SlotPatchInput'] | null;
      /** @default null */
      changed_at: string | null;
    };
    SlotDocument: {
      id: string;
      exercise?: string;
      sets?: components['schemas']['PlannedSetDocument'][];
      input?: string;
      choices?: components['schemas']['ChoiceScaleDocument'];
      /** @description Id of the exercise whose one-rep max the `percent` of its sets counts from, e.g. the back squat for a pause squat. Left out: the exercise of the slot. Another exercise in the slot takes it away */
      percentOf?: string;
    } & {
      [key: string]: unknown;
    };
    SlotDocumentInput: {
      id: string;
      exercise?: string;
      sets?: components['schemas']['PlannedSetDocumentInput'][];
      input?: string;
      choices?: components['schemas']['ChoiceScaleDocumentInput'];
      /** @description Id of the exercise whose one-rep max the `percent` of its sets counts from, e.g. the back squat for a pause squat. Left out: the exercise of the slot. Another exercise in the slot takes it away */
      percentOf?: string;
    } & {
      [key: string]: unknown;
    };
    /** @description A slot as the app writes it: planned sets `{ "x": 3, "reps": "8-10", "rir": 2, "rest": 120 }`, or by weight `{ "x": 3, "reps": "5", "percent": "75-80" }`; other fields are kept */
    SlotInputInput: {
      /** @description Made by the server when left out */
      id?: string;
      /** @description `lib.<id>` for a library exercise, or one of the lifter's own */
      exercise: string;
      warmups?: components['schemas']['PlannedSetDocumentInput'][];
      sets?: components['schemas']['PlannedSetDocumentInput'][];
      /**
       * @description How its sets are logged; weight and reps when left out
       * @enum {string}
       */
      input?: 'numeric' | 'time' | 'text' | 'distance' | 'choice';
      /** @description With `input: choice`, the values a set's load is picked from */
      choices?: components['schemas']['ChoiceScaleDocumentInput'];
      /** @description Id of the exercise whose one-rep max the `percent` of the sets counts from; the exercise of the slot when left out */
      percentOf?: string | null;
    } & {
      [key: string]: unknown;
    };
    SlotPatch: {
      [key: string]: unknown;
    };
    SlotPatchInput: {
      [key: string]: unknown;
    };
    SmartAdvice: {
      /**
       * Format: date
       * @description The day the suggestion is for
       * @example 2026-12-05
       */
      day: string;
      /** @enum {string} */
      reason: 'inProgress' | 'nothingYet' | 'plannedToday' | 'doneToday' | 'trainedToday';
      /** @description The workout in progress */
      workout_id: string | null;
      /** @description The plan’s lifting on a later day */
      planned: components['schemas']['SmartPlannedItem'] | null;
      done_today: components['schemas']['SmartDoneToday'][];
      /** @description The lifter’s accepted week counted */
      from_week_plan: boolean;
    };
    SmartAhead: {
      /** @description What the plans ahead changed about the workout; null for nothing */
      change: {
        /** @enum {string} */
        kind: 'taper' | 'harder' | 'lighterUpper' | 'lighterLegs' | 'easyCardio' | 'noCardio';
        planned: components['schemas']['SmartPlannedItem'] | null;
        /** @description Cardio of today, instead of a plan */
        done: components['schemas']['SmartDoneToday'] | null;
      } | null;
      /** @description The lifter’s own activities of the next days */
      planned: components['schemas']['SmartPlannedItem'][];
    };
    SmartCardioBlock: {
      minutes: number;
      /** @enum {string} */
      placement: 'warmUp' | 'finisher' | 'zone2';
      /** @enum {string} */
      modality:
        | 'run'
        | 'treadmill'
        | 'rowing'
        | 'bike'
        | 'air-bike'
        | 'elliptical'
        | 'stairs'
        | 'ski-erg'
        | 'jump-rope'
        | 'walk'
        | 'swim'
        | 'cycle'
        | 'hike'
        | 'other';
      slot: components['schemas']['SlotDocument'];
    };
    SmartCardioBlockInput: {
      minutes: number;
      /** @enum {string} */
      placement: 'warmUp' | 'finisher' | 'zone2';
      /** @enum {string} */
      modality:
        | 'run'
        | 'treadmill'
        | 'rowing'
        | 'bike'
        | 'air-bike'
        | 'elliptical'
        | 'stairs'
        | 'ski-erg'
        | 'jump-rope'
        | 'walk'
        | 'swim'
        | 'cycle'
        | 'hike'
        | 'other';
      slot: components['schemas']['SlotDocumentInput'];
    };
    SmartChangeInput:
      | {
          /** @constant */
          kind: 'remove';
          /** @description The slot of the exercise in `plan.lifts` */
          slot_id: string;
        }
      | {
          /** @constant */
          kind: 'move';
          /** @description The slot of the exercise in `plan.lifts` */
          slot_id: string;
          to: number;
        }
      | {
          /** @constant */
          kind: 'sets';
          /** @description The slot of the exercise in `plan.lifts` */
          slot_id: string;
          count: number;
        }
      | {
          /** @constant */
          kind: 'replace';
          /** @description The slot of the exercise in `plan.lifts` */
          slot_id: string;
          exercise_id: string;
        }
      | {
          /** @constant */
          kind: 'add';
          exercise_id: string;
        }
      | {
          /** @constant */
          kind: 'cardio';
          /** @enum {string} */
          choice: 'auto' | 'warmUp' | 'finisher' | 'zone2' | 'none';
        };
    SmartChangeRequestInput: {
      plan: components['schemas']['SmartPlanInput'];
      change: components['schemas']['SmartChangeInput'];
    };
    SmartDoneToday: {
      workout_id: string;
      /** @enum {string} */
      kind: 'lifting' | 'cardio';
      /** @description Of the workout; null when it has none */
      name: string | null;
      modality:
        | (
            | 'run'
            | 'treadmill'
            | 'rowing'
            | 'bike'
            | 'air-bike'
            | 'elliptical'
            | 'stairs'
            | 'ski-erg'
            | 'jump-rope'
            | 'walk'
            | 'swim'
            | 'cycle'
            | 'hike'
            | 'other'
          )
        | null;
      minutes: number;
      meters: number;
      /** @description Enough that nothing more is needed today */
      covers_day: boolean;
    };
    SmartLift: {
      slot_id: string;
      exercise_id: string;
      name: string;
      /** @description The library exercise whose movement it shows: the one it is, is paired with or is named like; null for one the library does not have, `-` when the lifter said it is none of them */
      movement_id: string | null;
      thumbnail_url: string | null;
      equipment: string[];
      /** @description The muscle it was chosen for */
      muscle: string;
      superset: string | null;
      work_sets: number;
      /** @description More than `work_sets` when Readiness took some off */
      work_sets_before: number;
      warmup_sets: number;
      /** @description As planned: `6-10` */
      reps: string | null;
      rir: number | null;
      rest_seconds: number | null;
      /** @description Null where there is no weight to suggest */
      load: components['schemas']['SmartLoad'] | null;
    };
    SmartLoad: {
      kilograms: number;
      /**
       * @description Where it comes from: the next step of the progression, the best sets lately, a like exercise, or a light start
       * @enum {string}
       */
      source: 'progression' | 'estimatedMax' | 'related' | 'starter';
      /** @description The progression asked for more and the day’s Readiness kept the last weight */
      is_held: boolean;
    };
    SmartLoadInput: {
      kilograms: number;
      /**
       * @description Where it comes from: the next step of the progression, the best sets lately, a like exercise, or a light start
       * @enum {string}
       */
      source: 'progression' | 'estimatedMax' | 'related' | 'starter';
      /** @description The progression asked for more and the day’s Readiness kept the last weight */
      is_held: boolean;
    };
    /** @description Send it back as it is to change it or to start it */
    SmartPlan: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /** @description Null when made of every exercise */
      gym_id: string | null;
      minutes: number;
      /** @enum {string} */
      goal: 'loseFat' | 'generalFitness' | 'buildMuscle' | 'getStronger';
      /** @enum {string} */
      level: 'beginner' | 'intermediate' | 'advanced';
      with_rir: boolean;
      /** @description The day of a split; null for muscles picked by hand */
      focus: ('fullBody' | 'upper' | 'lower' | 'push' | 'pull' | 'legs') | null;
      muscles: string[];
      lifts: {
        slot: components['schemas']['SlotDocument'];
        muscle: string;
        load: components['schemas']['SmartLoad'] | null;
      }[];
      cardio: components['schemas']['SmartCardioBlock'] | null;
      /** @description What the day’s Readiness answer changed; null for a workout as usual */
      readiness: {
        /** @enum {string} */
        level: 'hold' | 'lighter';
        band: ('low' | 'moderate' | 'high') | null;
        score: number | null;
        /** @description Working sets before the cut, by slot */
        sets_before: {
          [key: string]: number;
        };
        patched: string[];
        cardio_before: components['schemas']['SmartCardioBlock'] | null;
      } | null;
    };
    /** @description Send it back as it is to change it or to start it */
    SmartPlanInput: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /** @description Null when made of every exercise */
      gym_id: string | null;
      minutes: number;
      /** @enum {string} */
      goal: 'loseFat' | 'generalFitness' | 'buildMuscle' | 'getStronger';
      /** @enum {string} */
      level: 'beginner' | 'intermediate' | 'advanced';
      with_rir: boolean;
      /** @description The day of a split; null for muscles picked by hand */
      focus: ('fullBody' | 'upper' | 'lower' | 'push' | 'pull' | 'legs') | null;
      muscles: string[];
      lifts: {
        slot: components['schemas']['SlotDocumentInput'];
        muscle: string;
        load: components['schemas']['SmartLoadInput'] | null;
      }[];
      cardio: components['schemas']['SmartCardioBlockInput'] | null;
      /** @description What the day’s Readiness answer changed; null for a workout as usual */
      readiness: {
        /** @enum {string} */
        level: 'hold' | 'lighter';
        band: ('low' | 'moderate' | 'high') | null;
        score: number | null;
        /** @description Working sets before the cut, by slot */
        sets_before: {
          [key: string]: number;
        };
        patched: string[];
        cardio_before: components['schemas']['SmartCardioBlockInput'] | null;
      } | null;
    };
    SmartPlannedItem: {
      id: string;
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /**
       * @description strength or cardio session, or rest: an explicit rest day
       * @enum {string}
       */
      kind: 'strength' | 'cardio' | 'rest';
      document: components['schemas']['PlannedSessionDocument'];
    };
    SmartProposal: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      today: string;
      advice: components['schemas']['SmartAdvice'];
      /** @enum {string} */
      goal: 'loseFat' | 'generalFitness' | 'buildMuscle' | 'getStronger';
      /** @description False until the lifter sets their goal and experience */
      has_profile: boolean;
      gym: {
        id: string;
        name: string;
      } | null;
      minutes: number;
      minutes_choices: number[];
      /** @description What was asked for, or what the plan has on that day */
      focus: ('fullBody' | 'upper' | 'lower' | 'push' | 'pull' | 'legs') | null;
      /** @description Asked for by hand; empty otherwise */
      muscles: string[];
      again_today: boolean;
      plan_as_usual: boolean;
      /** @description The muscles the workout trains, the most important first */
      targets: {
        muscle: string;
        /** @description How recovered it is */
        percent: number;
        /** @description Hard sets of the last seven days */
        weekly_sets: number;
        weekly_target: number;
      }[];
      ahead: components['schemas']['SmartAhead'];
      /** @description Null while a workout is in progress */
      workout: components['schemas']['SmartWorkout'] | null;
    };
    SmartSaveRequestInput: {
      plan: components['schemas']['SmartPlanInput'];
    };
    SmartSaved: {
      routine_id: string;
    };
    SmartStartRequestInput: {
      /** @description Of the workout; the same start sent twice makes one */
      id?: string;
      plan: components['schemas']['SmartPlanInput'];
      /** @description The item of the weekly plan it was made for; begun early, the item is done by it */
      planned_session_id?: string;
    };
    SmartStarted: {
      workout_id: string;
    };
    SmartSubstitutes: {
      exercises: {
        exercise_id: string;
        name: string;
        primary_muscles: string[];
        equipment: string[];
        /** @description The library exercise whose movement it shows: the one it is, is paired with or is named like; null for one the library does not have, `-` when the lifter said it is none of them */
        movement_id: string | null;
        thumbnail_url: string | null;
        /** @description The lifter has done it before */
        trained: boolean;
      }[];
    };
    SmartSubstitutesRequestInput: {
      plan: components['schemas']['SmartPlanInput'];
      /** @description The slot of the exercise in `plan.lifts` */
      slot_id: string;
    };
    SmartWishInput: {
      /**
       * Format: date
       * @description The lifter’s day where they are
       * @example 2026-12-05
       */
      today?: string;
      /** @description Left out: where they train now; null: no gym */
      gym_id?: string | null;
      /** @description The closest offered length is taken */
      minutes?: number;
      /** @enum {string} */
      focus?: 'fullBody' | 'upper' | 'lower' | 'push' | 'pull' | 'legs';
      /** @description Instead of a focus, the most important first */
      muscles?: string[];
      /** @description Another number, another workout */
      shuffles?: number;
      /** @description As if nothing were planned ahead */
      plan_as_usual?: boolean;
      /** @description A second session on a day already trained */
      again_today?: boolean;
    };
    SmartWorkout: {
      plan: components['schemas']['SmartPlan'];
      /** @description The day of the split, or the muscles picked */
      title: string;
      lifts: components['schemas']['SmartLift'][];
      cardio: {
        /** @enum {string} */
        placement: 'warmUp' | 'finisher' | 'zone2';
        minutes: number;
        exercise_id: string;
        name: string;
        /** @description Before Readiness eased it */
        before: {
          /** @enum {string} */
          placement: 'warmUp' | 'finisher' | 'zone2';
          minutes: number;
        } | null;
      } | null;
      work_sets: number;
      work_sets_before: number;
      estimated_minutes: number;
      estimated_minutes_before: number;
    };
    StartAdaptedDayInput: {
      /** @description Of the workout; made by the server when left out */
      id?: string;
      week_number?: number;
      day_id?: string;
      /** @description The exercise to do in each slot instead, as offered; for this workout only */
      swaps: {
        slot_id: string;
        exercise_id: string;
      }[];
    };
    StartWorkoutInput: {
      /** @description Made by the server when left out */
      id?: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      started_at?: string;
      /**
       * Format: date-time
       * @description A workout done earlier: it is logged finished at once; after started_at
       * @example 2026-12-05T10:00:00.000000Z
       */
      completed_at?: string;
      name?: string;
      /** @description Copies this routine into the workout as its plan */
      routine_id?: string;
      /** @description Trains the day the active program run is up to (GET /v1/plan/today) */
      program_day?: boolean;
      /** @description With `day_id`: trains this day of the current cycle instead */
      week_number?: number;
      day_id?: string;
      /** @description Trains the exercises logged in this workout again, as a free workout */
      repeat_workout_id?: string;
      /** @description Trains this item of the weekly plan (GET /v1/planned-sessions): its program day, its routine or the cardio session it stands for. A cardio item then says which workout it became (`document.workoutId`) */
      planned_session_id?: string;
      /** @description Trains this cardio session as a workout of its own */
      cardio?: {
        /**
         * @description A way to do cardio, by its catalogue id
         * @enum {string}
         */
        activity:
          | 'run'
          | 'treadmill'
          | 'rowing'
          | 'bike'
          | 'air-bike'
          | 'elliptical'
          | 'stairs'
          | 'ski-erg'
          | 'jump-rope'
          | 'walk'
          | 'swim'
          | 'cycle'
          | 'hike'
          | 'other';
        /** @description The session part by part, as GET /v1/smart-workout/cardio gives it */
        segments?: components['schemas']['CardioSegmentDocumentInput'][];
        /** @description Without `segments`: what the session runs towards; left out, nothing */
        goal?: {
          /** @enum {string} */
          kind: 'none' | 'time' | 'distance';
          /** @description Seconds or metres */
          value?: number;
        };
      };
    };
    StatsPeriod: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      from: string;
      /**
       * Format: date
       * @description The last day, included
       * @example 2026-12-05
       */
      to: string;
      days: number;
      /** @description What the per-week figures divide by: its weeks, the running one whole */
      weeks: number;
      /** @description As many days right before it; null for the whole log and when the log covers less than half of it */
      before: {
        /**
         * Format: date
         * @example 2026-12-05
         */
        from: string;
        /**
         * Format: date
         * @description The last day, included
         * @example 2026-12-05
         */
        to: string;
        weeks: number;
        /** @description The log begins inside it: less than a whole period */
        is_partial: boolean;
      } | null;
    };
    StrengthTrend: {
      exercise_id: string;
      exercise_name: string | null;
      /** @enum {string} */
      measure: 'oneRepMax' | 'highReps';
      earlier: {
        weight: number;
        reps: number;
        /** @description Counted into the estimate when every set compared has it */
        rir: number | null;
        /** @description Estimated one-rep max; a score to compare with for high reps */
        estimate: number;
        /**
         * Format: date-time
         * @example 2026-12-05T10:00:00.000000Z
         */
        at: string;
      };
      recent: {
        weight: number;
        reps: number;
        /** @description Counted into the estimate when every set compared has it */
        rir: number | null;
        /** @description Estimated one-rep max; a score to compare with for high reps */
        estimate: number;
        /**
         * Format: date-time
         * @example 2026-12-05T10:00:00.000000Z
         */
        at: string;
      };
      sessions: number;
      counts_rir: boolean;
      /** @description 0.04 is 4 % up */
      change: number;
      /** @enum {string} */
      direction: 'up' | 'flat' | 'down';
    };
    SuggestedCardio: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /** @enum {string} */
      type: 'easy' | 'long' | 'tempo' | 'intervals' | 'hills' | 'hiit' | 'recoveryWalk' | 'runWalk';
      /**
       * @description A way to do cardio, by its catalogue id
       * @enum {string}
       */
      activity:
        | 'run'
        | 'treadmill'
        | 'rowing'
        | 'bike'
        | 'air-bike'
        | 'elliptical'
        | 'stairs'
        | 'ski-erg'
        | 'jump-rope'
        | 'walk'
        | 'swim'
        | 'cycle'
        | 'hike'
        | 'other';
      /** @enum {string} */
      reason:
        | 'hardDue'
        | 'easyDue'
        | 'afterLifting'
        | 'legsTired'
        | 'afterHardDay'
        | 'weekDone'
        | 'runWalkStep'
        | 'easyAfterToday'
        | 'easyForReadiness'
        | 'beforeKey'
        | 'planned';
      /** @description The week’s cardio is done: this one is extra */
      is_optional: boolean;
      /** @description Where its paces come from: the lifter’s results or a beginner’s; null by effort */
      paces: ('own' | 'beginner') | null;
      /** @description About how long it takes */
      minutes: number;
      /** @description Its hard parts are runs between walks */
      run_walk: boolean;
      /** @description Every part in order, as it is led */
      parts: {
        /** @enum {string} */
        kind: 'warmup' | 'steady' | 'work' | 'recovery' | 'cooldown';
        /** @description Null for a part ended by the lifter */
        seconds: number | null;
        meters: number | null;
        /** @description Its time, or its distance at its pace */
        estimated_seconds: number;
        /** @description 1 (very easy) to 10 (all out) */
        effort: number;
        zone_from: number;
        zone_to: number;
        /** @description Seconds per kilometre, the faster end first */
        pace: number[] | null;
        /** @description Percent */
        incline: number | null;
        /** @description The round of its interval set, a rest with its work */
        round: {
          /** @description From 1 */
          at: number;
          of: number;
        } | null;
        block: {
          /** @description From 1 */
          at: number;
          of: number;
        };
      }[];
      /** @description The same as a plan stores it: `cardio.segments` of POST /v1/workouts */
      segments: components['schemas']['CardioSegmentDocument'][];
    };
    SyncOverview: {
      cursor: number;
      collections: {
        /** @enum {string} */
        collection:
          | 'exercises'
          | 'gyms'
          | 'settings'
          | 'programs'
          | 'program_runs'
          | 'slot_changes'
          | 'routine_folders'
          | 'routines'
          | 'workouts'
          | 'workout_exercises'
          | 'logged_sets'
          | 'exercise_notes'
          | 'progress_resets'
          | 'week_plan_days'
          | 'day_moves'
          | 'planned_sessions'
          | 'day_notes'
          | 'body_weights'
          | 'body_measurements'
          | 'wellness_days'
          | 'wellness_check_ins';
        /** @description Live rows on the server */
        rows: number;
        /** @description Latest write of a live row, or null when the collection is empty */
        last_updated_at: string | null;
      }[];
    };
    SyncedRow: {
      id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
      deleted: boolean;
      data: {
        [key: string]: unknown;
      } | null;
    };
    TodayPlan: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /** @description The day the active program run is up to; null without an active run */
      program: {
        program_id: string;
        program_name: string;
        cycle: number;
        /** @description From 1; 0 once the cycle is done */
        week_number: number;
        day_id: string;
        day_name: string | null;
        /** @description The kind of the week, explicit or read from its label; in intro and deload weeks the RIR/RPE target is not chased and the sets are not judged as progress. Null once the cycle is done */
        week_kind: ('normal' | 'intro' | 'deload') | null;
        paused: boolean;
        /** @description When it was paused; null while it runs */
        paused_at: string | null;
        /** @description The day it begins while that lies ahead: until then it waits like a paused one */
        starts_on: string | null;
        /** @description Training days of the cycle */
        days_total: number;
        /** @description How many of them are trained */
        days_done: number;
        /** @description Whether the program tracks effort (RIR, RPE); null follows `trackEffort` */
        effort: ('on' | 'off') | null;
        /** @description False once every training day of the cycle is done */
        has_next_day: boolean;
        slots: {
          slot_id: string;
          exercise_id: string | null;
          exercise_name: string | null;
          /** @description The slot document: planned sets, rir, rest, notes */
          slot: {
            [key: string]: unknown;
          };
        }[];
        leftover: components['schemas']['WeekLeftover'] | null;
        /** @description What the planned percentages of the day come to; left out without any */
        percent_loads?: components['schemas']['PlanLoad'][];
      } | null;
      week_plan: {
        /** @description The routine of the standing week for the day */
        routine_id: string | null;
        routine_name: string | null;
        week: {
          /**
           * Format: date
           * @example 2026-12-05
           */
          day: string;
          routine_id: string | null;
        }[];
      };
      /** @description The items of the weekly plan on the day (strength, cardio, rest), in their order */
      planned_sessions: components['schemas']['PlannedSession'][];
    };
    Tonight: {
      /**
       * Format: date
       * @description The day the night follows
       * @example 2026-12-05
       */
      day: string;
      sleep_goal_minutes: number;
      /** @description Sleep needed: the goal, and more for the day's training and for the sleep debt */
      needed_minutes: number;
      /** @description Sleep missing over the last seven nights, recent nights counting most; 0 for none */
      debt_minutes: number;
      /** @description When to be in bed on the wall clock: the usual wake time less the sleep needed; null with fewer than three known nights in the last seven days */
      bedtime: string | null;
    };
    TrainingInsight:
      | {
          /** @constant */
          kind: 'biggest_gain';
          trend: components['schemas']['StrengthTrend'];
        }
      | {
          /** @constant */
          kind: 'biggest_loss';
          trend: components['schemas']['StrengthTrend'];
        }
      | {
          /** @constant */
          kind: 'stalled';
          exercise_id: string;
          exercise_name: string | null;
          /** @description The best estimated one-rep max */
          best: number;
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          since: string;
          weeks: number;
          sessions_since: number;
        }
      | {
          /** @constant */
          kind: 'new_records';
          records: number;
          exercises: number;
          top: {
            workout_id: string;
            /**
             * Format: date-time
             * @example 2026-12-05T10:00:00.000000Z
             */
            started_at: string;
            exercise_id: string;
            exercise_name: string | null;
            /** @enum {string} */
            kind: 'weight' | 'oneRepMax' | 'reps' | 'volume' | 'distance' | 'duration' | 'pace';
            /** @description Kilograms, reps, metres or seconds; for a pace seconds per kilometre */
            value: number;
            /** @description The best it beat */
            previous: number;
            /** @description Of the set behind that best: as many reps with more weight are a record too */
            previous_weight: number | null;
            weight: number | null;
            reps: number | null;
            seconds: number | null;
            meters: number | null;
          };
        }
      | {
          /** @constant */
          kind: 'muscle_drop';
          muscle: string;
          sets_per_week: number;
          before: number;
        }
      | {
          /** @constant */
          kind: 'muscle_idle';
          muscle: string;
          days: number;
          /**
           * Format: date
           * @example 2026-12-05
           */
          last_trained_on: string;
        }
      | {
          /** @constant */
          kind: 'longest_run';
          weeks: number;
          /**
           * Format: date
           * @example 2026-12-05
           */
          ends_with: string;
          is_running: boolean;
        }
      | {
          /** @constant */
          kind: 'record_week';
          /**
           * Format: date
           * @example 2026-12-05
           */
          week_start: string;
          volume: number;
          previous: number;
        };
    TrainingOverTime: {
      period: components['schemas']['StatsPeriod'];
      /** @description The first day of the log */
      first_day: string | null;
      totals: {
        workouts: number;
        training_days: number;
        /** @description Time of the workouts whose length is known */
        seconds: number;
        /** @description The usual length of a workout */
        median_seconds: number | null;
        /** @description Work sets; warm-ups do not count */
        sets: number;
        /** @description Weight × reps of the work sets, kilograms */
        volume: number;
        /** @description One per exercise and kind */
        records: number;
        /** @description Program days and sessions of the weekly plan that were due; none still to come */
        planned: number;
        done: number;
        /** @description Program days the lifter skipped on purpose */
        skipped: number;
      };
      before: {
        workouts: number;
        training_days: number;
        /** @description Time of the workouts whose length is known */
        seconds: number;
        /** @description The usual length of a workout */
        median_seconds: number | null;
        /** @description Work sets; warm-ups do not count */
        sets: number;
        /** @description Weight × reps of the work sets, kilograms */
        volume: number;
        /** @description One per exercise and kind */
        records: number;
        /** @description Program days and sessions of the weekly plan that were due; none still to come */
        planned: number;
        done: number;
        /** @description Program days the lifter skipped on purpose */
        skipped: number;
      } | null;
      /** @description Per week or month, empty ones included */
      series: {
        /**
         * Format: date
         * @example 2026-12-05
         */
        from: string;
        /**
         * Format: date
         * @description The last day, included
         * @example 2026-12-05
         */
        to: string;
        workouts: number;
        training_days: number;
        /** @description Time of the workouts whose length is known */
        seconds: number;
        /** @description The usual length of a workout */
        median_seconds: number | null;
        /** @description Work sets; warm-ups do not count */
        sets: number;
        /** @description Weight × reps of the work sets, kilograms */
        volume: number;
        /** @description One per exercise and kind */
        records: number;
        /** @description Program days and sessions of the weekly plan that were due; none still to come */
        planned: number;
        done: number;
        /** @description Program days the lifter skipped on purpose */
        skipped: number;
      }[];
      /** @description From the first day of the lifter’s week */
      weekdays: {
        /** @description 1 Monday to 7 Sunday */
        weekday: number;
        workouts: number;
        sets: number;
        seconds: number;
      }[];
      hours: {
        hour: number;
        workouts: number;
        sets: number;
        seconds: number;
      }[];
      /** @description The program weeks begun in the period */
      program_weeks: {
        program_id: string;
        program_name: string;
        cycle: number;
        week_number: number;
        /** @enum {string} */
        kind: 'normal' | 'intro' | 'deload';
        /**
         * Format: date
         * @example 2026-12-05
         */
        started_on: string;
        /** @description Program days and sessions of the weekly plan that were due; none still to come */
        planned: number;
        done: number;
        /** @description Program days the lifter skipped on purpose */
        skipped: number;
        /** @description The last week trained: its open days may still come */
        is_last: boolean;
      }[];
      run: {
        program_id: string;
        program_name: string;
        cycle: number;
        /** @description The week the lifter is in, from 1 */
        week: number;
        weeks: number | null;
        paused: boolean;
      } | null;
    };
    /** @description null means not set; the app then uses its default (the goal stays unpicked) */
    TrainingProfile: {
      goal: ('loseFat' | 'generalFitness' | 'buildMuscle' | 'getStronger') | null;
      level: ('beginner' | 'intermediate' | 'advanced') | null;
      days_per_week: number | null;
      session_minutes: number | null;
      split: ('auto' | 'fullBody' | 'upperLower' | 'pushPullLegs') | null;
      prescribe_rir: boolean | null;
      variety: ('low' | 'medium' | 'high') | null;
      /** @description Null: the lifter has never set a profile */
      updated_at: string | null;
    };
    /** @description Only the fields sent change; null clears a field (an unpicked goal) */
    TrainingProfileChangeInput: {
      goal?: ('loseFat' | 'generalFitness' | 'buildMuscle' | 'getStronger') | null;
      level?: ('beginner' | 'intermediate' | 'advanced') | null;
      days_per_week?: number | null;
      session_minutes?: number | null;
      split?: ('auto' | 'fullBody' | 'upperLower' | 'pushPullLegs') | null;
      prescribe_rir?: boolean | null;
      variety?: ('low' | 'medium' | 'high') | null;
    };
    TrainingProgress: {
      period: components['schemas']['StatsPeriod'];
      goal: string | null;
      /**
       * @description The last four weeks against the four before
       * @enum {string}
       */
      verdict:
        | 'noData'
        | 'notEnoughData'
        | 'nothingRecent'
        | 'muscleGrowing'
        | 'muscleHolding'
        | 'muscleSlipping'
        | 'strengthUp'
        | 'strengthHolding'
        | 'strengthDown'
        | 'losingKeepingStrength'
        | 'losingStrengthSlipping'
        | 'losing'
        | 'weightHolding'
        | 'weightGoingUp'
        | 'trainingMore'
        | 'trainingSteady'
        | 'trainingLess';
      /** @description Behind the verdict: a share of the estimated maxes, or kilograms a week */
      change: number | null;
      /** @description The lifts done most, most sessions first */
      key_lifts: components['schemas']['StrengthTrend'][];
      /** @description Every muscle trained on purpose, worst news first */
      muscles: {
        muscle: string;
        /** @enum {string} */
        status: 'declining' | 'stagnating' | 'holding' | 'progressing' | 'notEnoughData';
        change: number | null;
        /** @description Its lifts with a trend, the biggest gain first */
        lifts: components['schemas']['StrengthTrend'][];
        earlier_sets_per_week: number;
        recent_sets_per_week: number;
        no_trend_reason: ('notTrainedRecently' | 'tooFewSessions' | 'noLoads') | null;
      }[];
      /** @description What stands out in the period; what does not reach its threshold is left out */
      insights: components['schemas']['TrainingInsight'][];
    };
    WeekBefore: {
      /** @description The last week before this one that is not an easy one */
      week: number;
      /** @description Kilograms of its last working set on the same program day */
      weight: number;
      /**
       * @description An intro or a deload week is no step back
       * @enum {string}
       */
      this_week: 'normal' | 'intro' | 'deload';
    };
    WeekLeftover: {
      week_number: number;
      /** @description The open days of that week, in order */
      days: components['schemas']['RunDayRef'][];
      /** @description Where skipping the rest of the week leads; null when that ends the cycle */
      next_week_day: components['schemas']['RunDayRef'] | null;
      /**
       * @description What Today does by the setting program.weekLeftover and the answer in program.weekLeftoverAnswer: ask the lifter, say the week goes on (carried_on), or skip its rest (skip_rest: the day offered is then already the next week's). none once answered
       * @enum {string}
       */
      prompt: 'none' | 'ask' | 'carried_on' | 'skip_rest';
    };
    WeekPlan: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      week_start: string;
      /**
       * Format: date
       * @example 2026-12-05
       */
      today: string;
      /** @description Whether it is this week: the only one the planner plans */
      is_current: boolean;
      /** @description A coach plans the week: it is only read */
      is_managed: boolean;
      /** @description Whether the lifter keeps a plan of the planner */
      is_accepted: boolean;
      setup: {
        /** @description Whether the lifter set the planner up (`weekPlanner`) */
        is_done: boolean;
        has_profile: boolean;
        /** @enum {string} */
        goal: 'loseFat' | 'generalFitness' | 'buildMuscle' | 'getStronger';
        days_per_week: number;
        min_rest_days: number;
      };
      /**
       * @description Where the lifting comes from: the program followed, the week of routines, a split
       * @enum {string}
       */
      lifting_from: 'program' | 'routines' | 'smart';
      /** @enum {string} */
      week_kind: 'normal' | 'intro' | 'deload';
      days: components['schemas']['WeekPlanDay'][];
      totals: components['schemas']['WeekPlanTotals'];
      /** @description What yesterday left undone, for the first look at today: empty once something was trained today, and in any week but this one */
      missed_yesterday: components['schemas']['MissedSession'][];
      /** @description What an activity that matters asks of the program days near it, not answered yet, the earliest day first; `POST /v1/week-plan/proposals` answers */
      proposals: components['schemas']['WeekPlanProposal'][];
    };
    WeekPlanAcceptInput: {
      /**
       * Format: date
       * @description The lifter's day; by default the one of the calendar their phone synced
       * @example 2026-12-05
       */
      today?: string;
    };
    /** @description move and remove an item, swap what two days hold, or set the rest days right after an item changed elsewhere. Changing a proposal accepts it, except for an item of the lifter’s own. */
    WeekPlanChangeInput: {
      /**
       * Format: date
       * @description The lifter's day; by default the one of the calendar their phone synced
       * @example 2026-12-05
       */
      today?: string;
      change:
        | {
            /** @constant */
            type: 'move';
            id: string;
            /**
             * Format: date
             * @example 2026-12-05
             */
            to: string;
          }
        | {
            /** @constant */
            type: 'swap';
            /**
             * Format: date
             * @example 2026-12-05
             */
            day: string;
            /**
             * Format: date
             * @example 2026-12-05
             */
            with: string;
          }
        | {
            /** @constant */
            type: 'remove';
            id: string;
          }
        | {
            /** @constant */
            type: 'rest_days';
          };
    };
    WeekPlanDay: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      items: components['schemas']['WeekPlanItem'][];
      /** @description The day of the followed program that falls here while its days are not planned: the one up next is today’s until something is trained; null once the week has lifting or rest of the planner, kept or proposed */
      program_day: {
        program_id: string;
        week_number: number;
        day_id: string;
        name: string;
      } | null;
      /** @description What was trained on the day; null when nothing was */
      did: {
        lifting: boolean;
        work_sets: number;
        cardio_minutes: number;
      } | null;
      /** @description How fresh the body will be that morning; only for the days after today */
      forecast: {
        /** @enum {string} */
        legs: 'fresh' | 'recovering' | 'tired';
        /** @enum {string} */
        upper: 'fresh' | 'recovering' | 'tired';
      } | null;
    };
    WeekPlanDayData: {
      /** @description The routine trained that weekday; it may be gone */
      routine_id: string;
    };
    WeekPlanDayDataInput: {
      /** @description The routine trained that weekday; it may be gone */
      routine_id: string;
    };
    WeekPlanItem: {
      /** @description Of a proposed item only good until the proposal is accepted */
      id: string;
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /**
       * @description strength or cardio session, or rest: an explicit rest day
       * @enum {string}
       */
      kind: 'strength' | 'cardio' | 'rest';
      sort_order: number;
      document: components['schemas']['PlannedSessionDocument'];
      /** @enum {string} */
      status: 'done' | 'missed' | 'today' | 'upcoming' | 'skipped';
      /** @description The lifter put it there: the planner never changes it */
      is_own: boolean;
      /** @description Offered by the planner and not kept yet */
      is_proposed: boolean;
      /** @description Minutes this cardio took over from sessions that were missed, skipped or cut short; `document.minutes` has them already */
      added_minutes: number;
      /** @description Whether it may go to another day of the week */
      can_move: boolean;
    };
    WeekPlanProposal: {
      /**
       * Format: date
       * @description The program day it is about
       * @example 2026-12-05
       */
      day: string;
      title: string;
      /**
       * @description swap: trained on another day; milder: a set fewer on each lift of the part; taper: fewer sets of every lift before a race
       * @enum {string}
       */
      kind: 'swap' | 'milder' | 'taper';
      /**
       * @description What the activity needs fresh
       * @enum {string}
       */
      part: 'legs' | 'upper';
      /** @description For a swap: where the day goes */
      with: {
        /**
         * Format: date
         * @example 2026-12-05
         */
        day: string;
        /** @description The program day that comes from there, if any */
        title: string | null;
      } | null;
      /** @description For a taper */
      fewer_sets_percent: number | null;
      /** @description What it makes room for; it may be next week */
      activity: {
        /** @description Of a proposed item only good until the proposal is accepted */
        id: string;
        /**
         * Format: date
         * @example 2026-12-05
         */
        day: string;
        /**
         * @description strength or cardio session, or rest: an explicit rest day
         * @enum {string}
         */
        kind: 'strength' | 'cardio' | 'rest';
        sort_order: number;
        document: components['schemas']['PlannedSessionDocument'];
      };
    };
    WeekPlanProposalAnswerInput: {
      /**
       * Format: date
       * @description The lifter's day; by default the one of the calendar their phone synced
       * @example 2026-12-05
       */
      today?: string;
      activity_id: string;
      /**
       * Format: date
       * @description The program day of the proposal
       * @example 2026-12-05
       */
      day: string;
      /**
       * @description accept moves the day for this week, or makes its workout lighter once it is started; decline never offers it again; undo takes either back
       * @enum {string}
       */
      answer: 'accept' | 'decline' | 'undo';
    };
    WeekPlanTotals: {
      lifting_days_done: number;
      /** @description Days of lifting, done or planned; for a followed program whose days are not planned, the days of the program’s week, and `lifting_days_done` those of them done */
      lifting_days: number;
      /** @description The week of the followed program those days are of; null where they are of the calendar week */
      program_week: number | null;
      /** @description Working sets of lifting done */
      work_sets: number;
      cardio_minutes_done: number;
      /** @description Minutes of the cardio still to come in the week */
      cardio_minutes_ahead: number;
      /** @description Minutes of the target neither done nor planned */
      cardio_minutes_left: number;
      /** @description Null when the lifter plans no cardio */
      cardio_minutes_target: number | null;
      /** @description Minutes of the planned cardio meant for zone 2 */
      zone2_minutes_planned: number;
      /** @description Minutes done in heart-rate zones 1 to 5; null when no watch recorded them */
      zone_minutes_done: number[] | null;
    };
    WeeklyCardio: {
      weeks: {
        /**
         * Format: date
         * @example 2026-12-05
         */
        weekStart: string;
        /** @description Time of every cardio work set of the week */
        seconds: number;
        /** @description Distance of every cardio work set of the week */
        meters: number;
        exercises: {
          exerciseId: string;
          /** @description Workouts in which it was done */
          sessions: number;
          seconds: number;
          meters: number;
        }[];
      }[];
    };
    WeeklyVolume: {
      weeks: {
        /**
         * Format: date
         * @example 2026-12-05
         */
        weekStart: string;
        /** @description Work sets of the week, each set once whatever muscles it trains */
        workSets: number;
        /** @description Most sets first */
        muscles: {
          /** @description A muscle of the app’s figure; a region’s name (Back, Shoulders, Legs, Full Body) is spread over its muscles */
          muscle: string;
          /** @description Sets for the muscle as the app counts them, the figure to show: a working set 1, a drop, partial, hold, myo-rep or extension 0.5, times the muscle’s share of the exercise (primary 1, secondary 0.5) */
          sets: number;
          /** @description Work sets of exercises with the muscle as a primary one, each once */
          directSets: number;
          /** @description Work sets of exercises with it only as a secondary one, each once */
          indirectSets: number;
        }[];
      }[];
    };
    WeighIn: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      kilograms: number;
      id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
    };
    WellnessAge: {
      missing?: string | null;
      age?: number | null;
      estimate?: number | null;
      years?: number | null;
      nights: number;
      heartDays: number;
      checkIns: number;
      factors: ({
        factor: string;
        years: number;
        input: number;
        expected?: number | null;
      } & {
        [key: string]: unknown;
      })[];
      leftOut?: string[] | null;
    } & {
      [key: string]: unknown;
    };
    WellnessAgeInput: {
      missing?: string | null;
      age?: number | null;
      estimate?: number | null;
      years?: number | null;
      nights: number;
      heartDays: number;
      checkIns: number;
      factors: ({
        factor: string;
        years: number;
        input: number;
        expected?: number | null;
      } & {
        [key: string]: unknown;
      })[];
      leftOut?: string[] | null;
    } & {
      [key: string]: unknown;
    };
    WellnessCheckInData: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      document: components['schemas']['CheckInDocument'];
    };
    WellnessCheckInDataInput: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      document: components['schemas']['CheckInDocumentInput'];
    };
    WellnessDay: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      /** @description What the health store said: the night and the signals; empty without them */
      values: {
        sleep?: components['schemas']['WellnessNight'] | null;
        /** @description Minutes napped */
        naps?: number | null;
        /** @description Mean heart rate variability in the night window, ms */
        hrv?: number | null;
        /** @description sdnn or rmssd */
        hrvKind?: string | null;
        /** @description Mean heart rate in the night window, bpm */
        nightHr?: number | null;
        /** @description night, or store: the store's resting HR */
        restingKind?: string | null;
        /** @description Mean heart rate of the waking day before, bpm */
        dayHr?: number | null;
        /** @description Breaths a minute in the night window */
        respiratoryRate?: number | null;
        /** @description Blood oxygen in the night window, % */
        spo2?: number | null;
        /** @description Night temperature: degrees, or a deviation (temperatureKind) */
        temperature?: number | null;
        /** @description celsius or deviation */
        temperatureKind?: string | null;
        steps?: number | null;
        /** @description kcal */
        activeEnergy?: number | null;
        vo2max?: number | null;
      } & {
        [key: string]: unknown;
      };
      /** @description The snapshot the writing device computed; null without one */
      scores: components['schemas']['WellnessScores'] | null;
      /** @description The lifter's morning check-in; null without */
      check_in: components['schemas']['CheckInDocument'] | null;
      /** @description The answer to the day's Readiness offer; absent when the lifter gave none */
      plan?: components['schemas']['WellnessPlan'];
      /**
       * Format: date-time
       * @description The latest write of the day's rows
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
    };
    WellnessDayData: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      document: components['schemas']['WellnessDayDocument'];
    };
    WellnessDayDataInput: {
      /**
       * Format: date
       * @example 2026-12-05
       */
      day: string;
      document: components['schemas']['WellnessDayDocumentInput'];
    };
    WellnessDayDocument: {
      sleep?: components['schemas']['WellnessNight'] | null;
      /** @description Minutes napped */
      naps?: number | null;
      /** @description Mean heart rate variability in the night window, ms */
      hrv?: number | null;
      /** @description sdnn or rmssd */
      hrvKind?: string | null;
      /** @description Mean heart rate in the night window, bpm */
      nightHr?: number | null;
      /** @description night, or store: the store's resting HR */
      restingKind?: string | null;
      /** @description Mean heart rate of the waking day before, bpm */
      dayHr?: number | null;
      /** @description Breaths a minute in the night window */
      respiratoryRate?: number | null;
      /** @description Blood oxygen in the night window, % */
      spo2?: number | null;
      /** @description Night temperature: degrees, or a deviation (temperatureKind) */
      temperature?: number | null;
      /** @description celsius or deviation */
      temperatureKind?: string | null;
      steps?: number | null;
      /** @description kcal */
      activeEnergy?: number | null;
      vo2max?: number | null;
      scores?: components['schemas']['WellnessScores'] | null;
    } & {
      [key: string]: unknown;
    };
    WellnessDayDocumentInput: {
      sleep?: components['schemas']['WellnessNightInput'] | null;
      /** @description Minutes napped */
      naps?: number | null;
      /** @description Mean heart rate variability in the night window, ms */
      hrv?: number | null;
      /** @description sdnn or rmssd */
      hrvKind?: string | null;
      /** @description Mean heart rate in the night window, bpm */
      nightHr?: number | null;
      /** @description night, or store: the store's resting HR */
      restingKind?: string | null;
      /** @description Mean heart rate of the waking day before, bpm */
      dayHr?: number | null;
      /** @description Breaths a minute in the night window */
      respiratoryRate?: number | null;
      /** @description Blood oxygen in the night window, % */
      spo2?: number | null;
      /** @description Night temperature: degrees, or a deviation (temperatureKind) */
      temperature?: number | null;
      /** @description celsius or deviation */
      temperatureKind?: string | null;
      steps?: number | null;
      /** @description kcal */
      activeEnergy?: number | null;
      vo2max?: number | null;
      scores?: components['schemas']['WellnessScoresInput'] | null;
    } & {
      [key: string]: unknown;
    };
    WellnessDeletion: {
      deleted_days: number;
      deleted_check_ins: number;
    };
    WellnessEnergy: {
      /** Format: date-time */
      wokeAt: string;
      strain: number;
      trainingPoints: number;
      stress?: number | null;
      stressPoints: number;
      /** @description The estimate from each minute after waking on, as long as nothing is trained */
      course: ({
        after: number;
        value: number;
      } & {
        [key: string]: unknown;
      })[];
      tonight?: number | null;
      tonightStrain?: number | null;
      bedtime?: string | null;
    } & {
      [key: string]: unknown;
    };
    WellnessEnergyInput: {
      /** Format: date-time */
      wokeAt: string;
      strain: number;
      trainingPoints: number;
      stress?: number | null;
      stressPoints: number;
      /** @description The estimate from each minute after waking on, as long as nothing is trained */
      course: ({
        after: number;
        value: number;
      } & {
        [key: string]: unknown;
      })[];
      tonight?: number | null;
      tonightStrain?: number | null;
      bedtime?: string | null;
    } & {
      [key: string]: unknown;
    };
    WellnessHeartZones: {
      /** @description The lowest bpm of zones 2 to 5 */
      lowers: number[];
      /** @description reserve (resting and maximum heart rate) or maximum (that alone) */
      from: string;
    } & {
      [key: string]: unknown;
    };
    WellnessHeartZonesInput: {
      /** @description The lowest bpm of zones 2 to 5 */
      lowers: number[];
      /** @description reserve (resting and maximum heart rate) or maximum (that alone) */
      from: string;
    } & {
      [key: string]: unknown;
    };
    WellnessLoad: {
      /** @description calibrating, below, steady, building, pushing or overreaching */
      status: string;
      lifting: number;
      cardio: number;
      /** @description Load points of a usual week */
      usual?: number | null;
      ratio?: number | null;
      notRecovering?: boolean | null;
      /** @description Six blocks of 7 days, oldest first */
      weeks: ({
        lifting: number;
        cardio: number;
      } & {
        [key: string]: unknown;
      })[];
    } & {
      [key: string]: unknown;
    };
    WellnessLoadInput: {
      /** @description calibrating, below, steady, building, pushing or overreaching */
      status: string;
      lifting: number;
      cardio: number;
      /** @description Load points of a usual week */
      usual?: number | null;
      ratio?: number | null;
      notRecovering?: boolean | null;
      /** @description Six blocks of 7 days, oldest first */
      weeks: ({
        lifting: number;
        cardio: number;
      } & {
        [key: string]: unknown;
      })[];
    } & {
      [key: string]: unknown;
    };
    WellnessMarker: {
      value: number;
      /** @description The day it is from, when that is an earlier one */
      day?: string | null;
      kind?: string | null;
      /** @description typed or logged; absent when measured */
      from?: string | null;
      /** @description Mean of the last 7 days */
      average?: number | null;
      low?: number | null;
      high?: number | null;
      /** @description Where the value lies against the normal range */
      mark?: string | null;
      /** @description Days known so far, while the normal range is learned */
      nights?: number | null;
      /** @description Sleep needed that night, minutes */
      needed?: number | null;
    } & {
      [key: string]: unknown;
    };
    WellnessMarkerInput: {
      value: number;
      /** @description The day it is from, when that is an earlier one */
      day?: string | null;
      kind?: string | null;
      /** @description typed or logged; absent when measured */
      from?: string | null;
      /** @description Mean of the last 7 days */
      average?: number | null;
      low?: number | null;
      high?: number | null;
      /** @description Where the value lies against the normal range */
      mark?: string | null;
      /** @description Days known so far, while the normal range is learned */
      nights?: number | null;
      /** @description Sleep needed that night, minutes */
      needed?: number | null;
    } & {
      [key: string]: unknown;
    };
    WellnessNight: {
      /**
       * Format: date-time
       * @description First sample of the session, in-bed time included
       */
      start?: string;
      /** Format: date-time */
      end?: string;
      /**
       * Format: date-time
       * @description First asleep moment: the night window starts
       */
      asleepFrom?: string;
      /** Format: date-time */
      asleepTo?: string;
      asleepMinutes?: number;
      inBedMinutes?: number;
      awakeMinutes?: number;
      awakenings?: number;
      /** @description False when the source wrote only "asleep" */
      hasStages?: boolean;
      deepMinutes?: number;
      remMinutes?: number;
      lightMinutes?: number;
      /** @description The app or device that recorded the night */
      source?: string;
    } & {
      [key: string]: unknown;
    };
    WellnessNightInput: {
      /**
       * Format: date-time
       * @description First sample of the session, in-bed time included
       */
      start?: string;
      /** Format: date-time */
      end?: string;
      /**
       * Format: date-time
       * @description First asleep moment: the night window starts
       */
      asleepFrom?: string;
      /** Format: date-time */
      asleepTo?: string;
      asleepMinutes?: number;
      inBedMinutes?: number;
      awakeMinutes?: number;
      awakenings?: number;
      /** @description False when the source wrote only "asleep" */
      hasStages?: boolean;
      deepMinutes?: number;
      remMinutes?: number;
      lightMinutes?: number;
      /** @description The app or device that recorded the night */
      source?: string;
    } & {
      [key: string]: unknown;
    };
    WellnessPlan: {
      /**
       * @description What the lifter chose for the day: hold (same weights as last time), lighter (fewer sets and more reps in reserve; on a cardio-only day, easier cardio), asPlanned (trained as planned), move (moved the day), rest (rested)
       * @enum {string}
       */
      choice: 'hold' | 'lighter' | 'asPlanned' | 'move' | 'rest';
      /**
       * @description What Readiness offered: hold (keep weights), lighter (a lighter session) or asPlanned (no change offered)
       * @enum {string}
       */
      level: 'asPlanned' | 'hold' | 'lighter';
      /** @description True when the app applied the offer on its own (a setting) instead of the lifter picking it */
      auto: boolean;
    };
    WellnessReadinessDetails: {
      /** @description watch, checkIn or both */
      source: string;
      /** @description checkInOnly, learning or full */
      confidence: string;
      learning?: boolean | null;
      parts: ({
        /** @description hrv, nightHr, sleep or body */
        part: string;
        /** @description 0-100 */
        points: number;
        /** @description Share of the score, % */
        weight: number;
        value?: number | null;
        /** @description watch or typed */
        from?: string | null;
        /** @description How it was measured, e.g. sdnn or rmssd */
        kind?: string | null;
        low?: number | null;
        high?: number | null;
      } & {
        [key: string]: unknown;
      })[];
      /** @description The parts together, before anything is taken off */
      weighted: number;
      warnings: ({
        /** @description breathing, temperature or spo2 */
        signal: string;
        value: number;
        /** @description Against the lifter's own mean */
        fromMean: number;
        /** @description Points taken off; 0 within the normal range */
        points: number;
        low?: number | null;
        high?: number | null;
      } & {
        [key: string]: unknown;
      })[];
      warningPoints: number;
      /** @description Off for yesterday's Strain, without heart data */
      loadPenalty?: number | null;
      yesterdayStrain?: number | null;
      /** @description What it suggests for the plan: asPlanned, hold or lighter */
      level: string;
      /** @description A rest day is suggested before a lighter session */
      restFirst?: boolean | null;
      /** @description The line of advice, by its name in the app */
      line: string;
      /** @description The session the line names */
      lineFor?: string | null;
    } & {
      [key: string]: unknown;
    };
    WellnessReadinessDetailsInput: {
      /** @description watch, checkIn or both */
      source: string;
      /** @description checkInOnly, learning or full */
      confidence: string;
      learning?: boolean | null;
      parts: ({
        /** @description hrv, nightHr, sleep or body */
        part: string;
        /** @description 0-100 */
        points: number;
        /** @description Share of the score, % */
        weight: number;
        value?: number | null;
        /** @description watch or typed */
        from?: string | null;
        /** @description How it was measured, e.g. sdnn or rmssd */
        kind?: string | null;
        low?: number | null;
        high?: number | null;
      } & {
        [key: string]: unknown;
      })[];
      /** @description The parts together, before anything is taken off */
      weighted: number;
      warnings: ({
        /** @description breathing, temperature or spo2 */
        signal: string;
        value: number;
        /** @description Against the lifter's own mean */
        fromMean: number;
        /** @description Points taken off; 0 within the normal range */
        points: number;
        low?: number | null;
        high?: number | null;
      } & {
        [key: string]: unknown;
      })[];
      warningPoints: number;
      /** @description Off for yesterday's Strain, without heart data */
      loadPenalty?: number | null;
      yesterdayStrain?: number | null;
      /** @description What it suggests for the plan: asPlanned, hold or lighter */
      level: string;
      /** @description A rest day is suggested before a lighter session */
      restFirst?: boolean | null;
      /** @description The line of advice, by its name in the app */
      line: string;
      /** @description The session the line names */
      lineFor?: string | null;
    } & {
      [key: string]: unknown;
    };
    WellnessScores: {
      /** @description Version of the formulas; the app rewrites its snapshots when it goes up */
      algorithm: number;
      /** @description Sleep score, 0-100 */
      sleep?: number | null;
      /** @description Minutes of sleep the night needed */
      sleepNeeded?: number | null;
      /** @description Readiness score, 1-100 */
      readiness?: number | null;
      /** @description low, moderate or high */
      readinessBand?: string | null;
      /** @description Several body signals were outside their normal range */
      bodySignalsOff?: boolean | null;
      /** @description The check-in these numbers count, by its answeredAt; absent when they count none */
      checkInAt?: string | null;
      /** @description When the phone last changed these numbers */
      at?: string | null;
      readinessDetails?: components['schemas']['WellnessReadinessDetails'] | null;
      sleepDetails?: components['schemas']['WellnessSleepDetails'] | null;
      strain?: components['schemas']['WellnessStrain'] | null;
      load?: components['schemas']['WellnessLoad'] | null;
      /** @description Only of the day the phone last wrote as today */
      energy?: components['schemas']['WellnessEnergy'] | null;
      /** @description The biomarkers of the day, by name */
      markers?: {
        [key: string]: components['schemas']['WellnessMarker'];
      } | null;
      /** @description The scores' usual range as it stood that day */
      normals?:
        | ({
            readiness?:
              | ({
                  low?: number | null;
                  high?: number | null;
                } & {
                  [key: string]: unknown;
                })
              | null;
            sleep?:
              | ({
                  low?: number | null;
                  high?: number | null;
                } & {
                  [key: string]: unknown;
                })
              | null;
            /** @description The same with the day counted */
            after?:
              | ({
                  readiness?:
                    | ({
                        low?: number | null;
                        high?: number | null;
                      } & {
                        [key: string]: unknown;
                      })
                    | null;
                  sleep?:
                    | ({
                        low?: number | null;
                        high?: number | null;
                      } & {
                        [key: string]: unknown;
                      })
                    | null;
                } & {
                  [key: string]: unknown;
                })
              | null;
          } & {
            [key: string]: unknown;
          })
        | null;
      /** @description Biological age: an estimate from habits, not a measurement */
      age?: components['schemas']['WellnessAge'] | null;
      /** @description The automatic heart-rate zones, whatever the lifter's own are; only of the day the phone last wrote as today */
      heartZones?: components['schemas']['WellnessHeartZones'] | null;
    } & {
      [key: string]: unknown;
    };
    WellnessScoresInput: {
      /** @description Version of the formulas; the app rewrites its snapshots when it goes up */
      algorithm: number;
      /** @description Sleep score, 0-100 */
      sleep?: number | null;
      /** @description Minutes of sleep the night needed */
      sleepNeeded?: number | null;
      /** @description Readiness score, 1-100 */
      readiness?: number | null;
      /** @description low, moderate or high */
      readinessBand?: string | null;
      /** @description Several body signals were outside their normal range */
      bodySignalsOff?: boolean | null;
      /** @description The check-in these numbers count, by its answeredAt; absent when they count none */
      checkInAt?: string | null;
      /** @description When the phone last changed these numbers */
      at?: string | null;
      readinessDetails?: components['schemas']['WellnessReadinessDetailsInput'] | null;
      sleepDetails?: components['schemas']['WellnessSleepDetailsInput'] | null;
      strain?: components['schemas']['WellnessStrainInput'] | null;
      load?: components['schemas']['WellnessLoadInput'] | null;
      /** @description Only of the day the phone last wrote as today */
      energy?: components['schemas']['WellnessEnergyInput'] | null;
      /** @description The biomarkers of the day, by name */
      markers?: {
        [key: string]: components['schemas']['WellnessMarkerInput'];
      } | null;
      /** @description The scores' usual range as it stood that day */
      normals?:
        | ({
            readiness?:
              | ({
                  low?: number | null;
                  high?: number | null;
                } & {
                  [key: string]: unknown;
                })
              | null;
            sleep?:
              | ({
                  low?: number | null;
                  high?: number | null;
                } & {
                  [key: string]: unknown;
                })
              | null;
            /** @description The same with the day counted */
            after?:
              | ({
                  readiness?:
                    | ({
                        low?: number | null;
                        high?: number | null;
                      } & {
                        [key: string]: unknown;
                      })
                    | null;
                  sleep?:
                    | ({
                        low?: number | null;
                        high?: number | null;
                      } & {
                        [key: string]: unknown;
                      })
                    | null;
                } & {
                  [key: string]: unknown;
                })
              | null;
          } & {
            [key: string]: unknown;
          })
        | null;
      /** @description Biological age: an estimate from habits, not a measurement */
      age?: components['schemas']['WellnessAgeInput'] | null;
      /** @description The automatic heart-rate zones, whatever the lifter's own are; only of the day the phone last wrote as today */
      heartZones?: components['schemas']['WellnessHeartZonesInput'] | null;
    } & {
      [key: string]: unknown;
    };
    WellnessSleepDetails: {
      /** @description The night comes from the check-in */
      logged?: boolean | null;
      asleep?: number | null;
      /** @description Minutes of sleep the night needed, not rounded */
      needed?: number | null;
      /** @description great, good, fair or poor */
      band?: string | null;
      bedtime?: number | null;
      wake?: number | null;
      usualBedtime?: number | null;
      /** @description Points 0-100 and share of the score, % */
      parts?:
        | ({
            part: string;
            points: number;
            weight: number;
          } & {
            [key: string]: unknown;
          })[]
        | null;
      missing?:
        | ({
            part: string;
            why: string;
          } & {
            [key: string]: unknown;
          })[]
        | null;
      deepTarget?: number | null;
      remTarget?: number | null;
      /** @description Minutes over (or, below zero, under) the goal in 7 nights */
      bank: number;
      /** @description The nights the bank is made of, newest first; absent from an older app */
      bankNights?:
        | ({
            /** @description Against the goal; absent without data */
            minutes?: number | null;
            /** @description How much the night counts in the bank, 0-1 */
            weight: number;
          } & {
            [key: string]: unknown;
          })[]
        | null;
      tonight: {
        needed: number;
        goal: number;
        /** @description More for the day's training, minutes */
        training: number;
        trainingPoints: number;
        /** @description More to pay back the debt, minutes */
        payback: number;
        debt: number;
      } & {
        [key: string]: unknown;
      };
    } & {
      [key: string]: unknown;
    };
    WellnessSleepDetailsInput: {
      /** @description The night comes from the check-in */
      logged?: boolean | null;
      asleep?: number | null;
      /** @description Minutes of sleep the night needed, not rounded */
      needed?: number | null;
      /** @description great, good, fair or poor */
      band?: string | null;
      bedtime?: number | null;
      wake?: number | null;
      usualBedtime?: number | null;
      /** @description Points 0-100 and share of the score, % */
      parts?:
        | ({
            part: string;
            points: number;
            weight: number;
          } & {
            [key: string]: unknown;
          })[]
        | null;
      missing?:
        | ({
            part: string;
            why: string;
          } & {
            [key: string]: unknown;
          })[]
        | null;
      deepTarget?: number | null;
      remTarget?: number | null;
      /** @description Minutes over (or, below zero, under) the goal in 7 nights */
      bank: number;
      /** @description The nights the bank is made of, newest first; absent from an older app */
      bankNights?:
        | ({
            /** @description Against the goal; absent without data */
            minutes?: number | null;
            /** @description How much the night counts in the bank, 0-1 */
            weight: number;
          } & {
            [key: string]: unknown;
          })[]
        | null;
      tonight: {
        needed: number;
        goal: number;
        /** @description More for the day's training, minutes */
        training: number;
        trainingPoints: number;
        /** @description More to pay back the debt, minutes */
        payback: number;
        debt: number;
      } & {
        [key: string]: unknown;
      };
    } & {
      [key: string]: unknown;
    };
    WellnessStrain: {
      /** @description Strain, 0-100 */
      value: number;
      /** @description Load points */
      lifting: number;
      /** @description Load points */
      cardio: number;
      /** @description Load points of a usual training day */
      usualDay?: number | null;
      /** @description The Strain such a day reads as */
      usualDayReads?: number | null;
      /** @description The range the day's Readiness sets */
      target?:
        | ({
            low?: number | null;
            high?: number | null;
          } & {
            [key: string]: unknown;
          })
        | null;
      /** @description Strain once the plan of the day is done */
      planned?: number | null;
      sessions?:
        | ({
            /** @description Id of the workout */
            workout: string;
            hardSets?: number | null;
            easySets?: number | null;
            /** @description Load points */
            lifting?: number | null;
            cardio?:
              | ({
                  exercise: string;
                  points: number;
                  minutes: number;
                  /** @description Points a minute, without minutes in each zone */
                  weight?: number | null;
                  /** @description Minutes in each heart-rate zone */
                  zones?: number[] | null;
                } & {
                  [key: string]: unknown;
                })[]
              | null;
          } & {
            [key: string]: unknown;
          })[]
        | null;
    } & {
      [key: string]: unknown;
    };
    WellnessStrainInput: {
      /** @description Strain, 0-100 */
      value: number;
      /** @description Load points */
      lifting: number;
      /** @description Load points */
      cardio: number;
      /** @description Load points of a usual training day */
      usualDay?: number | null;
      /** @description The Strain such a day reads as */
      usualDayReads?: number | null;
      /** @description The range the day's Readiness sets */
      target?:
        | ({
            low?: number | null;
            high?: number | null;
          } & {
            [key: string]: unknown;
          })
        | null;
      /** @description Strain once the plan of the day is done */
      planned?: number | null;
      sessions?:
        | ({
            /** @description Id of the workout */
            workout: string;
            hardSets?: number | null;
            easySets?: number | null;
            /** @description Load points */
            lifting?: number | null;
            cardio?:
              | ({
                  exercise: string;
                  points: number;
                  minutes: number;
                  /** @description Points a minute, without minutes in each zone */
                  weight?: number | null;
                  /** @description Minutes in each heart-rate zone */
                  zones?: number[] | null;
                } & {
                  [key: string]: unknown;
                })[]
              | null;
          } & {
            [key: string]: unknown;
          })[]
        | null;
    } & {
      [key: string]: unknown;
    };
    Workout: {
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      started_at: string;
      /** @default null */
      completed_at: string | null;
      /** @default null */
      program_id: string | null;
      /** @default null */
      cycle: number | null;
      /** @default null */
      week_number: number | null;
      /** @default null */
      day_id: string | null;
      /** @default null */
      plan: components['schemas']['RoutineDocument'] | null;
      /** @default null */
      routine_id: string | null;
      /** @default null */
      name: string | null;
      /**
       * @description The order the lifter put the exercises in for this workout: plan slot ids, `/exerciseId` for one outside the plan; null keeps the plan order
       * @default null
       */
      exercise_order: string[] | null;
      /**
       * @description What the lifter changed about a program day's exercises for this workout only: a JSON merge patch of slot fields per slot id, laid over the day as the run plans it; null for none
       * @default null
       */
      slot_patches: {
        [key: string]: components['schemas']['SlotPatch'];
      } | null;
      /**
       * @description The health store another app recorded this workout in, when the app imported it from there; null for a workout logged in the app
       * @default null
       */
      imported_from: ('apple_health' | 'health_connect') | null;
      /**
       * @description The workout's Readiness mark: started at last time's weights (`hold`) or made lighter (`lighter`) for the day’s Readiness; null for an ordinary workout, and always null for a coach acting for the client (health data)
       * @default null
       */
      readiness: components['schemas']['WorkoutReadiness'] | null;
      /**
       * @description The lifter's note on the whole workout: how it went, what to change; null for none
       * @default null
       */
      note: string | null;
      /**
       * @description Seconds in pauses already ended; the workout's time leaves them out
       * @default 0
       */
      paused_seconds: number;
      /**
       * @description When the pause going on now began; null while the workout runs
       * @default null
       */
      paused_at: string | null;
      id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
      exercises: components['schemas']['WorkoutExercise'][];
      totals: components['schemas']['WorkoutTotals'];
    };
    WorkoutChangeInput: {
      name?: string | null;
      /**
       * Format: date-time
       * @description Moves a finished workout: it lasts as long as before and its sets move with it
       * @example 2026-12-05T10:00:00.000000Z
       */
      started_at?: string;
      /** @description null opens a finished workout again */
      completed_at?: string | null;
      /** @description How long a finished workout lasted, without pauses; instead of completed_at */
      duration_seconds?: number;
      /** @description The lifter's note on the whole workout; null or blank takes it off */
      note?: string | null;
    };
    WorkoutData: {
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      started_at: string;
      /** @default null */
      completed_at: string | null;
      /** @default null */
      program_id: string | null;
      /** @default null */
      cycle: number | null;
      /** @default null */
      week_number: number | null;
      /** @default null */
      day_id: string | null;
      /** @default null */
      plan: components['schemas']['RoutineDocument'] | null;
      /** @default null */
      routine_id: string | null;
      /** @default null */
      name: string | null;
      /**
       * @description The order the lifter put the exercises in for this workout: plan slot ids, `/exerciseId` for one outside the plan; null keeps the plan order
       * @default null
       */
      exercise_order: string[] | null;
      /**
       * @description What the lifter changed about a program day's exercises for this workout only: a JSON merge patch of slot fields per slot id, laid over the day as the run plans it; null for none
       * @default null
       */
      slot_patches: {
        [key: string]: components['schemas']['SlotPatch'];
      } | null;
      /**
       * @description The health store another app recorded this workout in, when the app imported it from there; null for a workout logged in the app
       * @default null
       */
      imported_from: ('apple_health' | 'health_connect') | null;
      /**
       * @description The workout's Readiness mark: started at last time's weights (`hold`) or made lighter (`lighter`) for the day’s Readiness; null for an ordinary workout, and always null for a coach acting for the client (health data)
       * @default null
       */
      readiness: components['schemas']['WorkoutReadiness'] | null;
      /**
       * @description The lifter's note on the whole workout: how it went, what to change; null for none
       * @default null
       */
      note: string | null;
      /**
       * @description Seconds in pauses already ended; the workout's time leaves them out
       * @default 0
       */
      paused_seconds: number;
      /**
       * @description When the pause going on now began; null while the workout runs
       * @default null
       */
      paused_at: string | null;
    };
    WorkoutDataInput: {
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      started_at: string;
      /** @default null */
      completed_at: string | null;
      /** @default null */
      program_id: string | null;
      /** @default null */
      cycle: number | null;
      /** @default null */
      week_number: number | null;
      /** @default null */
      day_id: string | null;
      /** @default null */
      plan: components['schemas']['RoutineDocumentInput'] | null;
      /** @default null */
      routine_id: string | null;
      /** @default null */
      name: string | null;
      /**
       * @description The order the lifter put the exercises in for this workout: plan slot ids, `/exerciseId` for one outside the plan; null keeps the plan order
       * @default null
       */
      exercise_order: string[] | null;
      /**
       * @description What the lifter changed about a program day's exercises for this workout only: a JSON merge patch of slot fields per slot id, laid over the day as the run plans it; null for none
       * @default null
       */
      slot_patches: {
        [key: string]: components['schemas']['SlotPatchInput'];
      } | null;
      /**
       * @description The health store another app recorded this workout in, when the app imported it from there; null for a workout logged in the app
       * @default null
       */
      imported_from: ('apple_health' | 'health_connect') | null;
      /**
       * @description The workout's Readiness mark: started at last time's weights (`hold`) or made lighter (`lighter`) for the day’s Readiness; null for an ordinary workout, and always null for a coach acting for the client (health data)
       * @default null
       */
      readiness: components['schemas']['WorkoutReadinessInput'] | null;
      /**
       * @description The lifter's note on the whole workout: how it went, what to change; null for none
       * @default null
       */
      note: string | null;
      /**
       * @description Seconds in pauses already ended; the workout's time leaves them out
       * @default 0
       */
      paused_seconds: number;
      /**
       * @description When the pause going on now began; null while the workout runs
       * @default null
       */
      paused_at: string | null;
    };
    WorkoutExercise: {
      workout_id: string;
      position: number;
      exercise_id: string;
      /** @default null */
      slot_id: string | null;
      /** @default false */
      skipped: boolean;
      /** @default null */
      extra_sets: {
        [key: string]: number;
      } | null;
      /**
       * @description Sets taken out of this workout only, per set type: their indexes among the sets of that type, planned or added. They are neither shown nor asked for, and count as not done. Null when none
       * @default null
       */
      removed_sets: {
        [key: string]: number[];
      } | null;
      /**
       * @description When the lifter completed the exercise with planned sets left undone; the sets not logged were not done (neither performed nor failed). Null when not completed early
       * @default null
       */
      completed_at: string | null;
      id: string;
      /**
       * Format: date-time
       * @example 2026-12-05T10:00:00.000000Z
       */
      updated_at: string;
      sets: components['schemas']['LoggedSet'][];
    };
    WorkoutExerciseData: {
      workout_id: string;
      position: number;
      exercise_id: string;
      /** @default null */
      slot_id: string | null;
      /** @default false */
      skipped: boolean;
      /** @default null */
      extra_sets: {
        [key: string]: number;
      } | null;
      /**
       * @description Sets taken out of this workout only, per set type: their indexes among the sets of that type, planned or added. They are neither shown nor asked for, and count as not done. Null when none
       * @default null
       */
      removed_sets: {
        [key: string]: number[];
      } | null;
      /**
       * @description When the lifter completed the exercise with planned sets left undone; the sets not logged were not done (neither performed nor failed). Null when not completed early
       * @default null
       */
      completed_at: string | null;
    };
    WorkoutExerciseDataInput: {
      workout_id: string;
      position: number;
      exercise_id: string;
      /** @default null */
      slot_id: string | null;
      /** @default false */
      skipped: boolean;
      /** @default null */
      extra_sets: {
        [key: string]: number;
      } | null;
      /**
       * @description Sets taken out of this workout only, per set type: their indexes among the sets of that type, planned or added. They are neither shown nor asked for, and count as not done. Null when none
       * @default null
       */
      removed_sets: {
        [key: string]: number[];
      } | null;
      /**
       * @description When the lifter completed the exercise with planned sets left undone; the sets not logged were not done (neither performed nor failed). Null when not completed early
       * @default null
       */
      completed_at: string | null;
    };
    WorkoutPage: {
      workouts: components['schemas']['Workout'][];
      /** @description Pass as `before` for the next page; null at the end */
      next: string | null;
    };
    WorkoutReadiness: {
      /**
       * @description How the workout was eased
       * @enum {string}
       */
      level: 'hold' | 'lighter';
      /**
       * @description The morning’s Readiness band the level came from
       * @enum {string}
       */
      band?: 'low' | 'moderate' | 'high';
      /** @description The morning’s Readiness score */
      score?: number;
      /** @description Working sets the app took out, by slot id: their indexes among the working sets */
      removed?: {
        [key: string]: number[];
      };
      /** @description Slots the app gave one more rep in reserve */
      patched?: string[];
      /** @description Cardio slots the app made easier (zone 2, shorter), by slot id: their set lists as they were before (`warmups`, `sets`, `extensions`), so Undo puts them back */
      cardio?: {
        [key: string]: components['schemas']['SlotPatch'];
      };
    } & {
      [key: string]: unknown;
    };
    WorkoutReadinessInput: {
      /**
       * @description How the workout was eased
       * @enum {string}
       */
      level: 'hold' | 'lighter';
      /**
       * @description The morning’s Readiness band the level came from
       * @enum {string}
       */
      band?: 'low' | 'moderate' | 'high';
      /** @description The morning’s Readiness score */
      score?: number;
      /** @description Working sets the app took out, by slot id: their indexes among the working sets */
      removed?: {
        [key: string]: number[];
      };
      /** @description Slots the app gave one more rep in reserve */
      patched?: string[];
      /** @description Cardio slots the app made easier (zone 2, shorter), by slot id: their set lists as they were before (`warmups`, `sets`, `extensions`), so Undo puts them back */
      cardio?: {
        [key: string]: components['schemas']['SlotPatchInput'];
      };
    } & {
      [key: string]: unknown;
    };
    WorkoutRecord: {
      exercise_id: string;
      name: string | null;
      /** @enum {string} */
      kind: 'weight' | 'oneRepMax' | 'reps' | 'volume' | 'distance' | 'duration' | 'pace';
      /** @description Kilograms, reps, meters or seconds (per kilometer for a pace) */
      value: number;
      /** @description The best it beat */
      previous: number;
      /** @description The set behind it, where one set is */
      weight: number | null;
      reps: number | null;
      seconds: number | null;
      meters: number | null;
    };
    WorkoutRecords: {
      /** @description Only the workouts that set some, oldest first */
      workouts: {
        workout_id: string;
        /** @description One per exercise and kind of record */
        records: number;
      }[];
    };
    WorkoutSummary: {
      totals: components['schemas']['WorkoutTotals'];
      records: components['schemas']['WorkoutRecord'][];
      /** @description Sets per muscle, most first */
      muscles: {
        muscle: string;
        /** @description Credited sets: a set's credit times the muscle's share of it */
        sets: number;
        direct_sets: number;
        indirect_sets: number;
      }[];
      /** @description How a guided cardio session kept to its range; null without a heart rate */
      guided: components['schemas']['GuidedResult'] | null;
      /** @description Notes written on its exercises during it, one an exercise: the latest */
      notes: {
        exercise_id: string;
        note: components['schemas']['ExerciseNote'];
      }[];
      /** @description The same workout the time before: of the program day or of the routine */
      previous: {
        id: string;
        /**
         * Format: date-time
         * @example 2026-12-05T10:00:00.000000Z
         */
        started_at: string;
        totals: components['schemas']['WorkoutTotals'];
      } | null;
      /** @description What a finished workout outside a program can do for the routines: become one, or bring the one it was trained from up to what was done */
      routine_offer: ('save' | 'update') | null;
    };
    /** @description What the workout amounts to, counted as the app counts it; clients show it as is */
    WorkoutTotals: {
      /** @description Sets that are not warm-ups and hold something done */
      work_sets: number;
      /** @description Weight × reps of the work sets, in the unit the weights are in */
      volume: number;
      /** @description Exercises with at least one set */
      exercises: number;
      /** @description Start to finish, or to the last set of an unfinished workout; null without sets or past six hours */
      duration_seconds: number | null;
      /** @description Distance of its cardio exercises, warm-ups included */
      cardio_meters: number;
      /** @description Average heart rate of its cardio, by the time of the sets that have one */
      cardio_heart_rate: number | null;
    };
  };
  responses: never;
  parameters: never;
  requestBodies: never;
  headers: never;
  pathItems: never;
}
export type $defs = Record<string, never>;
export interface operations {
  health: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            /** @enum {string} */
            status: 'ok' | 'degraded';
            /** @enum {string} */
            database: 'ok' | 'unreachable';
            commit: string | null;
          };
        };
      };
      /** @description Default Response */
      503: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            /** @enum {string} */
            status: 'ok' | 'degraded';
            /** @enum {string} */
            database: 'ok' | 'unreachable';
            commit: string | null;
          };
        };
      };
    };
  };
  syncPush: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['PushRequestInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['PushResponse'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      413: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['BatchTooLargeProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  syncErase: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['EraseRequestInput'];
      };
    };
    responses: {
      /** @description Erased */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  syncOverview: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['SyncOverview'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  syncPull: {
    parameters: {
      query?: {
        /** @description The cursor of the last pull; 0 at first */
        cursor?: number;
        limit?: number;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['PullResponse'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listWorkouts: {
    parameters: {
      query?: {
        limit?: number;
        /** @description `next` of the previous page */
        before?: string;
        /** @description The first of the lifter's days to list */
        from?: string;
        /** @description The last day to list */
        to?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['WorkoutPage'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  startWorkout: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['StartWorkoutInput'];
      };
    };
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Workout'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getWorkout: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Workout'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  deleteWorkout: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  changeWorkout: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['WorkoutChangeInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Workout'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  finishWorkout: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': {
          /**
           * Format: date-time
           * @example 2026-12-05T10:00:00.000000Z
           */
          completed_at?: string;
        };
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Workout'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  pauseWorkout: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Workout'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  resumeWorkout: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Workout'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  logSet: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['NewSetInput'];
      };
    };
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['LoggedSet'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  removeSet: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  changeSet: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['SetChangeInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['LoggedSet'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getRunningWorkout: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            workout: components['schemas']['LiveWorkout'] | null;
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getWorkoutSheet: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['LiveWorkout'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  changeWorkoutSheet: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': {
          changes: components['schemas']['SheetChangeInput'][];
        };
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['LiveWorkout'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getExerciseAlternatives: {
    parameters: {
      query: {
        slot_id: string;
      };
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ExerciseAlternatives'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getWorkoutSummary: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['WorkoutSummary'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  updateRoutineFromWorkout: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            routine_id: string;
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  saveWorkoutAsRoutine: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': {
          name: string;
        };
      };
    };
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            routine_id: string;
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  lastTimeOfExercises: {
    parameters: {
      query: {
        /** @description The ids of the exercises, with commas between them */
        ids: string;
        /** @description Only workouts begun before this moment; every one begun so far when left out */
        before?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['LastTimes'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listRoutines: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            routines: components['schemas']['Routine'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  createRoutine: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['NewRoutineInput'];
      };
    };
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Routine'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getRoutine: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Routine'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  deleteRoutine: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  changeRoutine: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['RoutineChangeInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Routine'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listRoutineFolders: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            folders: components['schemas']['RoutineFolder'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  createRoutineFolder: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['NewRoutineFolderInput'];
      };
    };
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['RoutineFolder'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getRoutineFolder: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['RoutineFolder'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  deleteRoutineFolder: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  changeRoutineFolder: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['RoutineFolderChangeInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['RoutineFolder'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  arrangeRoutines: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['RoutineShelfInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['RoutineShelf'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listCatalogPlans: {
    parameters: {
      query?: {
        /** @description Words of the name; every one has to be in it */
        q?: string;
        /** @description `program`, `specialization` (one muscle group or lift), `routines`; several separated by commas, any will do */
        type?: string;
        /** @description Training days a week; several separated by commas, any will do. A plan for 3 to 6 days fits each of them */
        days?: string;
        /** @description `beginner`, `intermediate`, `advanced`; several separated by commas, any will do */
        level?: string;
        /** @description `women` or `men`: plans written for them and those for everyone */
        audience?: 'all' | 'women' | 'men';
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            plans: components['schemas']['CatalogPlan'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getCatalogPlan: {
    parameters: {
      query?: {
        /** @description The week to show, from 1 */
        week?: number;
      };
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CatalogPlanDetail'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  addCatalogPlan: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['CatalogPlanAddInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CatalogPlanAdded'];
        };
      };
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CatalogPlanAdded'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listProgramUpdates: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            updates: components['schemas']['AvailableProgramUpdate'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  previewProgramUpdate: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ProgramUpdate'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  updateProgram: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['ProgramUpdateChoiceInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            program_id: string;
            name: string;
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listPrograms: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            programs: components['schemas']['ProgramSummary'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  createProgram: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['NewProgramInput'];
      };
    };
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Program'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getProgram: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Program'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  deleteProgram: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  changeProgram: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['ProgramChangeInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Program'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getProgramWeek: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
        week: number;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ProgramWeekView'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listExercises: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            exercises: components['schemas']['Exercise'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  createExercise: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['NewExerciseInput'];
      };
    };
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Exercise'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  searchExercises: {
    parameters: {
      query?: {
        /** @description Words of the name, in any order */
        q?: string;
        /** @description What it trains first; Back, Shoulders and Legs stand for every muscle of them */
        muscle?:
          | 'Chest'
          | 'Back'
          | 'Lats'
          | 'Mid Back'
          | 'Lower Back'
          | 'Traps'
          | 'Neck'
          | 'Shoulders'
          | 'Front Delts'
          | 'Side Delts'
          | 'Rear Delts'
          | 'Biceps'
          | 'Triceps'
          | 'Forearms'
          | 'Abs'
          | 'Obliques'
          | 'Serratus'
          | 'Legs'
          | 'Quads'
          | 'Hamstrings'
          | 'Glutes'
          | 'Adductors'
          | 'Abductors'
          | 'Hip Flexors'
          | 'Calves'
          | 'Cardio'
          | 'Full Body';
        /** @description What it is done on: an id of `GET /v1/gyms/equipment` (`leg-press`) or a word exercises list (`machine`) */
        equipment?: string;
        limit?: number;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            exercises: components['schemas']['CatalogExercise'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listExerciseCatalog: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            exercises: components['schemas']['PicturedExercise'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getExercise: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ExerciseDetail'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  changeExercise: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['ExerciseChangeInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Exercise'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  loadsForReps: {
    parameters: {
      query: {
        /** @description Kilograms */
        one_rep_max: number;
      };
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['RepLoads'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  pairExercise: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': {
          /** @description `lib.<id>`, or an exercise paired with one; null takes the pairing back */
          exercise_id: string | null;
        };
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Exercise'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  setProgressReference: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['ProgressReferenceInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ProgressReference'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listExerciseNotes: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            notes: components['schemas']['ExerciseNote'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  addExerciseNote: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': {
          text: string;
        };
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            notes: components['schemas']['ExerciseNote'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  orderExerciseNotes: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': {
          ids: string[];
        };
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            notes: components['schemas']['ExerciseNote'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  deleteExerciseNote: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
        noteId: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            notes: components['schemas']['ExerciseNote'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  updateExerciseNote: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
        noteId: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': {
          text: string;
        };
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            notes: components['schemas']['ExerciseNote'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  exerciseHistory: {
    parameters: {
      query?: {
        limit?: number;
      };
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ExerciseHistory'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  recordsSummary: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['RecordsSummary'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  weeklyVolume: {
    parameters: {
      query?: {
        weeks?: number;
        /** @description A day of the last week; the lifter's today when left out */
        day?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['WeeklyVolume'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  weeklyCardio: {
    parameters: {
      query?: {
        weeks?: number;
        /** @description A day of the last week; the lifter's today when left out */
        day?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['WeeklyCardio'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  recentTraining: {
    parameters: {
      query?: {
        days?: number;
        /** @description The last day of the span; the lifter's today when left out */
        day?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['RecentTraining'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  planVolume: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['PlanVolumeRequestInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['PlanVolume'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  trainingOverTime: {
    parameters: {
      query?: {
        /** @description Whole weeks up to the running one; the whole log when left out */
        weeks?: number;
        /** @description What a series is split by; by week when left out, by month over 60 weeks */
        by?: 'week' | 'month';
        /** @description The day to count as today; the lifter's when left out */
        day?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['TrainingOverTime'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  trainingProgress: {
    parameters: {
      query?: {
        /** @description Whole weeks up to the running one; the whole log when left out */
        weeks?: number;
        /** @description The day to count as today; the lifter's when left out */
        day?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['TrainingProgress'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  activityYear: {
    parameters: {
      query?: {
        year?: number;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ActivityYear'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  musclesOverTime: {
    parameters: {
      query?: {
        /** @description Whole weeks up to the running one; the whole log when left out */
        weeks?: number;
        /** @description What a series is split by; by week when left out, by month over 60 weeks */
        by?: 'day' | 'week' | 'month';
        /** @description The day to count as today; the lifter's when left out */
        day?: string;
        /** @description The last `weeks` whole weeks, without the running one; one when left out */
        past?: string;
        /** @description The first of picked days, in place of `weeks` */
        from?: string;
        /** @description The last of them, included; with `from` */
        to?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['MusclesOverTime'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  bodyRecovery: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['BodyRecovery'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  muscleOverTime: {
    parameters: {
      query?: {
        /** @description Whole weeks up to the running one; the whole log when left out */
        weeks?: number;
        /** @description What a series is split by; by week when left out, by month over 60 weeks */
        by?: 'day' | 'week' | 'month';
        /** @description The day to count as today; the lifter's when left out */
        day?: string;
        /** @description The last `weeks` whole weeks, without the running one; one when left out */
        past?: string;
        /** @description The first of picked days, in place of `weeks` */
        from?: string;
        /** @description The last of them, included; with `from` */
        to?: string;
      };
      header?: never;
      path: {
        muscle: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['MuscleOverTime'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  exercisesOverTime: {
    parameters: {
      query?: {
        /** @description Whole weeks up to the running one; the whole log when left out */
        weeks?: number;
        /** @description The day to count as today; the lifter's when left out */
        day?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ExercisesOverTime'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  exerciseProgress: {
    parameters: {
      query?: {
        /** @description Whole weeks up to the running one; the whole log when left out */
        weeks?: number;
        /** @description The day to count as today; the lifter's when left out */
        day?: string;
      };
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ExerciseProgress'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  recordEvents: {
    parameters: {
      query?: {
        /** @description Whole weeks up to the running one; the whole log when left out */
        weeks?: number;
        /** @description The day to count as today; the lifter's when left out */
        day?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['RecordEvents'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  workoutRecords: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['WorkoutRecords'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  cardioOverTime: {
    parameters: {
      query?: {
        /** @description Whole weeks up to the running one; the whole log when left out */
        weeks?: number;
        /** @description What a series is split by; by week when left out, by month over 60 weeks */
        by?: 'week' | 'month';
        /** @description The day to count as today; the lifter's when left out */
        day?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CardioOverTime'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  bodyWeightTrend: {
    parameters: {
      query?: {
        /** @description Whole weeks up to the running one; the whole log when left out */
        weeks?: number;
        /** @description The day to count as today; the lifter's when left out */
        day?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['BodyWeightTrend'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  bodyMeasurementTrend: {
    parameters: {
      query?: {
        /** @description Whole weeks up to the running one; the whole log when left out */
        weeks?: number;
        /** @description The day to count as today; the lifter's when left out */
        day?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['BodyMeasurementTrend'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  planToday: {
    parameters: {
      query?: {
        /** @description The lifter's local day; today in UTC when left out */
        day?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['TodayPlan'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  checkCurrentPlan: {
    parameters: {
      query?: {
        /** @description `summary` leaves the numbers of each week out */
        detail?: 'full' | 'summary';
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            /** @description The program followed, else the week of routines; null without either */
            check: components['schemas']['PlanCheck'] | null;
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  checkPlanDraft: {
    parameters: {
      query?: {
        /** @description `summary` leaves the numbers of each week out */
        detail?: 'full' | 'summary';
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['PlanCheckRequestInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['PlanCheck'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  checkRoutineWeek: {
    parameters: {
      query?: {
        /** @description `summary` leaves the numbers of each week out */
        detail?: 'full' | 'summary';
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['PlanCheck'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  checkProgram: {
    parameters: {
      query?: {
        /** @description `summary` leaves the numbers of each week out */
        detail?: 'full' | 'summary';
      };
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['PlanCheck'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  checkRoutine: {
    parameters: {
      query?: {
        /** @description `summary` leaves the numbers of each week out */
        detail?: 'full' | 'summary';
      };
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['PlanCheck'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listPlannedSessions: {
    parameters: {
      query?: {
        /** @description First day; give it with `to` */
        from?: string;
        /** @description Last day, at most 62 days after from */
        to?: string;
        /** @description Without from and to, the week (Monday to Sunday) of this day; today in UTC when left out */
        day?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            sessions: components['schemas']['PlannedSession'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getPlannedSession: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['PlannedSession'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  putPlannedSession: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['PlannedSessionPutInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['PlannedSession'];
        };
      };
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['PlannedSession'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  deletePlannedSession: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getWeekPlan: {
    parameters: {
      query?: {
        /** @description A day of the week to show; this week when left out */
        day?: string;
        /** @description The lifter's day; by default the one of the calendar their phone synced */
        today?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['WeekPlan'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  acceptWeekPlan: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['WeekPlanAcceptInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['WeekPlan'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  changeWeekPlan: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['WeekPlanChangeInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['WeekPlan'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  answerWeekPlanProposal: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['WeekPlanProposalAnswerInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['WeekPlan'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  proposeSmartWorkout: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['SmartWishInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['SmartProposal'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  changeSmartWorkout: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['SmartChangeRequestInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['SmartWorkout'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listSmartWorkoutSubstitutes: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['SmartSubstitutesRequestInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['SmartSubstitutes'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  startSmartWorkout: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['SmartStartRequestInput'];
      };
    };
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['SmartStarted'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  saveSmartWorkout: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['SmartSaveRequestInput'];
      };
    };
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['SmartSaved'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getCardioToday: {
    parameters: {
      query?: {
        /** @description The lifter's day; today in UTC when left out */
        today?: string;
        /** @description Picked by hand: the session is laid out for it */
        activity?:
          | 'run'
          | 'treadmill'
          | 'rowing'
          | 'bike'
          | 'air-bike'
          | 'elliptical'
          | 'stairs'
          | 'ski-erg'
          | 'jump-rope'
          | 'walk'
          | 'swim'
          | 'cycle'
          | 'hike'
          | 'other';
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CardioToday'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getAdaptedProgramDay: {
    parameters: {
      query?: {
        /** @description With `day_id`: this day instead of the one up next */
        week_number?: number;
        day_id?: string;
        /** @description The gym trained at now when left out */
        gym_id?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['AdaptedDayOffer'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  startAdaptedProgramDay: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['StartAdaptedDayInput'];
      };
    };
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['SmartStarted'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getRoutineWeek: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['RoutineWeek'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  setRoutineWeekday: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        weekday: number;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['RoutineWeekdayWriteInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['RoutineWeek'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  moveRoutineDay: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['RoutineWeekMoveInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['RoutineWeek'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  undoRoutineMoves: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['RoutineWeek'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getCardioCatalogue: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CardioCatalogue'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  buildCardioSession: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['CardioSessionRequestInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CardioSession'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getCardioSettings: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CardioSettings'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  changeCardioSettings: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['CardioSettingsChangeInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CardioSettings'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getCardioWeek: {
    parameters: {
      query?: {
        /** @description The lifter's day; today in UTC when left out */
        day?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CardioWeek'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  logCardio: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['NewCardioSessionInput'];
      };
    };
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            workout_id: string;
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  addCardioDetails: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['CardioDetailsChangeInput'];
      };
    };
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listBodyWeights: {
    parameters: {
      query?: {
        from?: string;
        to?: string;
        limit?: number;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            weigh_ins: components['schemas']['WeighIn'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  logBodyWeight: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': {
          /**
           * Format: date
           * @example 2026-12-05
           */
          day: string;
          kilograms: number;
        };
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['WeighIn'];
        };
      };
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['WeighIn'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  deleteBodyWeight: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getTrainingProfile: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['TrainingProfile'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  updateTrainingProfile: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['TrainingProfileChangeInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['TrainingProfile'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getGettingStarted: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['GettingStarted'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listBodyMeasurements: {
    parameters: {
      query?: {
        from?: string;
        to?: string;
        /** @description What was measured, e.g. waist or body_fat */
        kind?: string;
        limit?: number;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            measurements: components['schemas']['BodyMeasurement'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  logBodyMeasurement: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': {
          /**
           * Format: date
           * @example 2026-12-05
           */
          day: string;
          /** @enum {string} */
          kind:
            | 'body_fat'
            | 'neck'
            | 'shoulders'
            | 'chest'
            | 'waist'
            | 'hips'
            | 'biceps_left'
            | 'biceps_right'
            | 'forearm_left'
            | 'forearm_right'
            | 'thigh_left'
            | 'thigh_right'
            | 'calf_left'
            | 'calf_right';
          value: number;
        };
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['BodyMeasurement'];
        };
      };
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['BodyMeasurement'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  deleteBodyMeasurement: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getTonight: {
    parameters: {
      query?: {
        /** @description Default today on the lifter's calendar */
        day?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Tonight'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  putCheckIn: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        /** @description The day the lifter woke up on */
        day: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['CheckInAnswersInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['WellnessDay'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listWellnessDays: {
    parameters: {
      query?: {
        /** @description First day; give it with `to` */
        from?: string;
        /** @description Last day, at most 186 days counted from `from` */
        to?: string;
        /** @description Without from and to, this one day; without it the 7 days that end today (UTC) */
        day?: string;
        /** @description Which blocks of `scores` that say what the numbers are made of to answer with, separated by commas: readinessDetails, sleepDetails, strain, load, energy, markers, normals, age, heartZones; none for the numbers alone. All of them when left out */
        details?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            days: components['schemas']['WellnessDay'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getReadinessToday: {
    parameters: {
      query?: {
        /** @description The lifter's day; by default today on their calendar. At most a day off the server's */
        today?: string;
        /** @description Before a Smart workout: the lifting offer, even with no lifting planned */
        smart?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ReadinessToday'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  answerReadiness: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': {
          /** @description One of the choices of the offer; null takes the answer back, and the move it made */
          choice: ('hold' | 'lighter' | 'asPlanned' | 'move' | 'rest') | null;
          /**
           * Format: date
           * @description The lifter's day; by default today on their calendar. At most a day off the server's
           * @example 2026-12-05
           */
          today?: string;
          smart?: boolean;
        };
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ReadinessToday'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  previewEasedPlan: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['EasedPlanRequestInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['EasedPlan'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listSettings: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['SettingsList'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  changeSettings: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['SettingsChangeInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['SettingsList'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listGyms: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            gyms: components['schemas']['Gym'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  createGym: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['NewGymInput'];
      };
    };
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Gym'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getEquipmentCatalogue: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['EquipmentCatalogue'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listExercisesOutOfReach: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ExercisesOutOfReach'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getActiveGym: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['GymNow'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  chooseGym: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['GymChoiceInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['GymNow'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  deleteGym: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  changeGym: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['GymChangeInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Gym'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  duplicateGym: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Gym'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  exportBackup: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['AppBackup'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  importBackup: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['AppBackupFileInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['BackupImport'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  previewHistoryImport: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['HistoryFileInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['HistoryPreview'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['HistoryProblem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  importHistory: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['HistoryFileInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['HistoryImportResult'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['HistoryProblem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  previewOldAppImport: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['OldAppFileInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['OldAppPreview'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  importOldApp: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['OldAppFileInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['OldAppImportResult'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  exportCsv: {
    parameters: {
      query?: {
        /** @description IANA time zone the moments are written in, as they have no zone in the file */
        time_zone?: string;
      };
      header?: never;
      path: {
        file: 'workouts' | 'body-weight' | 'measurements' | 'wellness';
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description The file */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'text/csv': string;
        };
      };
      /** @description There is nothing to write yet */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  deleteTrainingHistory: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['HistoryDeletion'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  deleteWellnessData: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['WellnessDeletion'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  deleteAccountData: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['DataDeletion'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listApiKeys: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            api_keys: components['schemas']['ApiKey'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  createApiKey: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': {
          name: string;
          /**
           * @default [
           *       "read"
           *     ]
           */
          scopes?: ('read' | 'write')[];
        };
      };
    };
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CreatedApiKey'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  revokeApiKey: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  deleteAccount: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['AccountDeletion'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  keepAppleSignIn: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['AppleSignInInput'];
      };
    };
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      502: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      503: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getOAuthConsent: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': {
          /** @enum {string} */
          response_type: 'code';
          client_id: string;
          redirect_uri: string;
          code_challenge: string;
          /** @enum {string} */
          code_challenge_method: 'S256';
          scope?: string;
          resource?: string;
          state?: string;
        };
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['OAuthConsent'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  decideOAuthConsent: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': {
          request: {
            /** @enum {string} */
            response_type: 'code';
            client_id: string;
            redirect_uri: string;
            code_challenge: string;
            /** @enum {string} */
            code_challenge_method: 'S256';
            scope?: string;
            resource?: string;
            state?: string;
          };
          allow: boolean;
          /**
           * @default [
           *       "read"
           *     ]
           */
          scopes?: ('read' | 'write')[];
        };
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            redirect_to: string;
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listConnectedApps: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            connections: components['schemas']['ConnectedApp'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  disconnectApp: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getAccess: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Access'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listDayNotes: {
    parameters: {
      query: {
        /** @description First day */
        from: string;
        /** @description Last day, at most 62 days after from */
        to: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            notes: components['schemas']['DayNote'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  putDayNote: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['DayNotePutInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['DayNote'];
        };
      };
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['DayNote'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  deleteDayNote: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  markDayNoteRead: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['DayNote'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getCoachProfile: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CoachProfile'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  changeCoachProfile: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['CoachProfileChangeInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CoachProfile'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listCoachRelationships: {
    parameters: {
      query?: {
        /** @description Only links where the caller is this side */
        role?: 'coach' | 'client';
        /** @description `open` is pending or active */
        status?: 'pending' | 'active' | 'ended' | 'declined' | 'open';
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            relationships: components['schemas']['CoachRelationship'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  requestCoaching: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['CoachRequestInputInput'];
      };
    };
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CoachRelationship'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  acceptCoaching: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CoachRelationship'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  declineCoaching: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CoachRelationship'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  endCoaching: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listCoachNotifications: {
    parameters: {
      query?: {
        limit?: number;
        unread_only?: 'true' | 'false';
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CoachNotificationList'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  markCoachNotificationsRead: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['CoachNotificationsReadInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CoachUnreadCount'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listCoachInvites: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            invites: components['schemas']['CoachInvite'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  createCoachInvite: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['CoachInviteCreateInput'];
      };
    };
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CreatedCoachInvite'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  revokeCoachInvite: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  previewCoachInvite: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['CoachInviteTokenInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CoachInvitePreview'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      410: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  acceptCoachInvite: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['CoachInviteTokenInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CoachInviteAccepted'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      410: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getCoachOverview: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CoachOverview'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getCoachClient: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        clientId: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CoachClientSummary'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getCoachClientCalendar: {
    parameters: {
      query: {
        from: string;
        /** @description At most 62 days after from */
        to: string;
      };
      header?: never;
      path: {
        clientId: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CoachClientCalendar'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listProgramRuns: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            runs: components['schemas']['ProgramRunView'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  startProgramRun: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['ProgramRunStartInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ProgramRunView'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  stopProgramRun: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        programId: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  pauseProgramRun: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        programId: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['ProgramRunPauseInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ProgramRunView'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  startNextProgramCycle: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        programId: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ProgramRunView'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  restartProgramCycle: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        programId: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['ProgramCycleRestartInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            cycle: number;
            is_active: boolean;
            /**
             * Format: date-time
             * @example 2026-12-05T10:00:00.000000Z
             */
            started_at: string;
            /** @default null */
            paused_at: string | null;
            /** @default null */
            next_week_number: number | null;
            /** @default null */
            next_day_id: string | null;
            /** @default null */
            next_set_at: string | null;
            /**
             * @description Days the lifter chose not to train, of every cycle; up next steps over them (ADR 0007)
             * @default []
             */
            skipped_days: components['schemas']['SkippedDay'][];
            program_id: string;
            program_name: string;
            updated_at: string;
            deleted_workouts: number;
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listProgramRunDays: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        programId: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['RunDays'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  skipProgramRunDay: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        programId: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['RunDaySkipInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            program_id: string;
            program_name: string;
            cycle: number;
            /** @description Workouts logged in the cycle, begun or finished: what restarting it would delete */
            logged_workouts: number;
            paused: boolean;
            /** @description The day it begins while that lies ahead: until then it waits like a paused one */
            starts_on: string | null;
            /** @description The day up next; null once the cycle is done */
            next: components['schemas']['RunDayRef'] | null;
            weeks: {
              week_number: number;
              days: components['schemas']['RunDay'][];
            }[];
            leftover: components['schemas']['WeekLeftover'] | null;
            /** @description The days this skipped, for an undo */
            skipped: {
              week_number: number;
              day_id: string;
            }[];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  unskipProgramRunDays: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        programId: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['RunDayUnskipInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['RunDays'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  moveProgramRunUpNext: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        programId: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['RunDayUpNextInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['RunDays'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  assignPlanToClients: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['CoachAssignInputInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CoachAssignResult'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listCoachClientNotes: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        clientId: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            notes: components['schemas']['CoachClientNote'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  addCoachClientNote: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        clientId: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['CoachClientNoteTextInput'];
      };
    };
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CoachClientNote'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  deleteCoachClientNote: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        clientId: string;
        noteId: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  changeCoachClientNote: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        clientId: string;
        noteId: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['CoachClientNoteTextInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['CoachClientNote'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getAccountCapabilities: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['AccountCapabilities'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listShares: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            shares: components['schemas']['Share'][];
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  createShare: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['NewShareInput'];
      };
    };
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Share'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  revokeShare: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      204: {
        headers: {
          [name: string]: unknown;
        };
        content?: never;
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  changeShare: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['ShareChangeInput'];
      };
    };
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Share'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  refreshShare: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        id: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Share'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  listPublicShares: {
    parameters: {
      query?: {
        /** @description Words in the name or the author */
        q?: string;
        /** @description `next_cursor` of the page before */
        cursor?: string;
        limit?: number;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': {
            shares: components['schemas']['PublicShareSummary'][];
            next_cursor: string | null;
          };
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getPublicShare: {
    parameters: {
      query?: never;
      header?: never;
      path: {
        slug: string;
      };
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['PublicShare'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  importPlan: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody: {
      content: {
        'application/json': components['schemas']['PlanImportInput'];
      };
    };
    responses: {
      /** @description Default Response */
      201: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['PlanImportResult'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      409: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getPlanFile: {
    parameters: {
      query?: {
        program?: string;
        /** @description Routine ids separated by commas */
        routines?: string;
        folder?: string;
      };
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['PlanFile'];
        };
      };
      /** @description Default Response */
      400: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      401: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      403: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['ForbiddenProblem'];
        };
      };
      /** @description Default Response */
      404: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
      /** @description Default Response */
      429: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Problem'];
        };
      };
    };
  };
  getInstance: {
    parameters: {
      query?: never;
      header?: never;
      path?: never;
      cookie?: never;
    };
    requestBody?: never;
    responses: {
      /** @description Default Response */
      200: {
        headers: {
          [name: string]: unknown;
        };
        content: {
          'application/json': components['schemas']['Instance'];
        };
      };
    };
  };
}
