class Organization < ApplicationRecord
    has_many :users
    has_many :projects
    
    validates :name, presence: true, uniqueness: true
    
    def user_count
      users.count
    end
    
    def project_count
      projects.count
    end
end
