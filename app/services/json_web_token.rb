class JsonWebToken
  SECRET = ENV.fetch("JWT_SECRET", Rails.application.credentials.secret_key_base)
  EXPIRY = ENV.fetch("JWT_EXPIRY_HOURS", 24).to_i.hours

  def self.encode(payload, exp = EXPIRY.from_now)
    payload[:exp] = exp.to_i
    JWT.encode(payload, SECRET, "HS256")
  end

  def self.decode(token)
    decoded = JWT.decode(token, SECRET, true, algorithm: "HS256")
    HashWithIndifferentAccess.new(decoded.first)
  rescue JWT::DecodeError
    nil
  end
end
