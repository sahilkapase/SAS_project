class CreateProjectInvitations < ActiveRecord::Migration[8.1]
  def change
    create_table :project_invitations do |t|
      t.references :project, null: false, foreign_key: true
      t.references :sender, null: false, foreign_key: { to_table: :users }
      t.string :email, null: false
      t.string :role, null: false, default: 'contributor'
      t.string :token, null: false
      t.string :status, null: false, default: 'pending'
      t.datetime :expires_at, null: false

      t.timestamps
    end
    
    add_index :project_invitations, :token, unique: true
    add_index :project_invitations, :email
    add_index :project_invitations, [:project_id, :email, :status]
  end
end
