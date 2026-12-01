# frozen_string_literal: true

module PastaAtlas
  module Operations
    module Uploads
      module Limits
        class Show < PastaAtlas::Operation
          include Deps["settings"]

          def call = {max_image_bytes: settings.max_upload_image_bytes, max_image_count: settings.max_upload_image_count}
        end
      end
    end
  end
end
