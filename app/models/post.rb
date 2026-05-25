class Post < ApplicationRecord
  include TenantScoped

  belongs_to :user
  belongs_to :branch, optional: true
  belongs_to :shared_post, class_name: "Post", optional: true

  has_many :comments, dependent: :destroy
  has_many :likes, dependent: :destroy
  has_many :reports, as: :reportable, dependent: :destroy
  has_many_attached :media

  enum :post_type, { text: 0, photo: 1, video: 2, mixed: 3 }

  validates :content, presence: true, unless: -> { media.attached? || shared_post_id.present? }

  scope :published, -> { where(published: true) }
  scope :institution_wide, -> { where(branch_id: nil) }
  scope :for_branch, ->(branch_id) { where(branch_id: branch_id) }
  scope :recent, -> { order(created_at: :desc) }

  before_save :extract_hashtags

  private

  def extract_hashtags
    return unless content.present?

    self.hashtags = content.scan(/#\w+/).map { |tag| tag.delete("#").downcase }.uniq
  end
end
