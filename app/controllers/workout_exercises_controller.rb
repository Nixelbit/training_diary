class WorkoutExercisesController < ApplicationController
  def create
    @workout = current_user.workouts.find(params[:workout_id])

    @workout_exercise = WorkoutExercise.new(create_workout_exercise_params.merge(workout: @workout))
    @workout_exercise.position = @workout.workout_exercises.maximum(:position).to_i + 1

    if @workout_exercise.save
      redirect_to workout_path(@workout), notice: "Упражнение добавлено"
    else
      load_show_workout_data

      render "workouts/show", status: :unprocessable_content
    end
  end

  def update
    workout_exercise = current_user.workout_exercises.find(params[:id])

    if workout_exercise.update(update_workout_exercise_params)
      redirect_to workout_path(workout_exercise.workout), notice: "Упражнение обновлено"
    else
      @workout = workout_exercise.workout

      @editing_workout_exercise = workout_exercise

      @workout_exercise = WorkoutExercise.new(workout: @workout)

      load_show_workout_data

      render "workouts/show", status: :unprocessable_content
    end
  end

  def destroy
    workout_exercise = current_user.workout_exercises.find(params[:id])

    workout_exercise.destroy

    redirect_to workout_path(workout_exercise.workout), notice: "Упражнение удалено"
  end

  private

  def create_workout_exercise_params
    params.require(:workout_exercise).permit(:exercise_id)
  end

  def update_workout_exercise_params
    params.require(:workout_exercise).permit(:exercise_id, :position)
  end
end
