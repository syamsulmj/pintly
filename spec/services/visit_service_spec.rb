require "rails_helper"

RSpec.describe VisitService do
  let(:user) { create(:user) }
  let(:shortened_url) { create(:shortened_url, user: user) }

  describe "#call" do
    context "with a valid short code and IP" do
      it "creates a visit record for the shortened URL" do
        service = VisitService.new(short_code: shortened_url.short_code, ip_addr: "8.8.8.8")

        expect { service.call }.to change(shortened_url.visits, :count).by(1)
      end

      it "returns a successful result with the visit" do
        result = VisitService.new(short_code: shortened_url.short_code, ip_addr: "8.8.8.8").call

        expect(result.success?).to be true
        expect(result.visit).to be_a(Visit)
        expect(result.visit.ip_address.to_s).to eq("8.8.8.8")
        expect(result.errors).to eq([])
      end

      it "enqueues a GeolocationWorker to resolve the IP" do
        service = VisitService.new(short_code: shortened_url.short_code, ip_addr: "8.8.8.8")

        expect { service.call }.to have_enqueued_job(GeolocationWorker)
      end
    end

    context "with a short code that does not exist" do
      it "does not create a visit" do
        service = VisitService.new(short_code: "nonexistent", ip_addr: "8.8.8.8")

        expect { service.call }.not_to change(Visit, :count)
      end

      it "returns a failure result" do
        result = VisitService.new(short_code: "nonexistent", ip_addr: "8.8.8.8").call

        expect(result.success?).to be false
        expect(result.visit).to be_nil
        expect(result.errors).to include("Short url not found or does not exist")
      end
    end

    context "with a blank IP address" do
      it "does not create a visit" do
        service = VisitService.new(short_code: shortened_url.short_code, ip_addr: "")

        expect { service.call }.not_to change(Visit, :count)
      end

      it "returns a failure result" do
        result = VisitService.new(short_code: shortened_url.short_code, ip_addr: "").call

        expect(result.success?).to be false
        expect(result.errors).to include("Unable to create visit data")
      end
    end
  end
end
