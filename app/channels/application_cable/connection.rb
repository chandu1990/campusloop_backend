class ApplicationCable::Connection < ActionCable::Connection::Base
  identified_by :current_user

  def connect
    self.current_user = find_verified_user
  end

  private

  def find_verified_user
    token = request.params[:token] || request.headers["Authorization"]&.split(" ")&.last
    decoded = JsonWebToken.decode(token)
    reject_unauthorized_connection unless decoded

    user = User.find_by(id: decoded[:user_id], active: true)
    reject_unauthorized_connection unless user

    user
  end
end
