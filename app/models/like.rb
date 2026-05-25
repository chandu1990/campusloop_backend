class Like < ApplicationRecord
  include TenantScoped

  belongs_to :user
  belongs_to :post, counter_cache: true

  validates :user_id, uniqueness: { scope: :post_id }

  after_create_commit :notify_post_author

  private

  def notify_post_author
    return if user_id == post.user_id

    NotificationService.create(
      user: post.user,
      tenant: tenant,
      notification_type: :like,
      title: "New like on your post",
      body: "#{user.full_name} liked your post",
      notifiable: self
    )
  end
end
