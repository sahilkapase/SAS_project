class ArtifactJob < ApplicationJob
  queue_as :default

  def perform(artifact_id)
    artifact = Artifact.unscoped.find_by(id: artifact_id)
    return if artifact.nil?

    ActsAsTenant.with_tenant(artifact.organization) do
      artifact.update(status: 'processing')
      
      # Simulate intensive processing (e.g. virus scanning, image analysis, etc.)
      sleep 5 
      
      artifact.update(status: 'complete')
    end
  rescue StandardError => e
    artifact&.update(status: 'failed')
    Rails.logger.error "ArtifactJob failed: #{e.message}"
  end
end
