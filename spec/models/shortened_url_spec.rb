require 'rails_helper'

RSpec.describe ShortenedUrl, type: :model do
  let(:user) { create(:user) }
  describe 'validations' do
    it "is valid with all required attributes" do
      url = ShortenedUrl.new(user: user, short_code: "abc123", target_url: "https://example.com")
      expect(url).to be_valid
    end

    it "is invalid without short_code" do
      url = ShortenedUrl.new(user: user, short_code: nil, target_url: "https://example.com")
      expect(url).not_to be_valid
    end

    it "is invalid without target_url" do
      url = ShortenedUrl.new(user: user, short_code: "abc123", target_url: nil)
      expect(url).not_to be_valid
    end

    it "is invalid with duplicate short_code" do
      create(:shortened_url, short_code: "abc123", user: user)
      duplicate = ShortenedUrl.new(user: user, short_code: "abc123", target_url: "https://other.com")
      expect(duplicate).not_to be_valid
    end

    it "is valid if duplicate short_code is soft-deleted" do
      # create soft deleted shortened URL
      create(:shortened_url, short_code: "abc123", user: user, deleted_at: Time.current)

      duplicate = ShortenedUrl.new(user: user, short_code: "abc123", target_url: "https://other.com")
      expect(duplicate).to be_valid
    end

    it "is invalid with short_code longer than 15 characters" do
      url = ShortenedUrl.new(user: user, short_code: "a" * 16, target_url: "https://example.com")
      expect(url).not_to be_valid
    end

    it "is invalid with non-http(s) target_url" do
      url = ShortenedUrl.new(user: user, short_code: "abc123", target_url: "javascript:alert(1)")
      expect(url).not_to be_valid
    end

    it "is invalid with ftp target_url" do
      url = ShortenedUrl.new(user: user, short_code: "abc123", target_url: "ftp://files.example.com")
      expect(url).not_to be_valid
    end

    it "is valid with http target_url" do
      url = ShortenedUrl.new(user: user, short_code: "abc123", target_url: "http://example.com")
      expect(url).to be_valid
    end

    it "is valid with https target_url" do
      url = ShortenedUrl.new(user: user, short_code: "abc123", target_url: "https://example.com")
      expect(url).to be_valid
    end

    it "is invalid with target_url longer than 2048 characters" do
      long_url = "https://example.com/" + "a" * 2030
      url = ShortenedUrl.new(user: user, short_code: "abc123", target_url: long_url)
      expect(url).not_to be_valid
    end

    it "allows multiple short_codes for the same target_url" do
      create(:shortened_url, short_code: "abc123", target_url: "https://example.com", user: user)
      another = ShortenedUrl.new(user: user, short_code: "xyz789", target_url: "https://example.com")
      expect(another).to be_valid
    end
  end

  describe "associations" do
    it "belongs to a user" do
      url = ShortenedUrl.new(short_code: "abc123", target_url: "https://example.com")
      expect(url).not_to be_valid
      expect(url.errors[:user]).to include("must exist")
    end
  end
end
