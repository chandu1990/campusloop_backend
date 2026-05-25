module Api
  module V1
    class BaseController < ApplicationController
      include Authenticatable
      include TenantResolvable

      rescue_from ActiveRecord::RecordNotFound, with: :not_found
      rescue_from ActiveRecord::RecordInvalid, with: :unprocessable
      rescue_from ActionController::ParameterMissing, with: :bad_request

      private

      def not_found(error)
        render json: { error: error.message }, status: :not_found
      end

      def unprocessable(error)
        render json: { errors: error.record.errors.full_messages }, status: :unprocessable_entity
      end

      def bad_request(error)
        render json: { error: error.message }, status: :bad_request
      end

      def render_paginated(collection, serializer:, meta: {}, **serializer_options)
        options = serializer_options.dup
        options[:current_user] = current_user if respond_to?(:current_user, true) && current_user

        render json: {
          data: collection.map { |item| serializer.new(item, **options).as_json },
          meta: {
            current_page: collection.current_page,
            total_pages: collection.total_pages,
            total_count: collection.total_count,
            per_page: collection.limit_value
          }.merge(meta)
        }
      end
    end
  end
end
