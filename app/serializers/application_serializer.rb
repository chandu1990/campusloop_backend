class ApplicationSerializer
  include Rails.application.routes.url_helpers

  def initialize(object, **options)
    @object = object
    @options = options
  end

  def as_json
    raise NotImplementedError
  end

  private

  attr_reader :object, :options

  def url_for_attachment(attachment)
    return nil if attachment.nil?

    # has_one_attached / has_many_attached proxies expose #attached?
    if attachment.respond_to?(:attached?)
      return nil unless attachment.attached?
    end

    rails_blob_url(attachment, **attachment_url_options)
  rescue StandardError => e
    Rails.logger.warn("Failed to generate attachment URL: #{e.message}")
    nil
  end

  def attachment_url_options
    host = ENV.fetch("API_HOST", "localhost:3001").sub(%r{\Ahttps?://}, "")
    { host: host, protocol: ENV.fetch("API_PROTOCOL", "http") }
  end
end
