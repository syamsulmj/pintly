require "rails_helper"

RSpec.describe TitleFetcherWorker, type: :job do
  let(:user) { create(:user) }
  let(:shortened_url) { create(:shortened_url, user: user, target_url: "https://www.oyen.com", title: "") }

  it "fetches and updates the title for the newly created shortened URL" do
    title = "Oyen Gangster"
    stub_request(:get, shortened_url.target_url).to_return(status: 200, body: generate_html_with_title(title), headers: headers())

    TitleFetcherWorker.new.perform(shortened_url.id)

    reloaded_shortened_url = shortened_url.reload

    expect(reloaded_shortened_url.title).to eq(title)
  end

  it "does not update the title and logs a warning if fetching title from html content fails" do
    stub_request(:get, shortened_url.target_url).to_timeout

    expect(Rails.logger).to receive(:warn).with("Failed to fetch title for URL: #{shortened_url.target_url}")

    TitleFetcherWorker.new.perform(shortened_url.id)

    reloaded_shortened_url = shortened_url.reload

    expect(reloaded_shortened_url.title).to eq("")
  end

  it "does nothing if the shortened URL is deleted" do
    # simulate the case where the shortened URL is deleted before the job runs
    shortened_url.update(deleted_at: Time.current)

    expect { TitleFetcherWorker.perform_now(shortened_url.id) }.not_to raise_error
  end

  it "does nothing if the shortened URL does not exist" do
    non_existent_id = ShortenedUrl.maximum(:id).to_i + 1 # making sure that we don't have a clashed existing ID

    expect { TitleFetcherWorker.perform_now(non_existent_id) }.not_to raise_error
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
