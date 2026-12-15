class AddUserToExercises < ActiveRecord::Migration[8.1]
  def change
    add_reference(:exercises, :user, null: true, foreign_key: true)
  end
end
