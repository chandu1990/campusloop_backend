module Api
  module V1
    class CommentsController < BaseController
      before_action :set_post

      def index
        comments = @post.comments.includes(:user).order(created_at: :asc)
        render json: { data: comments.map { |c| CommentSerializer.new(c).as_json } }
      end

      def create
        comment = @post.comments.create!(comment_params.merge(user: current_user, tenant: current_tenant))
        render json: { comment: CommentSerializer.new(comment).as_json }, status: :created
      end

      def destroy
        comment = @post.comments.find(params[:id])
        authorize_comment!(comment)
        comment.destroy!
        head :no_content
      end

      private

      def set_post
        @post = current_tenant.posts.find(params[:post_id])
      end

      def comment_params
        params.require(:comment).permit(:content, :gif_url)
      end

      def authorize_comment!(comment)
        return if comment.user_id == current_user.id || current_user.admin_or_staff?

        render json: { error: "Forbidden" }, status: :forbidden
      end
    end
  end
end
