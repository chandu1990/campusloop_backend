class EmailVerificationService
  CONFIRMATION_TTL = 24.hours

  def initialize(user)
    @user = user
  end

  def send_confirmation!
    @user.update!(
      confirmation_token: SecureRandom.urlsafe_base64(32),
      confirmation_sent_at: Time.current,
      email_verified_at: nil
    )

    UserMailer.confirmation_email(@user).deliver_later
  end

  def self.confirm!(token)
    user = User.find_by!(confirmation_token: token)
    service = new(user)
    raise ActiveRecord::RecordInvalid, user if service.expired?

    user.update!(
      email_verified_at: Time.current,
      confirmation_token: nil,
      confirmation_sent_at: nil
    )
    user
  end

  def expired?
    @user.confirmation_sent_at.blank? || @user.confirmation_sent_at < CONFIRMATION_TTL.ago
  end
end
