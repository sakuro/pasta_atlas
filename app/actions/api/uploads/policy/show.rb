# frozen_string_literal: true

module PastaAtlas
  module Actions
    module API
      module Uploads
        module Policy
          class Show < PastaAtlas::Action
            include Deps[show_policy: "operations.uploads.policy.show"]

            def handle(_request, response) = json_response(response, show_policy.call.value!)
          end
        end
      end
    end
  end
end
