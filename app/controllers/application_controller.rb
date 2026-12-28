class ApplicationController < ActionController::Base
  include Authentication
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :current_user

  private

  def current_user
    Current.user
  end

  def load_show_workout_data
    @workout_exercises = @workout.workout_exercises.includes(:exercise, :exercise_sets)

    @exercises = Exercise.where(user_id: [ nil, current_user.id ]).order(:name)

    @previous_workout_exercises = WorkoutExercise.previous_workout_exercises_by_exercise(@workout)
  end
end
