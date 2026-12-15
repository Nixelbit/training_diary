class ExercisesController < ApplicationController
  def index
    @exercises = current_user.exercises.order(:name)
  end

  def new
    @exercise = current_user.exercises.new
  end

  def create
    @exercise = current_user.exercises.build(exercise_params)

    if @exercise.save
      redirect_to exercises_path, notice: "Упражнение создано"
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def exercise_params
    params.expect(exercise: [ :name, :target_muscle ])
  end
end
