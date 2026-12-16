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

  def edit
    find_exercise
  end

  def update
    find_exercise

    if @exercise.update(exercise_params)
      redirect_to exercises_path, notice: "Упражнение обновлено"
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    find_exercise

    @exercise.destroy

    redirect_to exercises_path, notice: "Упражнение удалено"
  end

  private

  def exercise_params
    params.expect(exercise: [ :name, :target_muscle ])
  end

  def find_exercise
    @exercise = current_user.exercises.find(params[:id])
  end
end
