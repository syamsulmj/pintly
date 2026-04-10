class Visit < ApplicationRecord
  belongs_to :shortened_url, counter_cache: :clicks_count

  validates :ip_address, presence: true
end
