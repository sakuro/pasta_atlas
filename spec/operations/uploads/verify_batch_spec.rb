# frozen_string_literal: true

require "aws-sdk-s3"
require "aws-sdk-sqs"

RSpec.describe PastaAtlas::Operations::Uploads::VerifyBatch do
  let(:generation_repo) { instance_double(PastaAtlas::Repos::GenerationRepo) }
  let(:map_repo) { instance_double(PastaAtlas::Repos::MapRepo) }
  let(:upload_repo) { instance_double(PastaAtlas::Repos::UploadRepo) }
  let(:upload_verification_key_repo) { instance_double(PastaAtlas::Repos::UploadVerificationKeyRepo) }
  let(:user_repo) { instance_double(PastaAtlas::Repos::UserRepo) }
  let(:settings) do
    double(
      "Settings",
      s3_bucket: "test-bucket",
      sqs_s3_cleanup_queue_url: "https://sqs.example.com/queue"
    )
  end
  let(:s3_client) { instance_double(Aws::S3::Client) }
  let(:sqs_client) { instance_double(Aws::SQS::Client) }
  let(:operation) do
    PastaAtlas::Operations::Uploads::VerifyBatch.new(
      generation_repo:,
      map_repo:,
      upload_repo:,
      upload_verification_key_repo:,
      user_repo:,
      settings:,
      s3_client:,
      sqs_client:
    )
  end

  let(:upload) { double("Upload", id: 1, generation_id: 10, pending?: true) }
  let(:generation) { double("Generation", id: 10, map_id: 20, mapshot_unique_id: "550f41a9") }
  let(:map) { double("Map", id: 20, user_id: 30, mapshot_map_id: "ae8ec3ab") }
  let(:user) { double("User", id: 30, name: "testuser") }
  let(:actor) { PastaAtlas::Actor::SignedIn[user:] }
  let(:filenames) { ["s0zoom_4/tile_0_0.jpg", "s0zoom_4/tile_0_1.jpg"] }

  before do
    allow(upload_repo).to receive(:find_by_ulid).with("01UPLOAD").and_return(upload)
    allow(generation_repo).to receive(:find_by_id!).with(10).and_return(generation)
    allow(map_repo).to receive(:find_by_id!).with(20).and_return(map)
    allow(user_repo).to receive(:find_by_id!).with(30).and_return(user)
  end

  describe "#call" do
    context "when the upload does not exist" do
      before { allow(upload_repo).to receive(:find_by_ulid).with("01UPLOAD").and_return(nil) }

      it "returns a not_found failure" do
        expect(operation.call(ulid: "01UPLOAD", filenames:, actor:).failure).to eq(:not_found)
      end
    end

    context "when the upload belongs to another user" do
      let(:other) { PastaAtlas::Actor::SignedIn[user: double("User", id: 99)] }

      before { allow(s3_client).to receive(:head_object) }

      it "returns a not_found failure without checking the files" do
        expect(operation.call(ulid: "01UPLOAD", filenames:, actor: other).failure).to eq(:not_found)
        expect(s3_client).not_to have_received(:head_object)
      end

      it "returns a not_found failure for an upload that is not pending, without telling its state" do
        allow(upload).to receive(:pending?).and_return(false)

        expect(operation.call(ulid: "01UPLOAD", filenames:, actor: other).failure).to eq(:not_found)
      end
    end

    context "when the actor is anonymous" do
      it "returns a not_found failure" do
        expect(operation.call(ulid: "01UPLOAD", filenames:, actor: PastaAtlas::Actor::Anonymous[]).failure).to eq(:not_found)
      end
    end

    context "when all files exist in S3" do
      let(:head_response) { double("HeadResponse", content_length: 1024) }

      before do
        allow(s3_client).to receive(:head_object).and_return(head_response)
        allow(upload_verification_key_repo).to receive(:mark_verified_batch)
      end

      it "returns verified_bytes for the batch" do
        result = operation.call(ulid: "01UPLOAD", filenames:, actor:)

        expect(result).to be_success
        expect(result.value!).to eq({verified_bytes: 2048})
      end

      it "marks keys as verified" do
        operation.call(ulid: "01UPLOAD", filenames:, actor:)

        expect(upload_verification_key_repo).to have_received(:mark_verified_batch).with(
          upload_id: 1,
          results: [
            {s3_key: "testuser/maps/ae8ec3ab/550f41a9/s0zoom_4/tile_0_0.jpg", size_bytes: 1024},
            {s3_key: "testuser/maps/ae8ec3ab/550f41a9/s0zoom_4/tile_0_1.jpg", size_bytes: 1024}
          ]
        )
      end
    end

    context "when the upload is not pending" do
      let(:upload) { double("Upload", id: 1, generation_id: 10, pending?: false) }

      before do
        allow(s3_client).to receive(:head_object)
        allow(upload_verification_key_repo).to receive(:mark_verified_batch)
      end

      it "returns an unprocessable_entity failure" do
        result = operation.call(ulid: "01UPLOAD", filenames:, actor:)

        expect(result).to be_failure
        expect(result.failure).to eq(:unprocessable_entity)
      end

      it "does not check the files or mark keys" do
        operation.call(ulid: "01UPLOAD", filenames:, actor:)

        expect(s3_client).not_to have_received(:head_object)
        expect(upload_verification_key_repo).not_to have_received(:mark_verified_batch)
      end
    end

    context "when S3 raises an unexpected error" do
      before do
        allow(s3_client).to receive(:head_object)
          .and_raise(Aws::S3::Errors::ServiceError.new(nil, "Service Unavailable"))
        allow(generation_repo).to receive(:delete_by_id)
      end

      it "propagates the exception" do
        expect { operation.call(ulid: "01UPLOAD", filenames:, actor:) }.to raise_error(Aws::S3::Errors::ServiceError)
      end

      it "does not delete the generation" do
        begin
          operation.call(ulid: "01UPLOAD", filenames:, actor:)
        rescue Aws::S3::Errors::ServiceError
          nil
        end

        expect(generation_repo).not_to have_received(:delete_by_id)
      end
    end

    context "when some files are missing in S3" do
      before do
        allow(s3_client).to receive(:head_object)
          .with(bucket: "test-bucket", key: "testuser/maps/ae8ec3ab/550f41a9/s0zoom_4/tile_0_0.jpg")
          .and_return(double("HeadResponse", content_length: 1024))
        allow(s3_client).to receive(:head_object)
          .with(bucket: "test-bucket", key: "testuser/maps/ae8ec3ab/550f41a9/s0zoom_4/tile_0_1.jpg")
          .and_raise(Aws::S3::Errors::NotFound.new(nil, "Not Found"))
        allow(sqs_client).to receive(:send_message)
        allow(generation_repo).to receive(:delete_by_id)
      end

      it "returns a verification_failed failure" do
        result = operation.call(ulid: "01UPLOAD", filenames:, actor:)

        expect(result).to be_failure
        expect(result.failure).to eq(:verification_failed)
      end

      it "schedules S3 cleanup before deleting the generation" do
        delete_order = []
        allow(sqs_client).to receive(:send_message) { delete_order << :sqs }
        allow(generation_repo).to receive(:delete_by_id) { delete_order << :db }

        operation.call(ulid: "01UPLOAD", filenames:, actor:)

        expect(delete_order).to eq(%i[sqs db])
      end

      it "schedules S3 cleanup with the generation prefix" do
        operation.call(ulid: "01UPLOAD", filenames:, actor:)

        expect(sqs_client).to have_received(:send_message).with(
          queue_url: "https://sqs.example.com/queue",
          message_body: "testuser/maps/ae8ec3ab/550f41a9/"
        )
      end

      it "deletes the generation from DB" do
        operation.call(ulid: "01UPLOAD", filenames:, actor:)

        expect(generation_repo).to have_received(:delete_by_id).with(10)
      end

      context "when SQS send fails" do
        before do
          allow(sqs_client).to receive(:send_message)
            .and_raise(Aws::SQS::Errors::ServiceError.new(nil, "error"))
        end

        it "returns an sqs_error failure" do
          result = operation.call(ulid: "01UPLOAD", filenames:, actor:)

          expect(result).to be_failure
          expect(result.failure).to eq(:sqs_error)
        end

        it "does not delete the generation" do
          operation.call(ulid: "01UPLOAD", filenames:, actor:)

          expect(generation_repo).not_to have_received(:delete_by_id)
        end
      end
    end
  end
end
