class Exercise < ApplicationRecord
  belongs_to :user, optional: true

  validates :name, uniqueness: { scope: :user_id }, length: { maximum: 100 }, presence: true
  validates :target_muscle, length: { maximum: 100 }, presence: true
end
