class HomeController < ApplicationController
  def index
    @shortened_urls = current_user.shortened_urls.order(created_at: :desc)
  end
end
