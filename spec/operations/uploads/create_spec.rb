# frozen_string_literal: true

RSpec.describe PastaAtlas::Operations::Uploads::Create, :db do
  let(:operation) { Hanami.app["operations.uploads.create"] }
  let(:map_repo) { Hanami.app["repos.map_repo"] }
  let(:generation_repo) { Hanami.app["repos.generation_repo"] }
  let(:s3_client) { Hanami.app["s3.client"] }

  let(:user) { Factory[:user, name: "testuser"] }
  let(:actor) { PastaAtlas::Actor::SignedIn[user_id: user.id] }
  let(:metadata) { {"map_id" => "ae8ec3ab", "unique_id" => "550f41a9", "tick" => 1000} }

  describe "#call" do
    context "when the actor is anonymous" do
      it "returns an unauthorized failure before creating a map" do
        result = operation.call(actor: PastaAtlas::Actor::Anonymous[], metadata:, total_image_count: 5, display_name: "My Map")

        expect(result.failure).to eq(:unauthorized)
        expect(map_repo.find_by_user_and_mapshot_id(user_id: user.id, mapshot_map_id: "ae8ec3ab")).to be_nil
      end
    end

    context "when no generation exists" do
      it "creates a generation and pending upload" do
        result = operation.call(actor:, metadata:, total_image_count: 5, display_name: "My Map")

        expect(result).to be_success
        upload = result.value![:upload]
        expect(upload.status).to eq("pending")
        expect(upload.total_image_count).to eq(5)
      end

      it "records the size of mapshot.json as the metadata bytes" do
        result = operation.call(actor:, metadata:, total_image_count: 5, display_name: "My Map")

        expect(result.value![:upload].metadata_bytes).to eq(metadata.to_json.bytesize)
      end

      it "stores the map name without the whitespace at its edges" do
        operation.call(actor:, metadata:, total_image_count: 5, display_name: "　My Map ")

        expect(map_repo.find_by_user_and_mapshot_id(user_id: user.id, mapshot_map_id: "ae8ec3ab").display_name).to eq("My Map")
      end

      it "rejects a name of whitespace only before creating a map" do
        result = operation.call(actor:, metadata:, total_image_count: 5, display_name: " 　")

        expect(result.failure).to eq([:invalid, "error-map-name-blank"])
        expect(map_repo.find_by_user_and_mapshot_id(user_id: user.id, mapshot_map_id: "ae8ec3ab")).to be_nil
      end
    end

    context "with a configured image count limit" do
      let(:settings) { double("Settings", s3_bucket: Hanami.app["settings"].s3_bucket, max_upload_image_count: 5) }
      let(:operation) { PastaAtlas::Operations::Uploads::Create.new(settings:) }

      it "accepts an upload at the limit" do
        expect(operation.call(actor:, metadata:, total_image_count: 5, display_name: "My Map")).to be_success
      end

      it "rejects an upload above the limit before creating a map" do
        result = operation.call(actor:, metadata:, total_image_count: 6, display_name: "My Map")

        expect(result.failure).to eq([:invalid, "error-too-many-images"])
        expect(map_repo.find_by_user_and_mapshot_id(user_id: user.id, mapshot_map_id: "ae8ec3ab")).to be_nil
      end
    end

    context "when a pending upload already exists for the generation" do
      let(:map) { Factory[:map, user:, mapshot_map_id: "ae8ec3ab"] }
      let(:generation) do
        Factory[:generation,
          map:,
          mapshot_unique_id: "550f41a9",
          tick: 1000,
          metadata_s3_key: "testuser/maps/ae8ec3ab/550f41a9/mapshot.json"]
      end
      let!(:existing_upload) { Factory[:upload, generation:, total_image_count: 3] }

      before { Factory[:upload_event, upload: existing_upload, event_type: "pending"] }

      it "returns the existing upload" do
        result = operation.call(actor:, metadata:, total_image_count: 5, display_name: "My Map")

        expect(result).to be_success
        expect(result.value![:upload].id).to eq(existing_upload.id)
      end
    end

    context "when a complete upload already exists for the generation" do
      let(:map) { Factory[:map, user:, mapshot_map_id: "ae8ec3ab"] }
      let(:generation) do
        Factory[:generation,
          map:,
          mapshot_unique_id: "550f41a9",
          tick: 1000,
          metadata_s3_key: "testuser/maps/ae8ec3ab/550f41a9/mapshot.json"]
      end

      before do
        upload = Factory[:upload, generation:, total_image_count: 5]
        Factory[:upload_event, upload:, event_type: "pending"]
        Factory[:upload_event, upload:, event_type: "complete"]
      end

      it "returns a conflict failure" do
        result = operation.call(actor:, metadata:, total_image_count: 5, display_name: "My Map")

        expect(result).to be_failure
        expect(result.failure).to eq(:conflict)
      end
    end

    context "when S3 write fails" do
      before do
        allow(s3_client).to receive(:put_object)
          .and_raise(Aws::S3::Errors::ServiceError.new(nil, "stub"))
      end

      it "returns an S3 error failure and rolls back the generation" do
        result = operation.call(actor:, metadata:, total_image_count: 5, display_name: "My Map")

        expect(result).to be_failure
        expect(result.failure).to eq(:s3_error)

        map = map_repo.find_by_user_and_mapshot_id(user_id: user.id, mapshot_map_id: metadata["map_id"])
        expect(
          generation_repo.find_with_upload(
            map_id: map.id, mapshot_unique_id: metadata["unique_id"]
          )
        ).to be_nil
      end
    end
  end
end
