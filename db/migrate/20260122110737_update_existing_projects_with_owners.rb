class UpdateExistingProjectsWithOwners < ActiveRecord::Migration[8.1]
  def up
    # For each existing project without an owner, assign the first user from the organization
    Project.where(owner_id: nil).find_each do |project|
      # Try to find a user in the same organization
      owner = User.find_by(organization_id: project.organization_id)
      
      if owner
        project.update(owner_id: owner.id)
        
        # Create ProjectMember record for the owner
        ProjectMember.create!(
          project: project,
          user: owner,
          role: 'owner'
        )
        
        puts "Set owner for project #{project.id} to user #{owner.id}"
      else
        puts "Warning: No user found for organization #{project.organization_id}, skipping project #{project.id}"
      end
    end
  end
  
  def down
    # Remove project members created for existing projects
    # Keep the owner_id field as it was added in a different migration
  end
end
