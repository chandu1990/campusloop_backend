class Chat < ApplicationRecord
  include TenantScoped

  belongs_to :group, optional: true
  has_many :chat_participants, dependent: :destroy
  has_many :participants, through: :chat_participants, source: :user
  has_many :messages, dependent: :destroy

  enum :chat_type, { direct: 0, group: 1 }, prefix: :chat_type

  def self.find_or_create_direct!(tenant:, user_a:, user_b:)
    existing = joins(:chat_participants)
               .where(tenant: tenant, chat_type: :direct)
               .where(chat_participants: { user_id: [user_a.id, user_b.id] })
               .group("chats.id")
               .having("COUNT(chat_participants.id) = 2")
               .first

    if existing
      existing.chat_participants.where(user: [user_a, user_b]).update_all(hidden_at: nil)
      return existing
    end

    transaction do
      chat = create!(tenant: tenant, chat_type: :direct)
      chat.chat_participants.create!([
        { user: user_a, joined_at: Time.current },
        { user: user_b, joined_at: Time.current }
      ])
      chat
    end
  end
end
