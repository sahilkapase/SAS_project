class Project < ApplicationRecord
  acts_as_tenant :organization
  belongs_to :organization
  belongs_to :owner, class_name: 'User', optional: true
  has_many :artifacts, dependent: :destroy
  has_many :project_members, dependent: :destroy
  has_many :members, through: :project_members, source: :user
  has_many :project_invitations, dependent: :destroy
  
  validates :title, presence: true
  validate :validate_user_project_limit, on: :create
  
  # Authorization helpers
  def accessible_by?(user)
    return false unless user
    owner == user || members.include?(user)
  end
  
  def admin?(user)
    return false unless user
    return true if owner == user
    project_members.find_by(user: user)&.is_admin? || false
  end
  
  def member_role(user)
    return 'owner' if owner == user
    project_members.find_by(user: user)&.role
  end
  
  private
  
  def validate_user_project_limit
    return unless owner
    
    unless owner.can_create_project?
      errors.add(:base, "You have reached your project limit (#{owner.max_projects}) for the #{owner.plan.capitalize} Plan. Please upgrade to create more projects.")
    end
  end
end
