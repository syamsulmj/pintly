class ShortenedUrl < ApplicationRecord
  belongs_to :user
  has_many :visits

  validates_uniqueness_of :short_code, conditions: -> { where(deleted_at: nil) }
  validates :short_code, presence: true, length: { maximum: 15 }
  validates :target_url, presence: true, length: { maximum: 2048 }
  validate :target_url_must_be_http

  default_scope { where(deleted_at: nil) }

  private

  def target_url_must_be_http
    return if target_url.blank?

    uri = URI.parse(target_url)
    unless uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)
      errors.add(:target_url, "must be an HTTP or HTTPS URL")
    end
  rescue URI::InvalidURIError
    errors.add(:target_url, "is not a valid URL")
  end
end
