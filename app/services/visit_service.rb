class VisitService
  Result = Struct.new(:success?, :visit, :errors, keyword_init: true)

  def initialize(short_code:, ip_addr:)
    @short_code = short_code
    @ip_addr = ip_addr
  end

  def call
    shortened_url = ShortenedUrl.find_by(short_code: @short_code)
    return failure([ "Short url not found or does not exist" ]) unless shortened_url

    visit = shortened_url.visits.build(ip_address: @ip_addr)

    if visit.save
      GeolocationWorker.perform_later(visit.id)
      Result.new(success?: true, visit: visit, errors: [])
    else
      failure([ "Unable to create visit data" ])
    end
  end

  private

  def failure(errors)
    Result.new(success?: false, visit: nil, errors: errors)
  end
end
