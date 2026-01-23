class AddStatusToArtifacts < ActiveRecord::Migration[8.1]
  def change
    add_column :artifacts, :status, :string
  end
end
