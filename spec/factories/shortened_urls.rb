FactoryBot.define do
  factory :shortened_url do
    association :user
    short_code { "a23fsqe" }
    target_url { "https://oyen.com/clickhereandgetfreeoyen" }
    title { "oyenmen" }
    clicks_count { 1 }
  end
end
