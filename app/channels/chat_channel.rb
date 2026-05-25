class ChatChannel < ApplicationCable::Channel
  def subscribed
    chat = Chat.find(params[:chat_id])
    reject unless chat.participants.exists?(id: current_user.id)
    reject unless MessagingService.can_message_in_chat?(current_user, chat)

    stream_for chat
  end

  def unsubscribed
    stop_all_streams
  end

  def speak(data)
    chat = Chat.find(params[:chat_id])
    return unless chat.participants.exists?(id: current_user.id)
    return unless MessagingService.can_message_in_chat?(current_user, chat)

    chat.messages.create!(user: current_user, content: data["content"], message_type: :text)
  end
end
