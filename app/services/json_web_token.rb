class JsonWebToken
  EXPIRY = ENV.fetch("JWT_EXPIRY_HOURS", 24).to_i.hours

  def self.secret
    @secret ||= begin
      key = ENV["JWT_SECRET"].presence || Rails.application.credentials.secret_key_base
      if key.blank?
        raise "JWT secret is not configured. Set JWT_SECRET in your environment (e.g. in .env)."
      end

      key.to_s
    end
  end

  def self.encode(payload, exp = EXPIRY.from_now)
    payload[:exp] = exp.to_i
    JWT.encode(payload, secret, "HS256")
  end

  def self.decode(token)
    decoded = JWT.decode(token, secret, true, algorithm: "HS256")
    HashWithIndifferentAccess.new(decoded.first)
  rescue JWT::DecodeError
    nil
  end
end
