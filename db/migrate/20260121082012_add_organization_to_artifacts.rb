class AddOrganizationToArtifacts < ActiveRecord::Migration[8.1]
  def change
    add_reference :artifacts, :organization, null: false, foreign_key: true
  end
end
