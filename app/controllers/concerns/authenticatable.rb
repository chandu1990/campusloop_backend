module Authenticatable
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_request!, except: []
  end

  private

  def authenticate_request!
    header = request.headers["Authorization"]
    token = header&.split(" ")&.last
    decoded = JsonWebToken.decode(token)

    unless decoded && decoded[:user_id]
      return render json: { error: "Unauthorized" }, status: :unauthorized
    end

    @current_user = User.find_by(id: decoded[:user_id], active: true)
    render json: { error: "Unauthorized" }, status: :unauthorized unless @current_user
  end

  def current_user
    @current_user
  end

  def optional_authenticate
    header = request.headers["Authorization"]
    token = header&.split(" ")&.last
    decoded = JsonWebToken.decode(token)
    @current_user = User.find_by(id: decoded[:user_id], active: true) if decoded
  end
end
