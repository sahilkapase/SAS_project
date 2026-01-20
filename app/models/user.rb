class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable, :confirmable,
         :recoverable, :rememberable, :validatable
    has_one :payment
    has_many :images, dependent: :destroy
    accepts_nested_attributes_for :payment
    
    # Set default plan for new users
    after_initialize :set_default_plan, if: :new_record?
    
    private
    
    def set_default_plan
      self.plan ||= 'Premium'
    end
end
