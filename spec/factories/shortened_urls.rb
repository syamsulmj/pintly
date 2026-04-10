FactoryBot.define do
  factory :shortened_url do
    user { nil }
    short_code { "MyString" }
    target_url { "https://example.com" }
    title { "MyString" }
    clicks_count { 1 }
  end
end
