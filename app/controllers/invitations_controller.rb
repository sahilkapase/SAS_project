class InvitationsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:show_accept, :accept_token]
  
  def index
    @invitations = Invitation.where(email: current_user.email, status: 'pending')
  end

  def accept
    @invitation = Invitation.find(params[:id])
    
    if @invitation.email == current_user.email
      current_user.update(organization: @invitation.organization)
      @invitation.update(status: 'accepted')
      redirect_to root_path, notice: "You have joined #{@invitation.organization.name}!"
    else
      redirect_to root_path, alert: "Not authorized."
    end
  end
  
  # Token-based acceptance for email invitations
  def show_accept
    @invitation = Invitation.find_by(token: params[:token])
    
    if @invitation.nil?
      redirect_to root_path, alert: "Invalid invitation link."
      return
    end
    
    if @invitation.status != 'pending'
      redirect_to root_path, alert: "This invitation has already been #{@invitation.status}."
      return
    end
    
    # If user is logged in and email doesn't match, show error
    if user_signed_in? && current_user.email != @invitation.email
      redirect_to root_path, alert: "This invitation was sent to #{@invitation.email}. Please sign in with that email address."
      return
    end
    
    # If user is not logged in, redirect to sign in with a message
    unless user_signed_in?
      session[:pending_invitation_token] = @invitation.token
      redirect_to new_user_session_path, notice: "Please sign in or create an account with #{@invitation.email} to accept this invitation."
      return
    end
  end
  
  def accept_token
    @invitation = Invitation.find_by(token: params[:token])
    
    if @invitation.nil?
      redirect_to root_path, alert: "Invalid invitation link."
      return
    end
    
    if @invitation.status != 'pending'
      redirect_to root_path, alert: "This invitation has already been #{@invitation.status}."
      return
    end
    
    if current_user.email != @invitation.email
      redirect_to root_path, alert: "Not authorized."
      return
    end
    
    current_user.update(organization: @invitation.organization)
    @invitation.update(status: 'accepted')
    session.delete(:pending_invitation_token)
    redirect_to root_path, notice: "Welcome to #{@invitation.organization.name}!"
  end
end
