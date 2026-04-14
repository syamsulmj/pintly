module ShortenedUrlsHelper
  def display_title(shortened_url)
    shortened_url.title.presence || "Untitled"
  end

  def short_url(shortened_url)
    "#{request.base_url}/#{shortened_url.short_code}"
  end
end
