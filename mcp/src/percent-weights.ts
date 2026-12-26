/** What planned percentages of one exercise come to, as the API tells it. */
export interface ApiPercentLoads {
  exercise_id: string;
  max_of: string;
  one_rep_max_kg: number | null;
  loads: { percent: string; from_kg: number; to_kg: number }[];
}

/** `{ "75%": "87.5", "70-80%": "80-92.5" }`; a null maximum says there is no weight to tell yet. */
export function percentWeights(loads: readonly ApiPercentLoads[] | undefined) {
  if (loads === undefined || loads.length === 0) return {};
  return {
    percent_weights: loads.map((each) => ({
      exercise_id: each.exercise_id,
      ...(each.max_of !== each.exercise_id && { max_of: each.max_of }),
      one_rep_max_kg: each.one_rep_max_kg,
      ...(each.loads.length > 0 && {
        kg: Object.fromEntries(
          each.loads.map(({ percent, from_kg, to_kg }) => [
            `${percent}%`,
            from_kg === to_kg ? `${from_kg}` : `${from_kg}-${to_kg}`,
          ]),
        ),
      }),
    })),
  };
}
