require "rails_helper"

RSpec.describe "Redirects", type: :request do
  let(:user) { create(:user) }

  describe "GET /:short_code" do
    it "redirects to the target URL" do
      create(:shortened_url, user: user, short_code: "oyen123", target_url: "https://oyen.com")

      get "/oyen123"

      expect(response).to have_http_status(:found)
      expect(response).to redirect_to("https://oyen.com")
    end

    it "creates visit record and increase clicks count counter" do
      shortened_url = create(:shortened_url, user: user, short_code: "oyen123", target_url: "https://oyen.com", clicks_count: 0)

      get "/oyen123"

      shortened_url = shortened_url.reload

      expect(shortened_url.clicks_count).to eq(1)
    end

    it "stored the visitor IP address in the visits data" do
      create(:shortened_url, user: user, short_code: "oyen123", target_url: "https://oyen.com")

      get "/oyen123"

      visit = Visit.last()
      expect(visit.ip_address).to be_present
    end

    it "enqueued Geolocation Worker" do
      create(:shortened_url, user: user, short_code: "oyen123", target_url: "https://oyen.com")

      expect { get "/oyen123" }.to have_enqueued_job(GeolocationWorker)
    end

    it "returns 404 for non-existent short code" do
      get "/nonexistentcode"

      expect(response).to have_http_status(:not_found)
    end
  end
end
