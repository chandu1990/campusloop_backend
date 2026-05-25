class ChatSerializer < ApplicationSerializer
  def as_json
    data = {
      id: object.id,
      chat_type: object.chat_type,
      name: object.name || chat_display_name,
      participants: object.participants.map { |p| UserSerializer.new(p).as_json },
      last_message: object.messages.order(created_at: :desc).first&.then { |m| MessageSerializer.new(m).as_json },
      updated_at: object.updated_at
    }

    if options[:current_user]
      data[:messaging_allowed] = MessagingService.can_message_in_chat?(options[:current_user], object)
    end

    return data unless options[:detail]

    data.merge(
      messages: object.messages.order(created_at: :asc).limit(50).map { |m| MessageSerializer.new(m).as_json }
    )
  end

  private

  def chat_display_name
    return object.name if object.chat_type_group?

    other = object.participants.find { |p| p.id != options[:current_user]&.id }
    other&.full_name || "Direct Chat"
  end
end
