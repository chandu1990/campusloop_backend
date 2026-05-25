class PostSerializer < ApplicationSerializer
  def as_json
    {
      id: object.id,
      content: object.content,
      post_type: object.post_type,
      hashtags: object.hashtags,
      mentions: object.mentions,
      likes_count: object.likes_count,
      comments_count: object.comments_count,
      shares_count: object.shares_count,
      published: object.published,
      branch_id: object.branch_id,
      user: UserSerializer.new(object.user).as_json,
      media: media_payload,
      media_urls: media_payload.map { |item| item[:url] },
      shared_post: object.shared_post ? PostSerializer.new(object.shared_post).as_json : nil,
      liked_by_current_user: liked?,
      reported_by_current_user: reported?,
      created_at: object.created_at,
      updated_at: object.updated_at
    }
  end

  private

  def liked?
    return false unless options[:current_user]

    object.likes.exists?(user_id: options[:current_user].id)
  end

  def reported?
    return false unless options[:current_user]

    object.reports.exists?(reporter_id: options[:current_user].id)
  end

  def media_payload
    object.media.attachments.filter_map do |attachment|
      url = url_for_attachment(attachment)
      next unless url

      {
        id: attachment.id,
        url: url,
        content_type: attachment.blob.content_type,
        filename: attachment.blob.filename.to_s
      }
    end
  end
end
