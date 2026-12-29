require "test_helper"

class WorkoutExercisesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = create(:user)
    sign_in_as(@user)
    @workout = create(:workout, user: @user)
    @exercise = create(:exercise)
    @workout_exercise = create(:workout_exercise, workout: @workout)
  end

  test "renders the workout_exercises form" do
    get workout_path(@workout)

    assert_response :success
    assert_select "[data-test-id='workout-exercise-create-form']"
  end

  test "create workout_exercise and redirects to workout" do
    position = @workout.workout_exercises.maximum(:position).to_i + 1

    assert_difference("WorkoutExercise.count", 1) do
      post workout_workout_exercises_path(@workout), params: {
        workout_exercise: { exercise_id: @exercise.id, position: position }
      }
    end

    assert_redirected_to workout_path(@workout)

    workout_exercise = WorkoutExercise.order(:id).last
    assert_equal @workout, workout_exercise.workout
    assert_equal @exercise, workout_exercise.exercise
    assert_equal "Упражнение добавлено в тренировку", flash[:notice]
  end

  test "create with invalid params and re-renders the form" do
    assert_no_difference("WorkoutExercise.count") do
      post workout_workout_exercises_path(@workout), params: {
        workout_exercise: { exercise_id: "", position: "" }
      }
    end

    assert_response :unprocessable_content
    assert_select "[data-test-id='workout-exercise-create-form']"
  end

  test "update saves changes and redirects to workout" do
    new_exercise = create(:exercise)

    patch workout_exercise_path(@workout_exercise), params: {
      workout_exercise: { exercise_id: new_exercise.id }
    }

    assert_redirected_to workout_path(@workout)
    assert_equal new_exercise, @workout_exercise.reload.exercise
    assert_equal "Упражнение в тренировке обновлено", flash[:notice]
  end

  test "update with invalid params re-renders the form" do
    original_position = @workout_exercise.position

    patch workout_exercise_path(@workout_exercise), params: {
      workout_exercise: { position: 0 }
    }

    assert_response :unprocessable_content
    assert_equal original_position, @workout_exercise.reload.position
    assert_select "[data-test-id='workout-exercise-update-form']"
    assert_select "[data-test-id='workout-exercise-create-form']"
  end

  test "destroy removes the workout_exercise" do
    assert_difference("WorkoutExercise.count", -1) do
      delete workout_exercise_path(@workout_exercise)
    end

    assert_redirected_to workout_path(@workout)
    assert_equal "Упражнение удалено из тренировки", flash[:notice]
  end

  test "another user's workout exercise cannot be created" do
    other_user = create(:user)
    foreign_workout = create(:workout, user: other_user)

    assert_no_difference("WorkoutExercise.count") do
      post workout_workout_exercises_path(foreign_workout), params: {
        workout_exercise: { exercise_id: @exercise.id, position: 1 }
      }
    end

    assert_response :not_found
  end

  test "another user's workout exercise cannot be changed" do
    other_user = create(:user)
    foreign_workout = create(:workout, user: other_user)
    foreign_workout_exercise = create(:workout_exercise, workout: foreign_workout)

    patch workout_exercise_path(foreign_workout_exercise), params: {
      workout_exercise: { position: 666 }
    }

    assert_response :not_found
    refute_equal 666, foreign_workout_exercise.reload.position
  end

  test "another user's workout exercise cannot be deleted" do
    other_user = create(:user)
    foreign_workout = create(:workout, user: other_user)
    foreign_workout_exercise = create(:workout_exercise, workout: foreign_workout)

    delete workout_exercise_path(foreign_workout_exercise)

    assert_response :not_found
    assert WorkoutExercise.exists?(foreign_workout_exercise.id)
  end

  test "create ignores workout_id passed in params" do
    other_user = create(:user)
    foreign_workout = create(:workout, user: other_user)

    post workout_workout_exercises_path(@workout), params: {
      workout_exercise: { exercise_id: @exercise.id, position: 1, workout_id: foreign_workout.id }
    }

    created = @workout.workout_exercises.order(:id).last
    assert_equal @workout, created.workout
    refute_equal foreign_workout, created.workout
  end

  test "create auto-increments position for new exercises" do
    fresh_workout = create(:workout, user: @user)

    post workout_workout_exercises_path(fresh_workout), params: {
      workout_exercise: { exercise_id: @exercise.id }
    }
    assert_equal 1, fresh_workout.workout_exercises.maximum(:position)

    post workout_workout_exercises_path(fresh_workout), params: {
      workout_exercise: { exercise_id: @exercise.id }
    }
    assert_equal 2, fresh_workout.workout_exercises.maximum(:position)
  end

  test "create ignores position passed in params" do
    fresh_workout = create(:workout, user: @user)

    post workout_workout_exercises_path(fresh_workout), params: {
      workout_exercise: { exercise_id: @exercise.id, position: 99 }
    }
    assert_equal 1, fresh_workout.workout_exercises.maximum(:position)
  end

  test "show displays previous workout results for exercise with history" do
    old_workout = create(:workout, user: @user, date: 1.week.ago)
    old_workout_exercise = create(:workout_exercise, workout: old_workout, exercise: @exercise, position: 1)
    create(:exercise_set, workout_exercise: old_workout_exercise, position: 1,  weight: 50, repetitions: 6)
    create(:exercise_set, workout_exercise: old_workout_exercise, position: 2,  weight: 50, repetitions: 5)

    create(:workout_exercise, workout: @workout, exercise: @exercise)

    get workout_path(@workout)

    assert_select "[data-test-id='previous-workout-summary']",
      text: /Прошлый раз \(#{old_workout.date.strftime("%d.%m.%y")}\): 50 кг × 6/
    assert_select "[data-test-id='previous-sets-more']", text: "+ ещё 1"
    assert_select "[data-test-id='previous-sets'] li", text: "50 кг × 5"
  end

  test "show does not display previous results for exercise without history" do
    create(:workout_exercise, workout: @workout, exercise: @exercise)

    get workout_path(@workout)

    assert_select "[data-test-id='previous-sets']", count: 0
  end

  test "show displays previous results without weight when set has no weight" do
    old_workout = create(:workout, user: @user, date: 1.week.ago)
    old_workout_exercise = create(:workout_exercise, workout: old_workout, exercise: @exercise, position: 1)
    create(:exercise_set, workout_exercise: old_workout_exercise, position: 1,  weight: nil, repetitions: 6)
    create(:exercise_set, workout_exercise: old_workout_exercise, position: 2,  weight: nil, repetitions: 5)

    create(:workout_exercise, workout: @workout, exercise: @exercise)

    get workout_path(@workout)

    assert_select "[data-test-id='previous-workout-summary']",
      text: /Прошлый раз \(#{old_workout.date.strftime("%d.%m.%y")}\): 6/
    assert_select "[data-test-id='previous-sets-more']", text: "+ ещё 1"
    assert_select "[data-test-id='previous-sets'] li", text: "5"
  end

  test "show does not render details toggle for a single previous set" do
    old_workout = create(:workout, user: @user, date: 1.week.ago)
    old_workout_exercise = create(:workout_exercise, workout: old_workout, exercise: @exercise, position: 1)
    create(:exercise_set, workout_exercise: old_workout_exercise, position: 1,  weight: 50, repetitions: 6)

    create(:workout_exercise, workout: @workout, exercise: @exercise)

    get workout_path(@workout)

    assert_select "[data-test-id='previous-workout-summary']",
      text: /Прошлый раз \(#{old_workout.date.strftime("%d.%m.%y")}\): 50 кг × 6/
    assert_select "[data-test-id='previous-sets-more']", count: 0
  end

  test "show collapses all previous sets beyond the first" do
    old_workout = create(:workout, user: @user, date: 1.week.ago)
    old_workout_exercise = create(:workout_exercise, workout: old_workout, exercise: @exercise, position: 1)
    create(:exercise_set, workout_exercise: old_workout_exercise, position: 1, weight: 50, repetitions: 6)
    create(:exercise_set, workout_exercise: old_workout_exercise, position: 2, weight: 50, repetitions: 5)
    create(:exercise_set, workout_exercise: old_workout_exercise, position: 3, weight: 50, repetitions: 4)

    create(:workout_exercise, workout: @workout, exercise: @exercise)

    get workout_path(@workout)

    assert_select "[data-test-id='previous-workout-summary']",
      text: /Прошлый раз \(#{old_workout.date.strftime("%d.%m.%y")}\): 50 кг × 6/
    assert_select "[data-test-id='previous-sets-more']", text: "+ ещё 2"

    collapsed = css_select("[data-test-id='previous-sets'] details li").map(&:text)
    assert_equal [ "50 кг × 5", "50 кг × 4" ], collapsed
  end
end
