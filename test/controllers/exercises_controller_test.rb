require "test_helper"

class ExercisesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = create(:user)
    sign_in_as(@user)
    @exercise = create(:exercise, user: @user)
  end

  test "index shows only current user's exercises" do
    other_user = create(:user)
    create(:exercise, user: other_user, name: "Чужое упражнение")
    create(:exercise, user: nil, name: "Глобальное упражнение")

    get exercises_path

    assert_response :success
    names = css_select("[data-test-id='exercise-name']").map(&:text)
    assert_equal [ @exercise.name ], names
  end

  test "new renders the form" do
    get new_exercise_path

    assert_response :success
    assert_select "[data-test-id='exercise-create-form']"
  end

  test "create exercise and redirect to exercises index" do
    assert_difference("Exercise.count", 1) do
      post exercises_path, params: { exercise: { name: "Новое", target_muscle: "Спина" } }
    end

    assert_redirected_to exercises_path

    exercise = @user.exercises.order(:id).last
    assert_equal @user, exercise.user
    assert_equal "Новое", exercise.name
    assert_equal "Спина", exercise.target_muscle
    assert_equal "Упражнение создано", flash[:notice]
  end

  test "create with invalid params re-renders the form" do
    assert_no_difference("Exercise.count") do
      post exercises_path, params: { exercise: { name: "", target_muscle: "" } }
    end

    assert_response :unprocessable_content
    assert_select "[data-test-id='exercise-create-form']"
    assert_select "[data-test-id='exercise-name-error']"
  end

  test "create with duplicate name re-renders form with errors" do
    assert_no_difference("Exercise.count") do
      post exercises_path, params: { exercise: { name: @exercise.name, target_muscle: "Грудь" } }
    end

    assert_response :unprocessable_content
    assert_select "[data-test-id='exercise-name-error']"
  end

  test "create with name taken by global exercise re-renders form with errors" do
    create(:exercise, user: nil, name: "Глобальное упражнение")

    assert_no_difference("Exercise.count") do
      post exercises_path, params: { exercise: { name: "Глобальное упражнение", target_muscle: "Грудь" } }
    end

    assert_response :unprocessable_content
    assert_select "[data-test-id='exercise-name-error']"
  end

  test "update with duplicate name re-renders form with errors" do
    other_exercise = create(:exercise, user: @user, name: "Другое упражнение")

    patch exercise_path(@exercise), params: { exercise: { name: other_exercise.name } }

    assert_response :unprocessable_content
    assert_select "[data-test-id='exercise-name-error']"
  end

  test "update with name taken by global exercise re-renders form with errors" do
    create(:exercise, user: nil, name: "Глобальное упражнение")

    patch exercise_path(@exercise), params: { exercise: { name: "Глобальное упражнение" } }

    assert_response :unprocessable_content
    refute_equal "Глобальное упражнение", @exercise.reload.name
    assert_select "[data-test-id='exercise-name-error']"
  end

  test "create ignores user_id passed in params" do
    other_user = create(:user)

    post exercises_path, params: { exercise: { name: "Хак", target_muscle: "Спина", user_id: other_user.id } }

    created = Exercise.find_by(name: "Хак")
    refute_nil created
    assert_equal @user, created.user
    refute_equal other_user, created.user
  end

  test "edit renders the form" do
    get edit_exercise_path(@exercise)

    assert_response :success
    assert_select "[data-test-id='exercise-update-form']"
  end

  test "update saves changes and redirects to exercises" do
    patch exercise_path(@exercise), params: { exercise: { name: "Обновленное упражнение" } }

    assert_redirected_to exercises_path
    assert_equal "Обновленное упражнение", @exercise.reload.name
    assert_equal "Упражнение обновлено", flash[:notice]
  end

  test "update with invalid params re-renders the form" do
    original_name = @exercise.name

    patch exercise_path(@exercise), params: { exercise: { name: nil } }

    assert_response :unprocessable_content
    assert_equal original_name, @exercise.reload.name
    assert_select "[data-test-id='exercise-update-form']"
    assert_select "[data-test-id='exercise-form-errors']"
  end

  test "destroy removes the exercise" do
    assert_difference("Exercise.count", -1) do
      delete exercise_path(@exercise)
    end

    assert_redirected_to exercises_path
    assert_equal "Упражнение удалено", flash[:notice]
  end

  test "another user's exercise cannot be viewed in edit" do
    other_user = create(:user)
    foreign_exercise = create(:exercise, user: other_user)

    get edit_exercise_path(foreign_exercise)

    assert_response :not_found
  end

  test "global exercise cannot be edited" do
    global_exercise = create(:exercise, user: nil)

    get edit_exercise_path(global_exercise)

    assert_response :not_found
  end

  test "another user's exercise cannot be changed" do
    other_user = create(:user)
    foreign_exercise = create(:exercise, user: other_user)

    patch exercise_path(foreign_exercise), params: { exercise: { name: "Хак" } }

    assert_response :not_found
    refute_equal "Хак", foreign_exercise.reload.name
  end

  test "another user's exercise cannot be deleted" do
    other_user = create(:user)
    foreign_exercise = create(:exercise, user: other_user)

    delete exercise_path(foreign_exercise)

    assert_response :not_found
    assert Exercise.exists?(foreign_exercise.id)
  end
end
