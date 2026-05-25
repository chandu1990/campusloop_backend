module Api
  module V1
    class AdminController < BaseController
      before_action :authorize_admin!

      def dashboard
        active_users = current_tenant.users.active

        render json: {
          stats: {
            users_count: active_users.count,
            faculty_count: active_users.faculty.count,
            students_count: active_users.student.count,
            alumni_count: active_users.alumni.count,
            posts_count: current_tenant.posts.count,
            events_count: current_tenant.events.count,
            pending_reports: current_tenant.reports.pending.count,
            branches_count: current_tenant.branches.count
          },
          charts: {
            users_by_role: role_counts(active_users),
            signups_by_month: monthly_counts(current_tenant.users.signup_complete, 6, column: :email_verified_at),
            posts_by_month: monthly_counts(current_tenant.posts, 6),
            report_status: current_tenant.reports.group(:status).count
          },
          recent_users: current_tenant.users.signup_complete
            .order(email_verified_at: :desc)
            .limit(6)
            .map { |u| UserSerializer.new(u).as_json.merge(created_at: u.created_at, email_verified_at: u.email_verified_at) },
          upcoming_events: current_tenant.events.upcoming.limit(5).map { |e| EventSerializer.new(e).as_json }
        }
      end

      def reports
        reports = current_tenant.reports.includes(:reporter, :reportable).order(created_at: :desc)
        reports = reports.where(status: params[:status]) if params[:status].present?

        render json: {
          data: reports.page(params[:page]).per(20).map { |r| ReportSerializer.new(r).as_json }
        }
      end

      def update_report
        report = current_tenant.reports.find(params[:id])
        report.update!(status: params.require(:status))
        render json: { report: ReportSerializer.new(report.reload).as_json }
      end

      def moderate_post
        post = current_tenant.posts.find(params[:id])

        case params.require(:action_type)
        when "unpublish"
          post.update!(published: false)
          resolve_reports_for!(post)
          render json: { post: PostSerializer.new(post, current_user: current_user).as_json }
        when "publish"
          post.update!(published: true)
          render json: { post: PostSerializer.new(post, current_user: current_user).as_json }
        when "delete"
          resolve_reports_for!(post)
          post.destroy!
          head :no_content
        else
          render json: { error: "Invalid moderation action" }, status: :unprocessable_entity
        end
      end

      private

      def role_counts(users)
        User.roles.keys.index_with { |role| users.public_send(role).count }
      end

      def monthly_counts(relation, months, column: :created_at)
        (months - 1).downto(0).map do |months_ago|
          start_time = months_ago.months.ago.beginning_of_month
          end_time = months_ago.months.ago.end_of_month
          {
            label: start_time.strftime("%b"),
            count: relation.where(column => start_time..end_time).count
          }
        end
      end

      def authorize_admin!
        return if current_user&.admin_or_staff?

        render json: { error: "Forbidden" }, status: :forbidden
      end

      def resolve_reports_for!(reportable)
        current_tenant.reports
          .where(reportable: reportable, status: %i[pending reviewed])
          .update_all(status: Report.statuses[:resolved], updated_at: Time.current)
      end
    end
  end
end
