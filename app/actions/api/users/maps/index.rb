# frozen_string_literal: true

module PastaAtlas
  module Actions
    module API
      module Users
        module Maps
          class Index < PastaAtlas::Action
            include Deps[
              list_recent_maps: "operations.maps.list_recent_by_user",
              authorize_user: "operations.user.authorize"
            ]

            def handle(request, response)
              result = authorize_user.call(actor: current_actor(request), user_name: request.params[:user_name], rule: :view)
              case result
              in Failure(Symbol => status)
                halt status
              in Success(user)
                map_infos = list_recent_maps.call(user_id: user.id).value!
                json_response(response, {
                  maps: map_infos.map {|m|
                    {
                      ulid: m.ulid,
                      display_name: m.display_name,
                      user_name: m.user_info.name,
                      author_display_name: m.user_info.display_name,
                      author_avatar_url: m.user_info.avatar_url,
                      thumbnail_url: m.thumbnail_url,
                      metadata_url: m.metadata_url,
                      updated_at: m.updated_at.iso8601
                    }
                  }
                })
              end
            end
          end
        end
      end
    end
  end
end
