class ShortenedUrlsController < ApplicationController
  def new
  end

  def create
    result = UrlShortenerService.new(user: current_user, target_url: params[:target_url]).call

    if result.success?
      redirect_to root_path, notice: "Short URL created successfully"
    else
      @shortened_urls = current_user.shortened_urls.order(created_at: :desc)
      flash.now[:alert] = result.errors.to_sentence
      render :index, status: :unprocessable_content
    end
  end
end
