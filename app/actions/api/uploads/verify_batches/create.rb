# frozen_string_literal: true

module PastaAtlas
  module Actions
    module API
      module Uploads
        module VerifyBatches
          class Create < PastaAtlas::Action
            include Deps["operations.uploads.verify_batch"]

            contract do
              params do
                required(:ulid).filled(:string)
                required(:filenames).array(:string)
              end

              rule(:filenames) do
                key.failure("must not be empty") if values[:filenames].empty?
                key.failure("too many filenames") if values[:filenames].length > 200
              end
            end

            def handle(request, response)
              halt :bad_request unless request.params.valid?

              result = verify_batch.call(
                ulid: request.params[:ulid],
                filenames: request.params[:filenames],
                actor: current_actor(request)
              )

              case result
              in Success({verified_bytes:})
                json_response(response, {verified_bytes:})
              in Failure(:verification_failed)
                json_response(response, {error: "verification_failed"}, status: 422)
              in Failure(:unprocessable_entity)
                json_response(response, {error: "not_pending"}, status: 422)
              in Failure(:sqs_error)
                halt :internal_server_error
              in Failure(Symbol => status)
                halt status
              end
            end
          end
        end
      end
    end
  end
end
