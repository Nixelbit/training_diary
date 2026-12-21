require "test_helper"

class ExerciseTest < ActiveSupport::TestCase
  test "is valid with factory defaults" do
    assert build(:exercise).valid?
  end

  test "is invalid without a name" do
    exercise = build(:exercise, name: nil)

    refute exercise.valid?
    assert exercise.errors.of_kind?(:name, :blank)
  end

  test "is valid with name at maximum length" do
    assert build(:exercise, name: "a" * 100).valid?
  end

  test "is invalid with name over maximum length" do
    exercise = build(:exercise, name: "a" * 101)

    refute exercise.valid?
    assert exercise.errors.of_kind?(:name, :too_long)
  end

  test "is invalid without a target_muscle" do
    exercise = build(:exercise, target_muscle: nil)

    refute exercise.valid?
    assert exercise.errors.of_kind?(:target_muscle, :blank)
  end

  test "is valid with target_muscle at maximum length" do
    assert build(:exercise, target_muscle: "a" * 100).valid?
  end

  test "is invalid with target_muscle over maximum length" do
    exercise = build(:exercise, target_muscle: "a" * 101)

    refute exercise.valid?
    assert exercise.errors.of_kind?(:target_muscle, :too_long)
  end

  test "is invalid with duplicate name in same user" do
    user = create(:user)
    create(:exercise, user: user, name: "Упражнение")
    duplicate = build(:exercise, user: user, name: "Упражнение")

    refute duplicate.valid?
    assert duplicate.errors.of_kind?(:name, :taken)
  end

  test "allows same name in different user when no global exercise with that name exists" do
    create(:exercise, user: create(:user), name: "Упражнение")
    other = build(:exercise, user: create(:user), name: "Упражнение")

    assert other.valid?
  end

  test "is invalid with name taken by global exercise" do
    user = create(:user)
    create(:exercise, user: nil, name: "Упражнение")
    duplicate = build(:exercise, user: user, name: "Упражнение")

    refute duplicate.valid?
    assert duplicate.errors.of_kind?(:name, :taken)
  end

  test "normalizes name by stripping and capitalizing" do
    exercise = build(:exercise, name: " УпраЖнениЕ ")

    assert_equal "Упражнение", exercise.name
  end

  test "is invalid with differently cased name taken by global" do
    user = create(:user)
    create(:exercise, user: nil, name: "Упражнение")
    duplicate = build(:exercise, user: user, name: " УпраЖнениЕ ")

    refute duplicate.valid?
    assert duplicate.errors.of_kind?(:name, :taken)
  end
end
