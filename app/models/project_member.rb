class ProjectMember < ApplicationRecord
  belongs_to :project
  belongs_to :user
  
  # Validations
  validates :user_id, uniqueness: { scope: :project_id, message: 'is already a member of this project' }
  validates :role, presence: true, inclusion: { in: %w[owner maintainer contributor viewer] }
  
  # Scopes
  scope :owners, -> { where(role: 'owner') }
  scope :maintainers, -> { where(role: 'maintainer') }
  scope :contributors, -> { where(role: 'contributor') }
  scope :viewers, -> { where(role: 'viewer') }
  
  # Permission methods
  def can_edit?
    role.in?(%w[owner maintainer contributor])
  end
  
  def can_delete?
    role == 'owner'
  end
  
  def can_invite?
    role.in?(%w[owner maintainer])
  end
  
  def can_manage_artifacts?
    role.in?(%w[owner maintainer contributor])
  end
  
  def can_view_only?
    role == 'viewer'
  end
  
  def is_admin?
    role.in?(%w[owner maintainer])
  end
end
