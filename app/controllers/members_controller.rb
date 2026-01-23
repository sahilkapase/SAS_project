class MembersController < ApplicationController
  before_action :authorize_admin!, only: [:new, :create]

  def new
    @member = User.new
  end

  def create
    email = params[:user][:email]
    
    if User.exists?(email: email)
        # Create Invitation
        Invitation.create(email: email, organization: current_user.organization, sender: current_user)
        redirect_to root_path, notice: "Invitation sent to #{email}."
        return
    end
    
    @member = User.new(email: email)
    @member.password = "password123"
    @member.password_confirmation = "password123"
    @member.organization = current_user.organization
    @member.plan = current_user.plan
    
    if @member.save
        redirect_to root_path, notice: "User #{email} invited successfully! Temporary password: password123"
    else
        render :new
    end
  end

  private

  def authorize_admin!
    unless current_user.admin?
        redirect_to root_path, alert: "Only admins can invite members."
    end
  end
end
