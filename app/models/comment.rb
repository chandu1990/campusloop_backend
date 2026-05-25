class Comment < ApplicationRecord
  include TenantScoped

  belongs_to :post, counter_cache: true
  belongs_to :user

  validates :content, presence: true, unless: -> { gif_url.present? }
  validates :gif_url, presence: true, unless: -> { content.present? }

  after_create_commit :notify_post_author

  private

  def notify_post_author
    return if user_id == post.user_id

    NotificationService.create(
      user: post.user,
      tenant: tenant,
      notification_type: :comment,
      title: "New comment on your post",
      body: "#{user.full_name} commented on your post",
      notifiable: self
    )
  end
end
