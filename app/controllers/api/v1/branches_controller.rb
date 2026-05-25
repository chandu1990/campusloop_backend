module Api
  module V1
    class BranchesController < BaseController
      skip_before_action :authenticate_request!, only: [:index]
      before_action :optional_authenticate, only: [:index]

      def index
        branches = current_tenant.branches.active
        render json: { data: branches.map { |b| BranchSerializer.new(b).as_json } }
      end

      def create
        authorize_admin!
        branch = current_tenant.branches.create!(branch_params)
        render json: { branch: BranchSerializer.new(branch).as_json }, status: :created
      end

      def update
        authorize_admin!
        branch = current_tenant.branches.find(params[:id])
        branch.update!(branch_params)
        render json: { branch: BranchSerializer.new(branch).as_json }
      end

      private

      def branch_params
        params.require(:branch).permit(:name, :slug, :location, :description, :active)
      end

      def authorize_admin!
        return if current_user&.admin_or_staff?

        render json: { error: "Forbidden" }, status: :forbidden
      end
    end
  end
end
