# frozen_string_literal: true

# Select Active Storage backend: S3 when AWS credentials are present, otherwise local disk.
Rails.application.config.after_initialize do
  if ENV["AWS_ACCESS_KEY_ID"].present? && ENV["AWS_SECRET_ACCESS_KEY"].present?
    Rails.application.config.active_storage.service = :amazon
  end
end
