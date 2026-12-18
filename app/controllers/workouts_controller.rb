class WorkoutsController < ApplicationController
  def index
    @workouts = current_user.workouts.order(date: :desc, created_at: :desc)
  end

  def new
    @workout = current_user.workouts.new(
      name: "Тренировка #{current_user.workouts.count + 1}", date: Date.current
    )
  end

  def create
    @workout = current_user.workouts.build(workout_params)

    if @workout.save
      redirect_to workout_path(@workout), notice: "Тренировка создана"
    else
      render :new, status: :unprocessable_content
    end
  end

  def show
    find_workout

    @workout_exercise = WorkoutExercise.new(workout: @workout)

    load_show_workout_data

    load_editing_exercise

    load_editing_set
  end

  def edit
    find_workout
  end

  def update
    find_workout

    if @workout.update(workout_params)
      redirect_to workout_path(@workout), notice: "Тренировка обновлена"
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    find_workout

    @workout.destroy

    redirect_to workouts_path, notice: "Тренировка удалена"
  end

  private

  def load_editing_set
    @editing_exercise_set = current_user.exercise_sets.find_by(id: params[:edit_exercise_set_id])
  end

  def load_editing_exercise
    @editing_workout_exercise = current_user.workout_exercises.find_by(id: params[:edit_exercise_id])
  end

  def find_workout
    @workout = current_user.workouts.find(params[:id])
  end

  def workout_params
    params.expect(workout: [ :date, :name ])
  end
end
