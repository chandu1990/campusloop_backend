module Api
  module V1
    class PostsController < BaseController
      before_action :set_post, only: %i[show update destroy like unlike share]

      def index
        posts = current_tenant.posts.published.recent.includes(:user, :branch)
        posts = posts.institution_wide if params[:scope] == "institution"
        posts = posts.for_branch(params[:branch_id]) if params[:branch_id].present?
        posts = posts.where("hashtags && ARRAY[?]::varchar[]", [params[:hashtag].downcase]) if params[:hashtag].present?

        render_paginated posts.page(params[:page]).per(20), serializer: PostSerializer
      end

      def show
        render json: { post: PostSerializer.new(@post, current_user: current_user).as_json }
      end

      def create
        post = current_user.posts.build(post_params.merge(tenant: current_tenant))
        attach_media(post)
        post.save!
        process_mentions(post)
        render json: { post: PostSerializer.new(post, current_user: current_user).as_json }, status: :created
      end

      def update
        authorize_post!
        return if performed?

        @post.update!(post_params)
        remove_media(@post)
        attach_media(@post)
        render json: { post: PostSerializer.new(@post.reload, current_user: current_user).as_json }
      end

      def destroy
        authorize_post!
        @post.destroy!
        head :no_content
      end

      def like
        current_user.likes.find_or_create_by!(post: @post, tenant: current_tenant)
        render json: { post: PostSerializer.new(@post.reload, current_user: current_user).as_json }
      end

      def unlike
        like = current_user.likes.find_by(post: @post)
        like&.destroy!
        render json: { post: PostSerializer.new(@post.reload, current_user: current_user).as_json }
      end

      def share
        shared = current_user.posts.create!(
          tenant: current_tenant,
          shared_post: @post,
          content: params[:content],
          branch_id: @post.branch_id
        )
        @post.increment!(:shares_count)
        render json: { post: PostSerializer.new(shared, current_user: current_user).as_json }, status: :created
      end

      private

      def set_post
        @post = current_tenant.posts.find(params[:id])
      end

      def post_params
        params.require(:post).permit(:content, :branch_id, :post_type, mentions: [])
      end

      def attach_media(post)
        media_params = params[:media]
        return unless media_params.present?

        media_array = media_params.is_a?(Array) ? media_params : [media_params]
        media_array.each { |file| post.media.attach(file) }
      end

      def remove_media(post)
        return unless params[:remove_media_ids].present?

        ids = Array(params[:remove_media_ids]).map(&:to_i)
        post.media.attachments.where(id: ids).find_each(&:purge)
      end

      def process_mentions(post)
        Array(post.mentions).each do |user_id|
          user = current_tenant.users.find_by(id: user_id)
          next unless user

          NotificationService.create(
            user: user,
            tenant: current_tenant,
            notification_type: :mention,
            title: "You were mentioned in a post",
            body: "#{current_user.full_name} mentioned you in a post",
            notifiable: post
          )
        end
      end

      def authorize_post!
        return if @post.user_id == current_user.id || current_user.admin_or_staff?

        render json: { error: "Forbidden" }, status: :forbidden and return
      end
    end
  end
end
