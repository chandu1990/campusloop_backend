class AddHiddenAtToChatParticipants < ActiveRecord::Migration[8.0]
  def change
    add_column :chat_participants, :hidden_at, :datetime
    add_index :chat_participants, :hidden_at
  end
end
