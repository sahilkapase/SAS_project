class ProjectInvitation < ApplicationRecord
  belongs_to :project
  belongs_to :sender, class_name: 'User'
  
  # Validations
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, presence: true, inclusion: { in: %w[contributor viewer maintainer] }
  validates :token, presence: true, uniqueness: true
  validates :status, presence: true, inclusion: { in: %w[pending accepted rejected expired cancelled] }
  validates :expires_at, presence: true
  validate :prevent_duplicate_active_invitations
  
  # Callbacks
  before_validation :generate_token, on: :create
  before_validation :set_expiration, on: :create
  after_create :send_invitation_email
  
  # Scopes
  scope :pending, -> { where(status: 'pending') }
  scope :accepted, -> { where(status: 'accepted') }
  scope :rejected, -> { where(status: 'rejected') }
  scope :expired, -> { where(status: 'expired') }
  scope :active, -> { where(status: 'pending').where('expires_at > ?', Time.current) }
  scope :past_expiry, -> { where(status: 'pending').where('expires_at <= ?', Time.current) }
  
  # Instance methods
  def expired?
    expires_at <= Time.current && status == 'pending'
  end
  
  def accept!(user)
    return false if expired?
    return false unless user.email == email
    
    transaction do
      # Create project member
      ProjectMember.create!(
        project: project,
        user: user,
        role: role
      )
      
      # Update invitation status
      update!(status: 'accepted')
    end
    
    true
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "Failed to accept invitation: #{e.message}"
    false
  end
  
  def reject!
    update(status: 'rejected')
  end
  
  def cancel!
    update(status: 'cancelled') if status == 'pending'
  end
  
  def resend!
    return false unless status == 'pending'
    
    # Update timestamp to track resends
    update(updated_at: Time.current)
    
    # Re-enqueue email job
    ProjectInvitationJob.perform_later(id)
    true
  end
  
  private
  
  def generate_token
    self.token ||= SecureRandom.urlsafe_base64(32)
  end
  
  def set_expiration
    expiry_days = ENV.fetch('INVITATION_EXPIRY_DAYS', 7).to_i
    self.expires_at ||= expiry_days.days.from_now
  end
  
  def prevent_duplicate_active_invitations
    existing = ProjectInvitation.where(
      project_id: project_id,
      email: email,
      status: 'pending'
    ).where.not(id: id).exists?
    
    if existing
      errors.add(:email, 'already has a pending invitation for this project')
    end
  end
  
  def send_invitation_email
    ProjectInvitationJob.perform_later(id)
  end
end
