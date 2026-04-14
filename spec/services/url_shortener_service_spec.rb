require "rails_helper"

RSpec.describe UrlShortenerService do
  let(:user) { create(:user) }

  describe "#call" do
    include ActiveJob::TestHelper

    context "with a valid URL" do
      it "creates a ShortenedUrl record" do
        service = UrlShortenerService.new(
          user: user,
          target_url: "https://oyen.com/somelongurlheretobeshortened",
        )

        expect { service.call }.to change(ShortenedUrl, :count).by(1)
      end

      it "returns a successful result with the shortened_url" do
        service = UrlShortenerService.new(
          user: user,
          target_url: "https://oyen.com/somelongurlheretobeshortened",
        )
        result = service.call

        expect(result.success?).to be true
        expect(result.shortened_url).to be_a(ShortenedUrl)
        expect(result.shortened_url.target_url).to eq("https://oyen.com/somelongurlheretobeshortened")
        expect(result.shortened_url.user).to eq(user)
        expect(result.shortened_url.title).to eq("")
      end

      it "should be able to generate multiple shortened URLs for the same target URL" do
        service = UrlShortenerService.new(
          user: user,
          target_url: "https://oyen.com/somelongurlheretobeshortened",
        )

        result1 = service.call
        result2 = service.call

        expect(result1.success?).to be true
        expect(result2.success?).to be true
        expect(result1.shortened_url.short_code).not_to eq(result2.shortened_url.short_code)
      end

      it "should update the title after the TitleFetcherWorker job is performed" do
        target_url = "https://www.oyen.com"
        service = UrlShortenerService.new(
          user: user,
          target_url: target_url,
        )

        title = "Oyen Gangster"
        stub_request(:get, target_url).to_return(status: 200, body: generate_html_with_title(title), headers: headers())

        # manually perform enqueued jobs to ensure the TitleFetcherWorker runs and updates the title
        perform_enqueued_jobs only: TitleFetcherWorker do
          result = service.call
          expect(result.success?).to be true

          reloaded_shortened_url = result.shortened_url.reload

          expect(reloaded_shortened_url.title).to eq(title)
        end
      end

      it "generates a 6-character short_code" do
        service = UrlShortenerService.new(user: user, target_url: "https://oyen.com/somelongurlheretobeshortened")
        result = service.call

        expect(result.shortened_url.short_code).to match(/\A[a-zA-Z0-9]{6}\z/)
      end

      it "enqueues a TitleFetcherWorker job" do
        service = UrlShortenerService.new(user: user, target_url: "https://oyen.com/somelongurlheretobeshortened")

        expect { service.call }.to have_enqueued_job(TitleFetcherWorker)
      end

      it "returns a failure result if saving the shortened URL fails" do
        service = UrlShortenerService.new(user: user, target_url: "https://oyen.com/somelongurlheretobeshortened")

        allow_any_instance_of(ShortenedUrl).to receive(:save).and_return(false)
        allow_any_instance_of(ShortenedUrl).to receive_message_chain(:errors, :full_messages).and_return([ "Some error" ])

        result = service.call

        expect(result.success?).to be false
        expect(result.shortened_url).to be_nil
        expect(result.errors).to eq([ "Some error" ])
      end
    end
  end

  describe "#generate_unique_short_code" do
    it "generates a unique short code" do
      service = UrlShortenerService.new(
        user: user,
        target_url: "https://oyen.com/somelongurlheretobeshortened",
      )
      existing_short_code = "abc123"
      create(:shortened_url, short_code: existing_short_code)

      allow(SecureRandom).to receive(:alphanumeric).and_return(existing_short_code, "unique1")

      short_code = service.generate_unique_short_code

      expect(short_code).to eq("unique1")
    end

    it "returns nil after max retries" do
      service = UrlShortenerService.new(
        user: user,
        target_url: "https://oyen.com/somelongurlheretobeshortened",
      )
      existing_short_code = "abc123"
      create(:shortened_url, short_code: existing_short_code)

      allow(SecureRandom).to receive(:alphanumeric).and_return(existing_short_code)

      short_code = service.generate_unique_short_code

      expect(short_code).to be_nil
    end
  end

  private

  def generate_html_with_title(title)
    "<html><head><title>#{title}</title></head><body></body></html>"
  end

  def headers
    {
      "Content-Type" => "text/html"
    }
  end
end
