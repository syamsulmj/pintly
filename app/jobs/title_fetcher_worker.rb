class TitleFetcherWorker < ApplicationJob
  queue_as :title_fetcher

  def perform(shortened_url_id)
    shortened_url = ShortenedUrl.find_by(id: shortened_url_id, deleted_at: nil)
    return unless shortened_url

    fetched_title = TitleFetcherService.new(target_url: shortened_url.target_url).call

    if fetched_title
      shortened_url.update(title: fetched_title)
    else
      # If the title is nil, then it means fetching failed, so we should not update the title
      Rails.logger.warn "Failed to fetch title for URL: #{shortened_url.target_url}"
    end
  end
end
