class TitleFetcherService
  MAX_REDIRECTS = 5
  TIMEOUT = 5

  def initialize(target_url:)
    @target_url = target_url
  end

  def call
    fetch_title(@target_url, redirect_remainining: MAX_REDIRECTS)
  rescue Net::OpenTimeout,
         Net::ReadTimeout,
         SocketError,
         Errno::ECONNREFUSED
  end

  private

  def fetch_title(url, redirect_remainining:)
    uri = URI.parse(url)
    response = get_targetted_webpage_content(uri)

    case response
    when Net::HTTPRedirection
      # prevent infinite redirects
      if redirect_remainining == 0
        nil
      else
        new_url = response["location"]
        fetch_title(new_url, redirect_remainining: redirect_remainining - 1)
      end
    when Net::HTTPSuccess
      extract_webpage_title(response)
    else
      nil
    end
  rescue URI::InvalidURIError
    nil
  end

  def get_targetted_webpage_content(uri)
    http = Net::HTTP.new(uri.host, uri.port)

    # Check if url is https/http and set use_ssl accordingly
    http.use_ssl = (uri.scheme == "https")
    http.open_timeout = TIMEOUT
    http.read_timeout = TIMEOUT

    request = Net::HTTP::Get.new(uri.request_uri)
    http.request(request)
  end

  def extract_webpage_title(response)
    content_type = response["content-type"]&.downcase || ""
    return nil unless content_type.include?("text/html")

    title = Nokogiri::HTML(response.body).at_css("title")&.text&.strip
    return nil if title.nil? || title.empty?

    title.truncate(100)
  end
end
