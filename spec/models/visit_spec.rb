require 'rails_helper'

RSpec.describe Visit, type: :model do
  let(:user) { create(:user) }
  let(:shortened_url) { create(:shortened_url, user: user) }

  describe "validations" do
    it "is valid with a shortened_url" do
      visit = Visit.new(shortened_url: shortened_url, ip_address: "8.8.8.8")
      expect(visit).to be_valid
    end

    it "is invalid without a shortened_url" do
      visit = Visit.new(shortened_url: nil, ip_address: "8.8.8.8")
      expect(visit).not_to be_valid
    end

    it "create visit with unknow country and city if not provided" do
      visit = Visit.create(shortened_url: shortened_url, ip_address: "8.8.8.8")
      expect(visit.country).to eq("Unknown")
      expect(visit.city).to eq("Unknown")
    end
  end

  describe "counter_cache" do
    it "increments clicks_count on shortened_url when visit is created" do
      expect {
        create(:visit, shortened_url: shortened_url)
      }.to change { shortened_url.reload.clicks_count }.by(1)
    end

    it "decrements clicks_count on shortened_url when visit is destroyed" do
      visit = create(:visit, shortened_url: shortened_url)
      expect {
        visit.destroy
      }.to change { shortened_url.reload.clicks_count }.by(-1)
    end
  end
end
