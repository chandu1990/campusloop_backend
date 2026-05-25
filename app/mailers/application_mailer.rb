class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch("MAILER_FROM", "noreply@gautamiconnect.com")
  layout "mailer"
end
