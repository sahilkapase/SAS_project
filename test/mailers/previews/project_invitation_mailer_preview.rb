# Preview all emails at http://localhost:3000/rails/mailers/project_invitation_mailer
class ProjectInvitationMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/project_invitation_mailer/invitation_email
  def invitation_email
    ProjectInvitationMailer.invitation_email
  end
end
