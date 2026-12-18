class ExerciseSetsController < ApplicationController
  def create
    @workout_exercise = current_user.workout_exercises.find(params[:workout_exercise_id])

    @exercise_set = @workout_exercise.exercise_sets.build(create_exercise_set_params)
    @exercise_set.position = @workout_exercise.exercise_sets.maximum(:position).to_i + 1

    if @exercise_set.save
      redirect_to workout_path(@workout_exercise.workout), notice: "Подход добавлен"
    else
      @workout = @workout_exercise.workout

      @workout_exercise = WorkoutExercise.new(workout: @workout)

      load_show_workout_data

      render "workouts/show", status: :unprocessable_content
    end
  end

  def update
    exercise_set = find_exercise_set

    if exercise_set.update(update_exercise_set_params)
      redirect_to workout_path(exercise_set.workout_exercise.workout), notice: "Подход обновлен"
    else
      @workout = exercise_set.workout_exercise.workout

      @editing_exercise_set = exercise_set

      @workout_exercise = WorkoutExercise.new(workout: @workout)

      load_show_workout_data

      render "workouts/show", status: :unprocessable_content
    end
  end

  def destroy
    exercise_set = find_exercise_set

    exercise_set.destroy

    redirect_to workout_path(exercise_set.workout_exercise.workout), notice: "Подход удален"
  end

  private

  def create_exercise_set_params
    params.expect(exercise_set: [ :weight, :repetitions, :notes ])
  end

  def update_exercise_set_params
    params.expect(exercise_set: [ :weight, :repetitions, :position, :notes ])
  end

  def find_exercise_set
    current_user.exercise_sets.find(params[:id])
  end
end
