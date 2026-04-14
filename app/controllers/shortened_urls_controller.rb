class ShortenedUrlsController < ApplicationController
  layout "dashboard"

  def show
    @shortened_url = current_user.shortened_urls.find(params[:id])
    @analytics = AnalyticsQuery.new(@shortened_url)
    @map_data = @analytics.map_data
    @pagy, @paginated_visits = pagy(@shortened_url.visits.order(created_at: :desc), limit: 10)
  end

  def new
    @shortened_url = current_user.shortened_urls.build
  end

  def create
    target_url = shortened_url_params[:target_url]
    result = UrlShortenerService.new(user: current_user, target_url: target_url).call

    if result.success?
      redirect_to root_path, notice: "Short URL created successfully"
    else
      @shortened_url = current_user.shortened_urls.build(target_url: target_url)
      flash.now[:alert] = result.errors.to_sentence
      render :new, status: :unprocessable_content
    end
  end

  def edit
    @shortened_url = current_user.shortened_urls.find(params[:id])
  end

  def update
    @shortened_url = current_user.shortened_urls.find(params[:id])
    if @shortened_url.update(shortened_url_params)
      redirect_to @shortened_url, notice: "Short URL updated successfully"
    else
      flash.now[:alert] = @shortened_url.errors.full_messages.to_sentence
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    shortened_url = current_user.shortened_urls.find(params[:id])
    shortened_url.update(deleted_at: Time.current)
    redirect_to root_path, notice: "Short URL deleted"
  end

  private

  def shortened_url_params
    params.require(:shortened_url).permit(:target_url, :title)
  end
end
