require "test_helper"

class WorkoutsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = create(:user)
    sign_in_as(@user)
    @workout = create(:workout, user: @user)
  end

  test "index shows only current user's workouts" do
    other_user = create(:user)
    foreign_workout = create(:workout, user: other_user, name: "Чужая тренировка")

    get workouts_path

    assert_response :success
    assert_select "[data-test-id='workout-name']", text: @workout.name
    assert_select "[data-test-id='workout-name']", text: foreign_workout.name, count: 0
  end

  test "show displays the workout" do
    get workout_path(@workout)

    assert_response :success
    assert_select "[data-test-id='workout-name']", text: @workout.name
    assert_select "[data-test-id='workout-date']", text: @workout.date.to_s
  end

  test "new renders the form" do
    get new_workout_path

    assert_response :success
    assert_select "[data-test-id='workout-create-form']"
  end

  test "create saves a valid workout" do
    post workouts_path, params: { workout: workout_params }

    workout = Workout.find_by(name: "Ноги")
    refute_nil workout
    assert_redirected_to workout_path(workout)
    assert_equal Date.current, workout.date
    assert_equal "Тренировка создана", flash[:notice]
  end

  test "create assigns the workout to the current user" do
    post workouts_path, params: { workout: workout_params }

    workout = Workout.find_by(name: "Ноги")
    refute_nil workout
    assert_equal @user.id, workout.user.id
  end

  test "create ignores a user_id passed in params" do
    other_user = create(:user)

    post workouts_path, params: { workout: workout_params.merge(user_id: other_user.id) }

    workout = Workout.find_by(name: "Ноги")
    refute_nil workout
    assert_equal @user.id, workout.user.id
  end

  test "create with a blank name renders the form with errors" do
    post workouts_path, params: { workout: workout_params(name: "") }

    assert_response :unprocessable_content
    assert_select "[data-test-id='workout-create-form']"
    assert_select "[data-test-id='workout-name-error']"
  end

  test "edit renders the form" do
    get edit_workout_path(@workout)

    assert_response :success
    assert_select "[data-test-id='workout-update-form']"
  end

  test "update saves changes" do
    patch workout_path(@workout), params: { workout: workout_params(name: "Спина") }

    assert_redirected_to workout_path(@workout)
    assert_equal "Спина", @workout.reload.name
    assert_equal "Тренировка обновлена", flash[:notice]
  end

  test "update with a blank name renders the form with errors" do
    original_name = @workout.name

    patch workout_path(@workout), params: { workout: workout_params(name: "") }

    assert_response :unprocessable_content
    assert_select "[data-test-id='workout-update-form']"
    assert_select "[data-test-id='workout-name-error']"
    assert_equal original_name, @workout.reload.name
  end

  test "destroy removes the workout" do
    delete workout_path(@workout)

    refute Workout.exists?(@workout.id)
    assert_redirected_to workouts_path
    assert_equal "Тренировка удалена", flash[:notice]
  end

  test "another user's workout cannot be viewed" do
    other_user = create(:user)
    foreign_workout = create(:workout, user: other_user)

    get workout_path(foreign_workout)
    assert_response :not_found

    get edit_workout_path(foreign_workout)
    assert_response :not_found
  end

  test "another user's workout cannot be changed or deleted" do
    other_user = create(:user)
    foreign_workout = create(:workout, user: other_user)

    patch workout_path(foreign_workout), params: { workout: workout_params(name: "Взлом") }

    assert_response :not_found
    refute_equal "Взлом", foreign_workout.reload.name

    delete workout_path(foreign_workout)

    assert_response :not_found
    assert Workout.exists?(foreign_workout.id)
  end

  test "new renders form with today's name and date pre-filled" do
    get new_workout_path

    assert_response :success
    assert_select "input[name='workout[name]'][value=?]", "Тренировка #{@user.workouts.count + 1}"
    assert_select "input[name='workout[date]'][value=?]", Date.current.to_s
  end

  test "new pre-fills first workout name for user with no workouts" do
    other_user = create(:user)
    sign_in_as(other_user)

    get new_workout_path
    assert_select "input[name='workout[name]'][value=?]", "Тренировка 1"
  end

  test "new increments default name after creating workouts" do
    other_user = create(:user)
    sign_in_as(other_user)

    post workouts_path, params: { workout: { name: "Тренировка 1", date: Date.current } }
    post workouts_path, params: { workout: { name: "Тренировка 2", date: Date.current } }

    get new_workout_path
    assert_select "input[name='workout[name]'][value=?]", "Тренировка 3"
  end

  test "index sorts workouts by date and creation time" do
    newest_workout = create(:workout, user: @user, name: "Вторая", date: Date.current, created_at: 10.minute.ago)
    oldest_workout = create(:workout, user: @user, name: "Третья", date: Date.current, created_at: 10.hour.ago)
    yesterday_workout = create(:workout, user: @user, name: "Вчерашняя", date: 1.day.ago)

    get workouts_path

    names = css_select("[data-test-id='workout-name']").map(&:text)
    assert_equal [  @workout.name, newest_workout.name, oldest_workout.name, yesterday_workout.name ], names
  end

  test "show renders exercises sorted by position" do
    first_exercise = create(:workout_exercise, workout: @workout, position: 3)
    second_exercise = create(:workout_exercise, workout: @workout, position: 1)
    third_exercise = create(:workout_exercise, workout: @workout, position: 2)

    get workout_path(@workout)

    order = css_select("ul > li > h4").map(&:text)
    assert_equal [ "1 - #{second_exercise.exercise.name}", "2 - #{third_exercise.exercise.name}",
      "3 - #{first_exercise.exercise.name}" ], order
  end

  test "show renders sets sorted by position" do
    exercise = create(:workout_exercise, workout: @workout)
    first_set = create(:exercise_set, workout_exercise: exercise, position: 3)
    second_set = create(:exercise_set, workout_exercise: exercise, position: 1)
    third_set = create(:exercise_set, workout_exercise: exercise, position: 2)

    get workout_path(@workout)

    order = css_select("ul > li > ul > li > strong").map(&:text)
    assert_equal [ "Подход: №#{second_set.position}:", "Подход: №#{third_set.position}:",
      "Подход: №#{first_set.position}:" ], order
  end

  def workout_params(overrides = {})
    {
      name: "Ноги", date: Date.current
    }.merge(overrides)
  end
end
