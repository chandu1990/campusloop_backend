class UserInvitationService
  INVITATION_TTL = 7.days

  def initialize(user)
    @user = user
  end

  def send_invitation!
    temporary_password = SecureRandom.hex(32)

    @user.update!(
      invitation_token: SecureRandom.urlsafe_base64(32),
      invitation_sent_at: Time.current,
      password_setup_required: true,
      password: temporary_password,
      password_confirmation: temporary_password
    )

    UserMailer.invitation_email(@user).deliver_later
  end

  def self.accept!(token, password, password_confirmation)
    user = User.find_by!(invitation_token: token)
    service = new(user)
    raise ActiveRecord::RecordInvalid, user if service.expired?

    user.update!(
      password: password,
      password_confirmation: password_confirmation,
      invitation_token: nil,
      invitation_sent_at: nil,
      password_setup_required: false,
      email_verified_at: user.email_verified_at || Time.current
    )
    user
  end

  def expired?
    @user.invitation_sent_at.blank? || @user.invitation_sent_at < INVITATION_TTL.ago
  end
end
