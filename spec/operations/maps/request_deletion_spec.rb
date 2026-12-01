# frozen_string_literal: true

require "aws-sdk-sqs"

RSpec.describe PastaAtlas::Operations::Maps::RequestDeletion do
  let(:map_repo) { instance_double(PastaAtlas::Repos::MapRepo) }
  let(:user_repo) { instance_double(PastaAtlas::Repos::UserRepo) }
  let(:settings) { double("Settings", sqs_s3_cleanup_queue_url: "https://sqs.example.com/queue") }
  let(:sqs_client) { instance_double(Aws::SQS::Client) }
  let(:operation) { PastaAtlas::Operations::Maps::RequestDeletion.new(map_repo:, user_repo:, settings:, sqs_client:) }

  let(:owner_user) { double("User", id: 1, name: "alice") }
  let(:owner) { PastaAtlas::Actor::SignedIn[user: owner_user] }
  let(:map) { double("Map", id: 10, ulid: "01MAP1", user_id: 1, mapshot_map_id: "map-abc") }

  before do
    allow(map_repo).to receive(:find_by_ulid).with("01MAP1").and_return(map)
    allow(user_repo).to receive(:find_by_id!).with(1).and_return(owner_user)
    allow(map_repo).to receive(:delete_by_id)
    allow(sqs_client).to receive(:send_message)
  end

  describe "#call" do
    context "when the actor is anonymous" do
      it "returns failure with :unauthorized and deletes nothing" do
        result = operation.call(ulid: "01MAP1", actor: PastaAtlas::Actor::Anonymous[])

        expect(result.failure).to eq(:unauthorized)
        expect(map_repo).not_to have_received(:delete_by_id)
        expect(sqs_client).not_to have_received(:send_message)
      end
    end

    context "when the map is not found" do
      before { allow(map_repo).to receive(:find_by_ulid).with("NOTFOUND").and_return(nil) }

      it "returns failure with :not_found" do
        result = operation.call(ulid: "NOTFOUND", actor: owner)

        expect(result.failure).to eq(:not_found)
      end
    end

    context "when the actor does not own the map" do
      let(:other) { PastaAtlas::Actor::SignedIn[user: double("User", id: 99, name: "mallory")] }

      it "returns failure with :forbidden and deletes nothing" do
        result = operation.call(ulid: "01MAP1", actor: other)

        expect(result.failure).to eq(:forbidden)
        expect(map_repo).not_to have_received(:delete_by_id)
        expect(sqs_client).not_to have_received(:send_message)
      end
    end

    context "when the actor owns the map" do
      it "deletes the map DB record" do
        operation.call(ulid: "01MAP1", actor: owner)

        expect(map_repo).to have_received(:delete_by_id).with(10)
      end

      it "sends an SQS message with the S3 prefix of the owner" do
        operation.call(ulid: "01MAP1", actor: owner)

        expect(sqs_client).to have_received(:send_message).with(
          queue_url: "https://sqs.example.com/queue",
          message_body: "alice/maps/map-abc/"
        )
      end

      it "returns success with the map" do
        result = operation.call(ulid: "01MAP1", actor: owner)

        expect(result.value!).to eq(map)
      end

      context "when SQS send fails" do
        before do
          allow(sqs_client).to receive(:send_message)
            .and_raise(Aws::SQS::Errors::ServiceError.new(nil, "error"))
        end

        it "still returns success" do
          result = operation.call(ulid: "01MAP1", actor: owner)

          expect(result).to be_success
        end

        it "still deletes the DB record" do
          operation.call(ulid: "01MAP1", actor: owner)

          expect(map_repo).to have_received(:delete_by_id).with(10)
        end
      end
    end
  end
end
