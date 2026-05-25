module Api
  module V1
    class ReportsController < BaseController
      def create
        reportable = find_reportable

        if current_tenant.reports.exists?(
          reporter: current_user,
          reportable: reportable
        )
          return render json: { error: "You have already reported this post" }, status: :unprocessable_entity
        end

        report = current_tenant.reports.create!(
          reporter: current_user,
          reportable: reportable,
          reason: params.require(:reason)
        )
        reportable.increment!(:reported_count) if reportable.respond_to?(:reported_count)
        render json: { report: ReportSerializer.new(report).as_json }, status: :created
      end

      private

      def find_reportable
        type = params.require(:reportable_type)
        id = params.require(:reportable_id)

        case type
        when "Post" then current_tenant.posts.find(id)
        else raise ActiveRecord::RecordNotFound, "Unknown reportable type"
        end
      end
    end
  end
end
