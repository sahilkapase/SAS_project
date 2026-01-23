class CreateInvitations < ActiveRecord::Migration[8.1]
  def change
    create_table :invitations do |t|
      t.string :email
      t.references :organization, null: false, foreign_key: true
      t.references :sender, null: false, foreign_key: true
      t.string :status
      t.string :token

      t.timestamps
    end
  end
end
