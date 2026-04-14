class UrlShortenerService
  MAX_RETRIES = 5

  Result = Struct.new(:success?, :shortened_url, :errors, keyword_init: true)

  def initialize(user:, target_url:)
    @user = user
    @target_url = target_url
  end

  def call
    short_code = generate_unique_short_code

    return failure([ "Failed to generate a unique short code" ]) unless short_code

    shortened_url = @user.shortened_urls.build(
      title: "",
      target_url: @target_url,
      short_code: short_code,
    )

    if shortened_url.save
      TitleFetcherWorker.perform_later(shortened_url.id)
      Result.new(success?: true, shortened_url: shortened_url, errors: [])
    else
      failure(shortened_url.errors.full_messages)
    end
  end

  def generate_unique_short_code
    MAX_RETRIES.times do
      short_code = SecureRandom.alphanumeric(6)

      unless ShortenedUrl.exists?(short_code: short_code)
        return short_code
      end
    end

    nil
  end

  private

  def failure(errors)
    Result.new(success?: false, shortened_url: nil, errors: errors)
  end
end
