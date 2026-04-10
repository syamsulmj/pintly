FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "oyen#{n}@cats.com" }
    sequence(:name) { |n| "Mister Oyen #{n}" }
    password { "oyen123" }
    password_confirmation { "oyen123" }
  end
end
