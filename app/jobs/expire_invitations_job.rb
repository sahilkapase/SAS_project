class ExpireInvitationsJob < ApplicationJob
  queue_as :low

  def perform
    # Find all pending invitations that are past their expiration date
    expired_invitations = ProjectInvitation.past_expiry
    
    count = 0
    expired_invitations.find_each do |invitation|
      ActsAsTenant.with_tenant(invitation.project.organization) do
        if invitation.update(status: 'expired')
          count += 1
          Rails.logger.info "Expired invitation #{invitation.id} for #{invitation.email}"
        end
      end
    end
    
    Rails.logger.info "Expired #{count} project invitations"
    count
  rescue StandardError => e
    Rails.logger.error "ExpireInvitationsJob failed: #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    0
  end
end
