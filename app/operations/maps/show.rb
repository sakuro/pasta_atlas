# frozen_string_literal: true

module PastaAtlas
  module Operations
    module Maps
      class Show < PastaAtlas::Operation
        include Deps[
          "repos.generation_repo",
          "repos.map_repo",
          "repos.user_profile_repo",
          "repos.user_repo",
          "settings"
        ]

        def call(ulid:, actor:)
          map = step find_map(ulid)
          policy = Policies::MapPolicy.new(actor, map)
          step policy.authorize(:view)
          user = user_repo.find_by_id!(map.user_id)
          profile = user_profile_repo.find_by_user_id!(user.id)
          generations = generation_repo.find_complete_by_map_id(map.id)
          step check_has_generations(generations)
          cloudfront_base_url = settings.cloudfront_base_url
          avatar_url = profile.avatar_s3_key ? "#{cloudfront_base_url}/#{profile.avatar_s3_key}" : nil
          # An owner without a public page keeps a display name but no name to link to.
          name = Policies::UserPolicy.new(actor, user).allowed?(:view) ? user.name : nil
          owner = Values::UserInfo[name:, display_name: profile.display_name || user.name, avatar_url:]
          generation_list = generations.map {|g| {ulid: g.ulid, tick: g.tick, metadata_url: g.metadata_url(cloudfront_base_url)} }
          # As in the map lists, the generation shown first is the one with the highest tick (generations
          # are sorted by tick), while updated_at is when the last upload completed.
          {
            map:,
            owner:,
            updated_at: generations.map {|g| g.upload.completed_at }.max,
            generations: generation_list,
            permissions: policy.permissions
          }
        end

        private def find_map(ulid)
          map = map_repo.find_by_ulid(ulid)
          map ? Success(map) : Failure(:not_found)
        end

        private def check_has_generations(generations)
          generations.any? ? Success(generations) : Failure(:not_found)
        end
      end
    end
  end
end
