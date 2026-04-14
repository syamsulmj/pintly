class RedirectsController < ApplicationController
  skip_before_action :require_login, only: [ :show ]

  def show
    shortened_url = ShortenedUrl.find_by!(short_code: params[:short_code])

    VisitService.new(short_code: shortened_url.short_code, ip_addr: request.remote_ip).call

    redirect_to shortened_url.target_url, status: :found, allow_other_host: true
  end
end
