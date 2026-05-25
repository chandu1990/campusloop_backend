class CommentSerializer < ApplicationSerializer
  def as_json
    {
      id: object.id,
      content: object.content,
      gif_url: object.gif_url,
      user: UserSerializer.new(object.user).as_json,
      created_at: object.created_at
    }
  end
end
