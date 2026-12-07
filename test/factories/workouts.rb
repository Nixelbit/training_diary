FactoryBot.define do
  factory :workout do
    user
    sequence(:name) { |n| "Тренировка #{n}" }
    date { Date.current }
  end
end
