class ProjectInvitationsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_project, only: [:index, :new, :create, :destroy]
  before_action :set_invitation, only: [:destroy]
  before_action :authorize_project_admin!, only: [:new, :create, :destroy]
  before_action :set_invitation_by_token, only: [:show_accept, :accept, :reject]

  # GET /projects/:project_id/invitations
  def index
    @invitations = @project.project_invitations.order(created_at: :desc)
    @pending_invitations = @invitations.pending
    @accepted_invitations = @invitations.accepted
  end

  # GET /projects/:project_id/invitations/new
  def new
    @invitation = @project.project_invitations.new
  end

  # POST /projects/:project_id/invitations
  def create
    @invitation = @project.project_invitations.new(invitation_params)
    @invitation.sender = current_user
    
    # Check for duplicate active invitations
    if ProjectInvitation.exists?(
      project: @project,
      email: @invitation.email,
      status: 'pending'
    )
      redirect_to project_project_invitations_path(@project),
                  alert: "An active invitation already exists for #{@invitation.email}. You can resend it from the invitations list."
      return
    end
    
    # Check if user is already a member
    existing_user = User.find_by(email: @invitation.email)
    if existing_user && @project.members.include?(existing_user)
      redirect_to project_project_invitations_path(@project),
                  alert: "#{@invitation.email} is already a member of this project."
      return
    end

    if @invitation.save
      # Send invitation email in background
      ProjectInvitationJob.perform_later(@invitation.id)
      
      redirect_to project_project_invitations_path(@project),
                  notice: "Invitation sent successfully to #{@invitation.email}!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  # GET /invitations/:token/accept
  def show_accept
    if @invitation.expired?
      redirect_to root_path, alert: "This invitation has expired. Please request a new invitation."
      return
    end
    
    if @invitation.status != 'pending'
      redirect_to root_path, alert: "This invitation is no longer valid."
      return
    end
    
    # Show acceptance page with invitation details
  end

  # POST /invitations/:token/accept
  def accept
    if @invitation.email != current_user.email
      redirect_to root_path, alert: "This invitation was sent to #{@invitation.email}. Please log in with that email."
      return
    end
    
    if @invitation.expired?
      redirect_to root_path, alert: "This invitation has expired. Please request a new invitation."
      return
    end
    
    if @invitation.accept!(current_user)
      redirect_to @invitation.project,
                  notice: "Welcome! You've successfully joined #{@invitation.project.title} as a #{@invitation.role.titleize}."
    else
      redirect_to root_path, alert: "Unable to accept invitation. Please try again or contact the project owner."
    end
  end

  # POST /invitations/:token/reject
  def reject
    if @invitation.reject!
      redirect_to root_path, notice: "You've declined the invitation to #{@invitation.project.title}."
    else
      redirect_to root_path, alert: "Unable to reject invitation."
    end
  end

  # DELETE /projects/:project_id/invitations/:id
  def destroy
    if @invitation.cancel!
      redirect_to project_project_invitations_path(@project),
                  notice: "Invitation cancelled successfully."
    else
      redirect_to project_project_invitations_path(@project),
                  alert: "Unable to cancel invitation."
    end
  end

  private

  def set_project
    @project = Project.find(params[:project_id])
  rescue ActiveRecord::RecordNotFound
    redirect_to projects_path, alert: "Project not found."
  end

  def set_invitation
    @invitation = @project.project_invitations.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to project_project_invitations_path(@project), alert: "Invitation not found."
  end

  def set_invitation_by_token
    @invitation = ProjectInvitation.find_by(token: params[:token])
    
    unless @invitation
      redirect_to root_path, alert: "Invalid invitation link."
    end
  end

  def authorize_project_admin!
    unless @project.admin?(current_user)
      redirect_to root_path, alert: "Only project admins can manage invitations."
    end
  end

  def invitation_params
    params.require(:project_invitation).permit(:email, :role)
  end
end
