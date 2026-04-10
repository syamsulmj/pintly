FactoryBot.define do
  factory :visit do
    association :shortened_url
    ip_address { "127.0.0.1" }
    country { "Unknown" }
    city { "Unknown" }
  end
end
