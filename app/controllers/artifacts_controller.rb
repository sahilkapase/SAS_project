class ArtifactsController < ApplicationController
  before_action :set_project

  def create
    @artifact = @project.artifacts.build(artifact_params)
    
    if @artifact.save
      ArtifactJob.perform_later(@artifact.id)
      redirect_to @project, notice: 'Artifact uploaded and processing started.'
    else
      redirect_to @project, alert: 'Upload failed.'
    end
  end

  def destroy
    @artifact = @project.artifacts.find(params[:id])
    @artifact.destroy
    redirect_to @project, notice: 'Artifact removed.'
  end

  private
    def set_project
      @project = Project.find(params[:project_id])
    end

    def artifact_params
      params.require(:artifact).permit(:name, :upload)
    end
end
