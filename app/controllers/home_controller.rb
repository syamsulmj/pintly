class HomeController < ApplicationController
  layout "dashboard"

  def index
    @shortened_urls = current_user.shortened_urls.order(created_at: :desc)
  end
end
