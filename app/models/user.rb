class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable, :confirmable,
         :recoverable, :rememberable, :validatable
    has_one :payment
    has_many :images, dependent: :destroy
    accepts_nested_attributes_for :payment
    
    # Profile picture
    has_one_attached :avatar
    
    # Set default plan for new users
    after_initialize :set_default_plan, if: :new_record?
    
    acts_as_tenant :organization
    belongs_to :organization, optional: true
    attr_accessor :organization_name
    
    # Project associations
    has_many :project_members, dependent: :destroy
    has_many :accessible_projects, through: :project_members, source: :project
    has_many :owned_projects, class_name: 'Project', foreign_key: 'owner_id', dependent: :nullify
    has_many :sent_project_invitations, class_name: 'ProjectInvitation', foreign_key: 'sender_id', dependent: :destroy
    
    # Validations
    validates :plan, inclusion: { in: %w[free amaze], message: "%{value} is not a valid plan" }
    
    # Plan-based features
    PLAN_LIMITS = {
      'free' => { max_projects: 1, features: ['Basic Support', '1 Project', 'Basic Features'] },
      'amaze' => { max_projects: Float::INFINITY, features: ['Priority Support', 'Unlimited Projects', 'All Features', 'Project Templates', 'Advanced Analytics'] }
    }.freeze
    
    def pending_project_invitations
      ProjectInvitation.joins(:project)
                      .where(email: email, status: 'pending')
                      .where('expires_at > ?', Time.current)
    end
    
    def max_projects
      PLAN_LIMITS.dig(plan, :max_projects) || 1
    end
    
    def can_create_project?
      owned_projects.count < max_projects
    end
    
    def plan_features
      PLAN_LIMITS.dig(plan, :features) || []
    end
    
    def free_plan?
      plan == 'free'
    end
    
    def amaze_plan?
      plan == 'amaze'
    end
    
    def upgrade_to_amaze!
      update(plan: 'amaze')
    end
    
    def send_devise_notification(notification, *)
    devise_mailer.send(notification, self, *).deliver_later
  end

  private
    
    def set_default_plan
      self.plan ||= 'free'
    end
end
