class InvitationMailer < ApplicationMailer
  def invitation_email(invitation)
    @invitation = invitation
    @organization = @invitation.organization
    @sender = @invitation.sender
    
    # Generate acceptance URL with token
    @accept_url = show_accept_org_invitation_url(token: @invitation.token)
    
    mail(
      to: @invitation.email,
      subject: "#{@sender.email} invited you to join #{@organization.name}"
    )
  end
end
