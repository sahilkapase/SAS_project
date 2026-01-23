class WelcomeController < ApplicationController
 skip_before_action :authenticate_user!, only: [:index]
  def index
    if current_user
       @organization = current_user.organization
       @projects = @organization.projects if @organization
    end
  end
end
