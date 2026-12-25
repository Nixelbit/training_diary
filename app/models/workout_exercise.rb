class WorkoutExercise < ApplicationRecord
  belongs_to :workout
  belongs_to :exercise
  has_many :exercise_sets, -> { order(position: :asc) }, dependent: :destroy

  validates :position,
    numericality: { only_integer: true, greater_than: 0, less_than: 10_000 },
    uniqueness: { scope: :workout_id }

  def self.previous_sets_by_exercise(workout)
    exercise_ids = workout.workout_exercises.map(&:exercise_id)
    return {} if exercise_ids.empty?

    rows = WorkoutExercise
      .joins(:workout)
      .where(exercise_id: exercise_ids, workouts: { user_id: workout.user_id })
      .where("workouts.date < ? OR (workouts.date = ? AND workouts.id < ?)",
        workout.date, workout.date, workout.id)
      .order("workouts.date DESC, workouts.id DESC, workout_exercises.id DESC")
      .pluck("workout_exercises.id, workout_exercises.exercise_id")

    last_ids_by_exercise = rows.each_with_object({}) do |(we_id, ex_id), acc|
      acc[ex_id] ||= we_id
    end

    sets_by_we_id = ExerciseSet
      .where(workout_exercise_id: last_ids_by_exercise.values)
      .order(:position)
      .group_by(&:workout_exercise_id)

    last_ids_by_exercise.transform_values { |we_id| sets_by_we_id[we_id] || [] }
  end
end
