class CreateChatRequests < ActiveRecord::Migration[8.0]
  def change
    create_table :chat_requests do |t|
      t.references :tenant, null: false, foreign_key: true
      t.references :requester, null: false, foreign_key: { to_table: :users }
      t.references :recipient, null: false, foreign_key: { to_table: :users }
      t.integer :status, null: false, default: 0
      t.text :message
      t.datetime :responded_at
      t.timestamps
    end

    add_index :chat_requests, %i[requester_id recipient_id], unique: true
    add_index :chat_requests, %i[recipient_id status]
  end
end
