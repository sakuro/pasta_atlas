# frozen_string_literal: true

module PastaAtlas
  module Actions
    module API
      module Uploads
        module Limits
          class Show < PastaAtlas::Action
            include Deps[show_limits: "operations.uploads.limits.show"]

            def handle(_request, response) = json_response(response, show_limits.call.value!)
          end
        end
      end
    end
  end
end
