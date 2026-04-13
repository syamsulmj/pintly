require "rails_helper"

RSpec.describe TitleFetcherService do
  describe "#call" do
    it "returns the webpage title" do
      url = "https://www.oyen.com"
      title = "Oyen Gangster"
      stub_request(:get, url).to_return(status: 200, body: generate_html_with_title(title), headers: headers())

      service = TitleFetcherService.new(target_url: url)
      result = service.call

      expect(result).to eq(title)
    end

    it "returns nil if title not found" do
      url = "https://www.oyen.com/notitle"
      stub_request(:get, url).to_return(status: 200, body: "<html><head></head><body></body></html>", headers: headers())
      service = TitleFetcherService.new(target_url: url)
      result = service.call

      expect(result).to eq(nil)
    end

    it "returns nil for malformed URLs" do
      url = "ht!tp://invalid-url"
      service = TitleFetcherService.new(target_url: url)
      result = service.call

      expect(result).to eq(nil)
    end

    it "returns nil for non-HTML content" do
      url = "https://www.oyen.com/image"
      stub_request(:get, url).to_return(status: 200, body: "Not an HTML content", headers: { "Content-Type" => "image/png" })
      service = TitleFetcherService.new(target_url: url)
      result = service.call

      expect(result).to eq(nil)
    end

    it "take the last title after multiple redirects" do
      url1 = "https://www.oyen.com/redirect1"
      url2 = "https://www.oyen.com/redirect2"
      final_url = "https://www.oyen.com/final"
      title = "Oyen Final Ark"

      stub_request(:get, url1).to_return(status: 302, headers: { "Location" => url2 })
      stub_request(:get, url2).to_return(status: 302, headers: { "Location" => final_url })
      stub_request(:get, final_url).to_return(status: 200, body: generate_html_with_title(title), headers: headers())

      service = TitleFetcherService.new(target_url: url1)
      result = service.call

      expect(result).to eq(title)
    end

    it "returns nil after exceeding max redirects" do
      url1 = "https://www.oyen.com/redirect1"
      url2 = "https://www.oyen.com/redirect2"
      url3 = "https://www.oyen.com/redirect3"
      url4 = "https://www.oyen.com/redirect4"
      url5 = "https://www.oyen.com/redirect5"
      url6 = "https://www.oyen.com/redirect6"
      unreachable_url = "https://www.oyen.com/should-never-reach"
      title = "Oyen Final Ark"

      stub_request(:get, url1).to_return(status: 302, headers: { "Location" => url2 })
      stub_request(:get, url2).to_return(status: 302, headers: { "Location" => url3 })
      stub_request(:get, url3).to_return(status: 302, headers: { "Location" => url4 })
      stub_request(:get, url4).to_return(status: 302, headers: { "Location" => url5 })
      stub_request(:get, url5).to_return(status: 302, headers: { "Location" => url6 })
      stub_request(:get, url6).to_return(status: 302, headers: { "Location" => unreachable_url })

      # unreachable_url would return a title, but we should never reach it
      stub_request(:get, unreachable_url).to_return(status: 200, body: generate_html_with_title(title), headers: headers())

      service = TitleFetcherService.new(target_url: url1)
      result = service.call

      expect(result).to eq(nil)
    end

    it "returns truncated title if title exceeds 100 characters" do
      url = "https://www.oyen.com/longtitle"
      long_title = "Oyen Gangster " * 10 # 150 characters
      stub_request(:get, url).to_return(status: 200, body: generate_html_with_title(long_title), headers: headers())

      service = TitleFetcherService.new(target_url: url)
      result = service.call

      expect(result.length).to eq(100)
      expect(result).to eq(long_title.truncate(100))
    end

    it "returns title without leading/trailing whitespace" do
      url = "https://www.oyen.com/spaces"
      title = "  Oyen Spaces  "
      stub_request(:get, url).to_return(status: 200, body: generate_html_with_title(title), headers: headers())

      service = TitleFetcherService.new(target_url: url)
      result = service.call

      expect(result).to eq("Oyen Spaces")
    end

    it "handles network timeouts gracefully" do
      url = "https://www.oyen.com/timeout"
      stub_request(:get, url).to_timeout

      service = TitleFetcherService.new(target_url: url)
      result = service.call

      expect(result).to eq(nil)
    end
  end

  private

  def generate_html_with_title(title)
    "<html><head><title>#{title}</title></head><body></body></html>"
  end

  def headers
    {
      "Content-Type" => "text/html",
    }
  end
end
