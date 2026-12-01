# frozen_string_literal: true

module PastaAtlas
  module Operations
    module Maps
      class UpdateName < PastaAtlas::Operation
        include Deps["repos.map_repo"]

        def call(ulid:, display_name:, actor:)
          map = step find_map(ulid)
          step Policies::MapPolicy.new(actor, map).authorize(:rename)
          display_name = step validate_display_name(display_name)
          rename(map.id, display_name)
        end

        private def find_map(ulid)
          map = map_repo.find_by_ulid(ulid)
          map ? Success(map) : Failure(:not_found)
        end

        private def validate_display_name(display_name)
          result = TextRules::MAP_NAME.validate(display_name)
          result.error ? Failure([:invalid, result.error]) : Success(result.normalized)
        end

        private def rename(id, display_name)
          map_repo.update_display_name(id:, display_name:)
          map_repo.find_by_id!(id)
        end
      end
    end
  end
end
