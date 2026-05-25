class UserMailer < ApplicationMailer
  def confirmation_email(user)
    @user = user
    @tenant = user.tenant
    @intended_email = user.email
    @confirmation_url = frontend_url("/confirm-email?token=#{user.confirmation_token}")

    mail(
      to: VerificationMailRouter.recipients_for(user.email),
      subject: "[#{@tenant.app_name}] Verify your email for #{@intended_email}"
    )
  end

  def invitation_email(user)
    @user = user
    @tenant = user.tenant
    @intended_email = user.email
    @set_password_url = frontend_url("/set-password?token=#{user.invitation_token}")

    mail(
      to: VerificationMailRouter.recipients_for(user.email),
      subject: "[#{@tenant.app_name}] Set your password for #{@intended_email}"
    )
  end

  private

  def frontend_url(path)
    base = ENV.fetch("FRONTEND_URL", "http://localhost:3000")
    "#{base.chomp('/')}#{path}"
  end
end
