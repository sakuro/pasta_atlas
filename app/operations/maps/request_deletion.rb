# frozen_string_literal: true

module PastaAtlas
  module Operations
    module Maps
      class RequestDeletion < PastaAtlas::Operation
        include Deps["repos.map_repo", "repos.user_repo", "settings", sqs_client: "sqs.client"]

        def call(ulid:, actor:)
          map = step find_map(ulid)
          step Policies::MapPolicy.new(actor, map).authorize(:delete)
          owner = user_repo.find_by_id!(map.user_id)
          s3_prefix = "#{owner.name}/maps/#{map.mapshot_map_id}/"
          map_repo.delete_by_id(map.id)
          schedule_s3_cleanup(s3_prefix)
          map
        end

        private def find_map(ulid)
          map = map_repo.find_by_ulid(ulid)
          map ? Success(map) : Failure(:not_found)
        end

        private def schedule_s3_cleanup(s3_prefix)
          sqs_client.send_message(
            queue_url: settings.sqs_s3_cleanup_queue_url,
            message_body: s3_prefix
          )
        rescue Aws::SQS::Errors::ServiceError
          # Best effort: the map is already deleted, so a failed enqueue leaves the objects for
          # `rake cleanup:orphaned_maps` to remove when it is run.
        end
      end
    end
  end
end
