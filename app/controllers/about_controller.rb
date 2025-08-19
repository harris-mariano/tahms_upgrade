class AboutController < ApplicationController
  skip_before_filter :authenticate_user!

  def show
    if valid_page?
      render template: "about/#{params[:page]}"
    else
      redirect_to about_version_path(page: :version)
    end
  end

  private
  def valid_page?
    File.exist?(Pathname.new(Rails.root + "app/views/about/#{params[:page]}.html.haml"))
  end
end