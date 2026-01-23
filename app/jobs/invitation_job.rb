class InvitationJob < ApplicationJob
  queue_as :default

  def perform(invitation_id)
    invitation = Invitation.find_by(id: invitation_id)
    return if invitation.nil?
    return unless invitation.status == 'pending'

    # Set tenant context for organization-scoped operations
    ActsAsTenant.with_tenant(invitation.organization) do
      # Send invitation email
      InvitationMailer.invitation_email(invitation).deliver_now
      
      Rails.logger.info "Sent organization invitation email to #{invitation.email} for organization #{invitation.organization.name}"
    end
  rescue StandardError => e
    Rails.logger.error "InvitationJob failed for invitation #{invitation_id}: #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    
    # Optionally mark invitation as failed
    invitation&.update(status: 'failed_to_send') rescue nil
  end
end
