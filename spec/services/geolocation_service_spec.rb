require "rails_helper"

RSpec.describe GeolocationService do
  describe "#call" do
    it "returns nil for private ip addresses" do
      service = GeolocationService.new("127.0.0.1")
      expect(service.call).to be_nil

      service = GeolocationService.new("10.0.0.1")
      expect(service.call).to be_nil

      service = GeolocationService.new("172.16.0.1")
      expect(service.call).to be_nil

      service = GeolocationService.new("192.168.0.1")
      expect(service.call).to be_nil

      service = GeolocationService.new("::1")
      expect(service.call).to be_nil
    end

    it "returns country and city for a valid IP address" do
      ip_address = "115.164.0.1"

      stub_request(:get, "http://ipinfo.io/#{ip_address}/geo").to_return(
        status: 200,
        body: {
          ip: ip_address,
          hostname: "1.0.digi.net.my",
          city: "Petaling Jaya",
          region: "Selangor",
          country: "MY",
          loc: "3.1073,101.6067",
          org: "AS4818 DiGi Telecommunications Sdn. Bhd.",
          timezone: "Asia/Kuala_Lumpur",
          postal: "46547",
        }.to_json,
      )

      service = GeolocationService.new(ip_address)
      result = service.call

      expect(result[:country]).to eq("MY")
      expect(result[:city]).to eq("Petaling Jaya")
      expect(result[:latitude]).to eq(3.1073)
      expect(result[:longitude]).to eq(101.6067)
    end

    it "returns nil if the geocoding service raises an error" do
      ip_address = "115.164.0.1"

      stub_request(:get, "http://ipinfo.io/#{ip_address}/geo").to_return(
        status: 500,
        body: "Internal Server Error",
      )

      service = GeolocationService.new(ip_address)
      result = service.call

      expect(result).to be_nil
    end

    it "returns nil if geocoder service returns empty results (no country & city included)" do
      ip_address = "123.123.123.123"

      stub_request(:get, "http://ipinfo.io/#{ip_address}/geo").to_return(
        status: 200,
        body: {
          ip: "123.123.123.123",
        }.to_json,
      )

      service = GeolocationService.new(ip_address)
      result = service.call

      expect(result).to be_nil
    end
  end
end
