class VerificationMailRouter
  DEFAULT_RECIPIENTS = ["hosur.sharath@gmail.com"].freeze

  def self.recipients_for(intended_email)
    configured = parse_env_list

    if Rails.env.development? || Rails.env.test?
      (configured.presence || DEFAULT_RECIPIENTS).map(&:downcase)
    else
      [intended_email.to_s.downcase]
    end
  end

  def self.parse_env_list
    ENV.fetch("VERIFICATION_EMAIL_RECIPIENTS", DEFAULT_RECIPIENTS.join(","))
      .split(",")
      .map { |email| email.strip.downcase }
      .reject(&:blank?)
      .uniq
  end
end
