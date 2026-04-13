require "rails_helper"

RSpec.describe GeolocationWorker do
  describe "#perform" do
    it "updates the visit record with geolocation data" do
      visit = create(:visit, ip_address: "115.164.0.1")
      geolocation_data = {
        country: "MY",
        city: "Petaling Jaya",
        latitude: 3.1073,
        longitude: 101.6067,
      }

      stub_request(:get, "http://ipinfo.io/#{visit.ip_address}/geo").to_return(
        status: 200,
        body: {
          ip: visit.ip_address,
          hostname: "1.0.digi.net.my",
          city: geolocation_data[:city],
          region: "Selangor",
          country: geolocation_data[:country],
          loc: "#{geolocation_data[:latitude]},#{geolocation_data[:longitude]}",
          org: "AS4818 DiGi Telecommunications Sdn. Bhd.",
          timezone: "Asia/Kuala_Lumpur",
          postal: "46547",
        }.to_json,
      )

      GeolocationWorker.new.perform(visit.id)

      visit = visit.reload
      expect(visit.country).to eq(geolocation_data[:country])
      expect(visit.city).to eq(geolocation_data[:city])
      expect(visit.latitude).to eq(geolocation_data[:latitude])
      expect(visit.longitude).to eq(geolocation_data[:longitude])
    end

    it "does not update the visit record if geolocation data cannot be retrieved" do
      visit = create(:visit, ip_address: "123.123.123.123")

      stub_request(:get, "http://ipinfo.io/#{visit.ip_address}/geo").to_return(
        status: 500,
        body: "Internal Server Error",
      )

      GeolocationWorker.new.perform(visit.id)

      visit = visit.reload
      expect(visit.country).to eq("Unknown")
      expect(visit.city).to eq("Unknown")
      expect(visit.latitude).to be_nil
      expect(visit.longitude).to be_nil
    end

    it "does nothing if the visit record does not exist" do
      non_existent_visit = Visit.maximum(:id).to_i + 1 # make sure we always took the non-existent ID

      expect { GeolocationWorker.new.perform(non_existent_visit) }.not_to raise_error
    end
  end
end
