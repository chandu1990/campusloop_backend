class ChatRequestSerializer < ApplicationSerializer
  def as_json
    {
      id: object.id,
      status: object.status,
      message: object.message,
      requester: UserSerializer.new(object.requester).as_json,
      recipient: UserSerializer.new(object.recipient).as_json,
      created_at: object.created_at,
      responded_at: object.responded_at
    }
  end
end
