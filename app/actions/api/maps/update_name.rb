# frozen_string_literal: true

module PastaAtlas
  module Actions
    module API
      module Maps
        class UpdateName < PastaAtlas::Action
          include Deps[update_map_name: "operations.maps.update_name"]

          params do
            required(:ulid).filled(:string)
            required(:display_name).value(:string)
          end

          def handle(request, response)
            halt :bad_request unless request.params.valid?
            result = update_map_name.call(
              ulid: request.params[:ulid],
              display_name: request.params[:display_name],
              actor: current_actor(request)
            )
            case result
            in Success(map)
              json_response(response, {display_name: map.display_name})
            in Failure(:invalid, error)
              json_response(response, {error:}, status: 422)
            in Failure(Symbol => status)
              halt status
            end
          end
        end
      end
    end
  end
end
