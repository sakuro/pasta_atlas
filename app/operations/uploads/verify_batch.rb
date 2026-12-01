# frozen_string_literal: true

require "concurrent"

module PastaAtlas
  module Operations
    module Uploads
      class VerifyBatch < PastaAtlas::Operation
        include Deps[
          "repos.generation_repo",
          "repos.map_repo",
          "repos.upload_repo",
          "repos.upload_verification_key_repo",
          "repos.user_repo",
          "settings",
          s3_client: "s3.client",
          sqs_client: "sqs.client"
        ]

        CONCURRENCY = 20
        private_constant :CONCURRENCY

        def call(ulid:, filenames:, actor:)
          upload = step find_upload(ulid)
          generation = generation_repo.find_by_id!(upload.generation_id)
          map = map_repo.find_by_id!(generation.map_id)
          step Policies::UploadPolicy.new(actor, upload:, map:).authorize(:update)
          step Failure(:unprocessable_entity) unless upload.pending?

          user = user_repo.find_by_id!(map.user_id)
          prefix = "#{user.name}/maps/#{map.mapshot_map_id}/#{generation.mapshot_unique_id}/"

          s3_keys = filenames.map {|f| "#{prefix}#{f}" }
          results = head_objects(s3_keys)

          if results.any?(&:nil?)
            step schedule_s3_cleanup(prefix)
            generation_repo.delete_by_id(generation.id)
            step Failure(:verification_failed)
          end

          upload_verification_key_repo.mark_verified_batch(upload_id: upload.id, results:)
          # Unlike the storage size of the generation, this counts every object of the batch,
          # including retried and unissued ones.
          {verified_bytes: results.sum {|r| r[:size_bytes] }}
        end

        private def find_upload(ulid)
          upload = upload_repo.find_by_ulid(ulid)
          upload ? Success(upload) : Failure(:not_found)
        end

        private def schedule_s3_cleanup(s3_prefix)
          sqs_client.send_message(
            queue_url: settings.sqs_s3_cleanup_queue_url,
            message_body: s3_prefix
          )
          Success()
        rescue Aws::SQS::Errors::ServiceError
          Failure(:sqs_error)
        end

        private def head_objects(keys)
          keys.each_slice(CONCURRENCY).flat_map do |slice|
            futures = slice.map {|key| Concurrent::Future.execute { head_object(key) } }
            futures.map(&:value!)
          end
        end

        private def head_object(key)
          response = s3_client.head_object(bucket: settings.s3_bucket, key:)
          {s3_key: key, size_bytes: response.content_length}
        rescue Aws::S3::Errors::NotFound, Aws::S3::Errors::NoSuchKey
          nil
        end
      end
    end
  end
end
