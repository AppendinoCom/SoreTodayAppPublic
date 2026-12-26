/// The Epley estimate of the heaviest single from a set of [reps] at
/// [weight]: `weight * (1 + reps / 30)`.
double epleyOneRepMax(num weight, int reps) => weight * (1 + reps / 30);

/// The weight the Epley estimate gives for [reps] at a known one-rep max.
double epleyWeightFor(num oneRepMax, int reps) => oneRepMax / (1 + reps / 30);

/// The weight at which the effort of `reps` at [weight] would have been
/// exactly [targetReps]: more than [weight] when the lifter did more reps
/// than the target.
double epleyProjection(num weight, int reps, int targetReps) =>
    epleyWeightFor(epleyOneRepMax(weight, reps), targetReps);
