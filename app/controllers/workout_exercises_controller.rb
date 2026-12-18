class WorkoutExercisesController < ApplicationController
  def create
    @workout = current_user.workouts.find(params[:workout_id])

    @workout_exercise = WorkoutExercise.new(create_workout_exercise_params.merge(workout: @workout))
    @workout_exercise.position = @workout.workout_exercises.maximum(:position).to_i + 1

    if @workout_exercise.save
      redirect_to workout_path(@workout), notice: "Упражнение добавлено в тренировку"
    else
      load_show_workout_data

      render "workouts/show", status: :unprocessable_content
    end
  end

  def update
    workout_exercise = find_workout_exercise

    if workout_exercise.update(update_workout_exercise_params)
      redirect_to workout_path(workout_exercise.workout), notice: "Упражнение в тренировке обновлено"
    else
      @workout = workout_exercise.workout

      @editing_workout_exercise = workout_exercise

      @workout_exercise = WorkoutExercise.new(workout: @workout)

      load_show_workout_data

      render "workouts/show", status: :unprocessable_content
    end
  end

  def destroy
    workout_exercise = find_workout_exercise

    workout_exercise.destroy

    redirect_to workout_path(workout_exercise.workout), notice: "Упражнение удалено из тренировки"
  end

  private

  def create_workout_exercise_params
    params.expect(workout_exercise: [ :exercise_id ])
  end

  def update_workout_exercise_params
    params.expect(workout_exercise: [ :exercise_id, :position ])
  end

  def find_workout_exercise
    current_user.workout_exercises.find(params[:id])
  end
end
