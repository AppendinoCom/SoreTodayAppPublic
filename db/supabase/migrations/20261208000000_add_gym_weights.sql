-- The weights a gym has, in kilograms: fixed dumbbells and kettlebells, bars and plates, the weight
-- stack of its machines. One JSON document the app writes whole (api/src/model/gym-weights.ts);
-- null when the lifter has not said. `equipment` stays as it is: its ids now come from a detailed
-- catalogue, and the coarse ids of older apps stay valid.
alter table app.gyms
  add column weights jsonb check (weights is null or jsonb_typeof(weights) = 'object');
