class ProjectsController < ApplicationController
  before_action :set_project, only: %i[ show ]

  def index
    # Show projects owned by user or where user is a member
    # Using OR query to avoid acts_as_tenant scoping issues with joins
    @projects = Project.left_joins(:project_members)
                      .where('projects.owner_id = ? OR project_members.user_id = ?', 
                             current_user.id, current_user.id)
                      .distinct
  end

  def new
    unless current_user.can_create_project?
      redirect_to root_path, alert: "You have reached your project limit (#{current_user.max_projects}) for the #{current_user.plan.capitalize} Plan. Upgrade to Amaze to create unlimited projects!"
      return
    end
    
    @project = Project.new
  end

  def create
    unless current_user.can_create_project?
      redirect_to root_path, alert: "You have reached your project limit for the #{current_user.plan.capitalize} Plan. Upgrade to create more projects!"
      return
    end

    @project = Project.new(project_params)
    @project.owner = current_user

    if @project.save
      # Create initial project member record for the owner
      ProjectMember.create!(
        project: @project,
        user: current_user,
        role: 'owner'
      )
      
      redirect_to @project, notice: "Project was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
  end

  private
    def set_project
      @project = Project.find(params[:id])
    end

    def project_params
      params.require(:project).permit(:title, :details, :expected_completion_date)
    end
end
