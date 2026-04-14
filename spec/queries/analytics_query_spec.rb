require "rails_helper"

RSpec.describe AnalyticsQuery do
  let(:user) { create(:user) }
  let(:shortened_url) { create(:shortened_url, user: user, clicks_count: 0) }
  let(:query) { AnalyticsQuery.new(shortened_url) }

  describe "#total_clicks" do
    it "returns the total number of clicks for the shortened URL" do
      create_list(:visit, 5, shortened_url: shortened_url)

      expect(query.total_clicks).to eq(5)
    end

    it "returns 0 if there are no clicks" do
      expect(query.total_clicks).to eq(0)
    end
  end

  describe "#clicks_by_country" do
    it "returns the number of clicks for each country" do
      create_list(:visit, 3, shortened_url: shortened_url, country: "US")
      create_list(:visit, 2, shortened_url: shortened_url, country: "CA")
      create_list(:visit, 1, shortened_url: shortened_url) # factory defaults country to "Unknown"

      expect(query.clicks_by_country).to eq("US" => 3, "CA" => 2, "Unknown" => 1)
    end

    it "returns an empty map if there are no visits" do
      expect(query.clicks_by_country).to eq({})
    end
  end

  describe "#map_data" do
    it "includes the ISO numeric code and display name from the countries gem" do
      create_list(:visit, 3, shortened_url: shortened_url, country: "US")

      entry = query.map_data.first
      expect(entry[:iso_numeric]).to eq("840")
      expect(entry[:country_name]).to eq("United States")
      expect(entry[:total_visits]).to eq(3)
    end

    it "groups cities under their country" do
      create(:visit, shortened_url: shortened_url, country: "US", city: "Austin")
      create_list(:visit, 2, shortened_url: shortened_url, country: "US", city: "NYC")

      us_entry = query.map_data.find { |c| c[:country_name] == "United States" }
      expect(us_entry[:total_visits]).to eq(3)
      expect(us_entry[:cities]).to contain_exactly(
        { city_name: "Austin", visits_count: 1 },
        { city_name: "NYC", visits_count: 2 }
      )
    end

    it "falls back to the country code when it is not a valid ISO code" do
      create(:visit, shortened_url: shortened_url, country: "ZZ")

      entry = query.map_data.first
      expect(entry[:iso_numeric]).to be_nil
      expect(entry[:country_name]).to eq("ZZ")
    end

    it "returns an empty array when there are no visits" do
      expect(query.map_data).to eq([])
    end
  end

  describe "#top_country" do
    it "returns the country code with the most visits" do
      create_list(:visit, 2, shortened_url: shortened_url, country: "US")
      create_list(:visit, 5, shortened_url: shortened_url, country: "MY")

      expect(query.top_country).to eq("MY")
    end

    it "returns nil when there are no visits" do
      expect(query.top_country).to be_nil
    end
  end

  describe "#unique_countries" do
    it "returns the count of distinct countries across all visits" do
      create_list(:visit, 3, shortened_url: shortened_url, country: "US")
      create_list(:visit, 2, shortened_url: shortened_url, country: "MY")
      create(:visit, shortened_url: shortened_url, country: "CA")

      expect(query.unique_countries).to eq(3)
    end

    it "returns 0 when there are no visits" do
      expect(query.unique_countries).to eq(0)
    end
  end

  describe "#last_visit_at" do
    it "returns the created_at of the most recent visit" do
      create(:visit, shortened_url: shortened_url, created_at: 2.days.ago)
      latest = create(:visit, shortened_url: shortened_url, created_at: 1.hour.ago)
      create(:visit, shortened_url: shortened_url, created_at: 3.days.ago)

      expect(query.last_visit_at).to be_within(1.second).of(latest.created_at)
    end

    it "returns nil when there are no visits" do
      expect(query.last_visit_at).to be_nil
    end
  end
end
