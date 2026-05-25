class ReportSerializer < ApplicationSerializer
  def as_json
    {
      id: object.id,
      reason: object.reason,
      status: object.status,
      reportable_type: object.reportable_type,
      reportable_id: object.reportable_id,
      reportable: reportable_payload,
      reporter: UserSerializer.new(object.reporter).as_json,
      created_at: object.created_at
    }
  end

  private

  def reportable_payload
    case object.reportable
    when Post
      {
        type: "Post",
        id: object.reportable.id,
        content: object.reportable.content.to_s.truncate(200),
        published: object.reportable.published,
        author_name: object.reportable.user.full_name
      }
    end
  end
end
