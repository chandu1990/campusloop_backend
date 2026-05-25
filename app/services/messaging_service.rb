class MessagingService
  OpenChatResult = Struct.new(:kind, :chat, :chat_request, :message, keyword_init: true)

  def self.status(viewer, target)
    return "self" if viewer.id == target.id
    return "blocked" if target.blocks_all_messages?

    if target.requires_chat_request?
      return "open" if ChatRequest.accepted_between?(viewer, target)
      return "pending_outgoing" if ChatRequest.pending_from_to(viewer, target)
      return "pending_incoming" if ChatRequest.pending_from_to(target, viewer)

      return "request_required"
    end

    return "open" if direct_chat_exists?(viewer, target)
    return "open" if target.allows_direct_messages?
    return "open" if ChatRequest.accepted_between?(viewer, target)
    return "pending_outgoing" if ChatRequest.pending_from_to(viewer, target)
    return "pending_incoming" if ChatRequest.pending_from_to(target, viewer)

    "request_required"
  end

  def self.can_message_in_chat?(sender, chat)
    return true unless chat.chat_type_direct?

    other = chat.participants.find { |participant| participant.id != sender.id }
    return false unless other

    status(sender, other) == "open"
  end

  def self.chat_visible_to?(user, chat)
    return true unless chat.chat_type_direct?

    other = chat.participants.find { |participant| participant.id != user.id }
    return false unless other

    return true if ChatRequest.accepted_between?(user, other)

    if ChatRequest.pending_from_to(user, other) || ChatRequest.pending_from_to(other, user)
      return false
    end

    status(user, other) == "open"
  end

  def self.direct_chat_exists?(user_a, user_b)
    Chat.joins(:chat_participants)
        .where(tenant: user_a.tenant, chat_type: :direct)
        .where(chat_participants: { user_id: [user_a.id, user_b.id] })
        .group("chats.id")
        .having("COUNT(chat_participants.id) = 2")
        .exists?
  end

  def self.open_chat!(current_user:, recipient:)
    tenant = current_user.tenant
    messaging_status = status(current_user, recipient)

    case messaging_status
    when "self"
      OpenChatResult.new(kind: :blocked, message: "You cannot start a chat with yourself.")
    when "blocked"
      OpenChatResult.new(kind: :blocked, message: "This person is not accepting messages right now.")
    when "open"
      OpenChatResult.new(
        kind: :chat,
        chat: Chat.find_or_create_direct!(tenant: tenant, user_a: current_user, user_b: recipient)
      )
    when "pending_outgoing"
      OpenChatResult.new(
        kind: :pending,
        chat_request: ChatRequest.pending_from_to(current_user, recipient),
        message: "Your chat request is still pending."
      )
    when "pending_incoming"
      OpenChatResult.new(
        kind: :incoming,
        chat_request: ChatRequest.pending_from_to(recipient, current_user),
        message: "This person already sent you a chat request."
      )
    when "request_required"
      request = ChatRequest.create_or_refresh!(
        tenant: tenant,
        requester: current_user,
        recipient: recipient
      )
      if request.previously_new_record? || request.saved_change_to_status?
        begin
          notify_chat_request(request)
        rescue StandardError => e
          Rails.logger.warn("Chat request notification failed: #{e.message}")
        end
      end
      OpenChatResult.new(
        kind: :request_sent,
        chat_request: request,
        message: "Chat request sent."
      )
    else
      OpenChatResult.new(kind: :blocked, message: "Unable to start chat.")
    end
  end

  def self.reset_connection_between!(user_a, user_b)
    ChatRequest.reset_between!(user_a, user_b)
  end

  def self.notify_chat_request(request)
    NotificationService.create(
      user: request.recipient,
      tenant: request.tenant,
      notification_type: :chat_request,
      title: "New chat request",
      body: "#{request.requester.full_name} wants to message you",
      notifiable: request,
      data: {
        chat_request_id: request.id,
        requester_id: request.requester_id
      }
    )
  end

  def self.notify_request_accepted(request, chat)
    NotificationService.create(
      user: request.requester,
      tenant: request.tenant,
      notification_type: :chat_request,
      title: "Chat request accepted",
      body: "#{request.recipient.full_name} accepted your chat request",
      notifiable: request,
      data: {
        chat_request_id: request.id,
        chat_id: chat.id,
        recipient_id: request.recipient_id
      }
    )
  end
end
