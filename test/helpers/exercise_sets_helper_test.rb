require "test_helper"

class ExerciseSetsHelperTest < ActionView::TestCase
  test "formats weight without trailing .0" do
    set = build(:exercise_set, weight: 50.0, repetitions: 10)

    assert_equal "50 кг × 10", format_set(set)
  end

  test "formats decimal weight" do
    set = build(:exercise_set, weight: 52.5, repetitions: 10)

    assert_equal "52.5 кг × 10", format_set(set)
  end

  test "formats reps only when weight is nil" do
    set = build(:exercise_set, weight: nil, repetitions: 10)

    assert_equal "10", format_set(set)
  end
end
