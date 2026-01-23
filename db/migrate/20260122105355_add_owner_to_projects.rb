class AddOwnerToProjects < ActiveRecord::Migration[8.1]
  def change
    add_reference :projects, :owner, foreign_key: { to_table: :users }
  end
end
