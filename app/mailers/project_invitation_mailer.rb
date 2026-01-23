class ProjectInvitationMailer < ApplicationMailer
  def invitation_email(project_invitation)
    @invitation = project_invitation
    @project = @invitation.project
    @sender = @invitation.sender
    @role = @invitation.role.titleize
    @expires_at = @invitation.expires_at.strftime('%B %d, %Y at %I:%M %p')
    
    # Generate acceptance URL with token
    @accept_url = show_accept_project_invitation_url(token: @invitation.token)
    
    mail(
      to: @invitation.email,
      subject: "#{@sender.email} invited you to collaborate on #{@project.title}"
    )
  end
end

