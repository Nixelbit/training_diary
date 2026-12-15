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

  test "create ignores user_id passed in params" do
    other_user = create(:user)

    post exercises_path, params: { exercise: { name: "Хак", target_muscle: "Спина", user_id: other_user.id } }

    created = Exercise.find_by(name: "Хак")
    refute_nil created
    assert_equal @user, created.user
    refute_equal other_user, created.user
  end
end
