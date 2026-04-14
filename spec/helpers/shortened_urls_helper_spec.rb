require "rails_helper"

RSpec.describe ShortenedUrlsHelper, type: :helper do
  let(:user) { create(:user) }

  describe "#display_title" do
    it "returns the title when present" do
      url = create(:shortened_url, user: user, title: "My Page")

      expect(helper.display_title(url)).to eq("My Page")
    end

    it "returns 'Untitled' when title is blank" do
      url = create(:shortened_url, user: user, title: "")

      expect(helper.display_title(url)).to eq("Untitled")
    end

    it "returns 'Untitled' when title is whitespace only" do
      url = create(:shortened_url, user: user, title: "   ")

      expect(helper.display_title(url)).to eq("Untitled")
    end
  end

  describe "#short_url" do
    it "builds the full short URL from request base URL" do
      url = create(:shortened_url, user: user, short_code: "abc123")

      # Helper specs provide a mock request via controller
      allow(helper.request).to receive(:base_url).and_return("https://pintly.com")

      expect(helper.short_url(url)).to eq("https://pintly.com/abc123")
    end
  end
end
