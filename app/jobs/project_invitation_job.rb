class ProjectInvitationJob < ApplicationJob
  queue_as :default

  def perform(project_invitation_id)
    invitation = ProjectInvitation.find_by(id: project_invitation_id)
    return if invitation.nil?
    return unless invitation.status == 'pending'

    # Set tenant context for organization-scoped operations
    ActsAsTenant.with_tenant(invitation.project.organization) do
      # Send invitation email
      ProjectInvitationMailer.invitation_email(invitation).deliver_now
      
      Rails.logger.info "Sent project invitation email to #{invitation.email} for project #{invitation.project.title}"
    end
  rescue StandardError => e
    Rails.logger.error "ProjectInvitationJob failed for invitation #{project_invitation_id}: #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    
    # Optionally mark invitation as failed
    invitation&.update(status: 'failed_to_send') rescue nil
  end
end

