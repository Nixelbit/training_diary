require "test_helper"

class WorkoutExerciseTest < ActiveSupport::TestCase
  test "is valid with factory defaults" do
    assert build(:workout_exercise).valid?
  end

  test "is invalid without workout" do
    workout_exercise = build(:workout_exercise, workout: nil)

    refute workout_exercise.valid?
    assert workout_exercise.errors.of_kind?(:workout, :blank)
  end

  test "is invalid without exercise" do
    workout_exercise = build(:workout_exercise, exercise: nil)

    refute workout_exercise.valid?
    assert workout_exercise.errors.of_kind?(:exercise, :blank)
  end

  test "is invalid without position" do
    workout_exercise = build(:workout_exercise, position: nil)

    refute workout_exercise.valid?
    assert workout_exercise.errors.of_kind?(:position, :not_a_number)
  end

  test "is valid with upper boundary position" do
    assert build(:workout_exercise, position: 9_999).valid?
  end

  test "is invalid with position above upper boundary" do
    workout_exercise = build(:workout_exercise, position: 10_000)

    refute workout_exercise.valid?
    assert workout_exercise.errors.of_kind?(:position, :less_than)
  end

  test "is invalid with non-integer position" do
    workout_exercise = build(:workout_exercise, position: 1.5)

    refute workout_exercise.valid?
    assert workout_exercise.errors.of_kind?(:position, :not_an_integer)
  end

  test "is invalid with zero or negative position" do
    [ 0, -1 ].each do |value|
      workout_exercise = build(:workout_exercise, position: value)

      refute workout_exercise.valid?
      assert workout_exercise.errors.of_kind?(:position, :greater_than)
    end
  end

  test "is invalid with duplicate position in same workout" do
    workout = create(:workout)
    create(:workout_exercise, workout: workout, position: 1)
    duplicate = build(:workout_exercise, workout: workout, position: 1)

    refute duplicate.valid?
    assert duplicate.errors.of_kind?(:position, :taken)
  end

  test "allows same position in different workouts" do
    create(:workout_exercise, workout: create(:workout), position: 1)
    other = build(:workout_exercise, workout: create(:workout), position: 1)

    assert other.valid?
  end

  test "destroys associated exercise_sets" do
    workout_exercise = create(:workout_exercise)
    exercise_set = create(:exercise_set, workout_exercise: workout_exercise)

    assert_difference("ExerciseSet.count", -1) { workout_exercise.destroy }
    refute ExerciseSet.exists?(exercise_set.id)
  end

  test "exercise_sets are sorted by position by default" do
    workout_exercise = create(:workout_exercise)
    create(:exercise_set, workout_exercise: workout_exercise, position: 3)
    create(:exercise_set, workout_exercise: workout_exercise, position: 1)
    create(:exercise_set, workout_exercise: workout_exercise, position: 2)

    assert_equal [ 1, 2, 3 ], workout_exercise.exercise_sets.pluck(:position)
  end

  test "returns previous workout exercise with its sets for the most recent previous workout" do
    exercise = create(:exercise)
    user = create(:user)

    old_workout = create(:workout, user: user, date: 1.week.ago)
    old_workout_exercise = create(:workout_exercise, workout: old_workout, exercise: exercise, position: 1)
    first_old_set = create(:exercise_set, workout_exercise: old_workout_exercise, position: 1, repetitions: 6)
    second_old_set = create(:exercise_set, workout_exercise: old_workout_exercise, position: 2, repetitions: 5)

    current_workout = create(:workout, user: user, date: Date.current)
    create(:workout_exercise, workout: current_workout, exercise: exercise, position: 1)

    result = WorkoutExercise.previous_workout_exercises_by_exercise(current_workout)

    assert_equal [ first_old_set.id, second_old_set.id ], result[exercise.id].exercise_sets.map(&:id)
  end

  test "does not include workout exercises from future workouts" do
    exercise = create(:exercise)
    user = create(:user)

    future_workout = create(:workout, user: user, date: 1.week.from_now)
    future_workout_exercise = create(:workout_exercise, workout: future_workout, exercise: exercise, position: 1)
    create(:exercise_set, workout_exercise: future_workout_exercise, position: 1, repetitions: 6)
    create(:exercise_set, workout_exercise: future_workout_exercise, position: 2, repetitions: 5)

    current_workout = create(:workout, user: user, date: Date.current)
    create(:workout_exercise, workout: current_workout, exercise: exercise, position: 1)

    result = WorkoutExercise.previous_workout_exercises_by_exercise(current_workout)

    refute result.key?(exercise.id)
  end

  test "does not include sets from another user's workouts" do
    exercise = create(:exercise)
    user = create(:user)
    other_user = create(:user)

    other_workout = create(:workout, user: other_user, date: 1.week.ago)
    other_workout_exercise = create(:workout_exercise, workout: other_workout, exercise: exercise, position: 1)
    create(:exercise_set, workout_exercise: other_workout_exercise, position: 1, repetitions: 6)
    create(:exercise_set, workout_exercise: other_workout_exercise, position: 2, repetitions: 5)

    current_workout = create(:workout, user: user, date: Date.current)
    create(:workout_exercise, workout: current_workout, exercise: exercise, position: 1)

    result = WorkoutExercise.previous_workout_exercises_by_exercise(current_workout)

    refute result.key?(exercise.id)
  end

  test "picks the earlier workout when two workouts share the same date" do
    exercise = create(:exercise)
    user = create(:user)

    earlier_workout = create(:workout, user: user, date: Date.current)
    earlier_workout_exercise = create(:workout_exercise, workout: earlier_workout, exercise: exercise, position: 1)
    first_earlier_set = create(:exercise_set, workout_exercise: earlier_workout_exercise, position: 1, repetitions: 6)
    second_earlier_set = create(:exercise_set, workout_exercise: earlier_workout_exercise, position: 2, repetitions: 5)

    later_workout = create(:workout, user: user, date: Date.current)
    create(:workout_exercise, workout: later_workout, exercise: exercise, position: 1)

    result = WorkoutExercise.previous_workout_exercises_by_exercise(later_workout)

    assert_equal [ first_earlier_set.id, second_earlier_set.id ], result[exercise.id].exercise_sets.map(&:id)
  end

  test "returns empty hash when workout has no exercises" do
    user = create(:user)
    workout = create(:workout, user: user)

    result = WorkoutExercise.previous_workout_exercises_by_exercise(workout)

    assert_empty result
  end
end
