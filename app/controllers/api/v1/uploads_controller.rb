module Api
  module V1
    class UploadsController < BaseController
      def create
        blob = ActiveStorage::Blob.create_and_upload!(
          io: params.require(:file).open,
          filename: params[:file].original_filename,
          content_type: params[:file].content_type
        )

        render json: {
          signed_id: blob.signed_id,
          url: url_for_blob(blob),
          filename: blob.filename.to_s,
          content_type: blob.content_type,
          byte_size: blob.byte_size
        }, status: :created
      end

      private

      def url_for_blob(blob)
        Rails.application.routes.url_helpers.rails_blob_url(
          blob,
          host: ENV.fetch("API_HOST", "localhost:3001"),
          protocol: Rails.env.production? ? "https" : "http"
        )
      end
    end
  end
end
