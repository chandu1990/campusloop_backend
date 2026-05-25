class AddEmailVerificationAndInvitationsToUsers < ActiveRecord::Migration[8.0]
  def change
    change_table :users, bulk: true do |t|
      t.datetime :email_verified_at
      t.string :confirmation_token
      t.datetime :confirmation_sent_at
      t.string :invitation_token
      t.datetime :invitation_sent_at
      t.boolean :password_setup_required, null: false, default: false
    end

    add_index :users, :confirmation_token, unique: true
    add_index :users, :invitation_token, unique: true

    reversible do |dir|
      dir.up do
        execute <<~SQL.squish
          UPDATE users SET email_verified_at = created_at WHERE email_verified_at IS NULL
        SQL
      end
    end
  end
end
