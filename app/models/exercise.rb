class Exercise < ApplicationRecord
  belongs_to :user, optional: true

  normalizes :name, with: ->(n) { n.strip.capitalize }
  validates :name, uniqueness: { scope: :user_id }, length: { maximum: 100 }, presence: true
  validates :target_muscle, length: { maximum: 100 }, presence: true

  validate :name_not_taken_by_global

  private

  def name_not_taken_by_global
    return unless Exercise.where(user_id: nil, name: name).where.not(id: id).exists?

    errors.add(:name, :taken)
  end
end
