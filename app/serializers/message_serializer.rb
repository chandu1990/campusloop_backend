class MessageSerializer < ApplicationSerializer
  def as_json
    {
      id: object.id,
      content: object.content,
      message_type: resolved_message_type,
      gif_url: object.gif_url,
      attachment_url: url_for_attachment(object.attachment),
      attachment_content_type: attachment_content_type,
      user: UserSerializer.new(object.user).as_json,
      created_at: object.created_at
    }
  end

  private

  def attachment_content_type
    return nil unless object.attachment.attached?

    object.attachment.blob.content_type
  end

  def resolved_message_type
    return object.message_type unless object.attachment.attached?

    content_type = object.attachment.blob.content_type
    return "video" if content_type.start_with?("video/")
    return "image" if content_type.start_with?("image/")

    "file"
  end
end
