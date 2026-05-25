class Message < ApplicationRecord
  belongs_to :chat
  belongs_to :user

  has_one_attached :attachment

  enum :message_type, { text: 0, image: 1, video: 2, file: 3 }

  validates :content, presence: true, unless: -> { attachment.attached? || gif_url.present? }

  after_create_commit :broadcast_message
  after_create_commit :touch_chat

  private

  def touch_chat
    chat.touch
  end

  def broadcast_message
    ChatChannel.broadcast_to(chat, MessageSerializer.new(self).as_json)
    notify_participants
  end

  def notify_participants
    chat.participants.where.not(id: user_id).find_each do |participant|
      NotificationService.create(
        user: participant,
        tenant: chat.tenant,
        notification_type: :message,
        title: "New message from #{user.full_name}",
        body: notification_body,
        notifiable: self,
        data: { chat_id: chat.id, message_id: id, message_type: message_type }
      )
    end
  end

  def notification_body
    return content.truncate(100) if content.present?
    return "Sent a GIF" if gif_url.present?

    case message_type
    when "image" then "Sent a photo"
    when "video" then "Sent a video"
    when "file" then "Sent an attachment"
    else "Sent a message"
    end
  end
end
