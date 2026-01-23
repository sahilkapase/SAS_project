class Invitation < ApplicationRecord
  belongs_to :organization
  belongs_to :sender, class_name: 'User'
  
  before_create :set_token
  before_create :set_default_status
  after_create :send_invitation_email
  
  scope :pending, -> { where(status: 'pending') }

  private
  
  def set_token
    self.token = SecureRandom.hex(10)
  end
  
  def set_default_status
    self.status ||= 'pending'
  end
  
  def send_invitation_email
    InvitationJob.perform_later(id)
  end
end
