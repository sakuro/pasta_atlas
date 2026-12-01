# frozen_string_literal: true

module PastaAtlas
  module Actions
    module API
      module Maps
        class Lookup < PastaAtlas::Action
          include Deps[find_map: "operations.maps.find_by_mapshot_id"]

          def handle(request, response)
            result = find_map.call(
              actor: current_actor(request),
              mapshot_map_id: request.params[:mapshot_map_id]
            )

            case result
            in Success(map)
              json_response(response, {display_name: map.display_name})
            in Failure(Symbol => status)
              halt status
            end
          end
        end
      end
    end
  end
end
