# frozen_string_literal: true

RSpec.describe PastaAtlas::Actions::API::Uploads::VerifyBatches::Create do
  let(:verify_batch) { instance_double(PastaAtlas::Operations::Uploads::VerifyBatch) }
  let(:actor) { PastaAtlas::Actor::SignedIn[user: double("User", id: 1)] }
  let(:actor_resolver) { instance_double(PastaAtlas::Resolvers::ActorResolver, call: actor) }
  let(:action) { PastaAtlas::Actions::API::Uploads::VerifyBatches::Create.new(actor_resolver:, verify_batch:) }

  let(:filenames) { ["s0zoom_4/tile_0_0.jpg"] }
  let(:request_env) { {"rack.session" => {"user_id" => 1}, :ulid => "01UPLOAD", :filenames => filenames} }

  before { allow(verify_batch).to receive(:call) }

  context "when the batch is verified" do
    before { allow(verify_batch).to receive(:call).and_return(Success({verified_bytes: 1024})) }

    it "returns 200 with the bytes of the batch" do
      response = action.call(request_env)

      expect(response.status).to eq(200)
      expect(response).to conform_to_openapi("POST /api/v1/uploads/{ulid}/verify_batch")
      expect(JSON.parse(response.body.join)).to eq({"verified_bytes" => 1024})
    end
  end

  it "passes the upload ulid, the filenames and the actor to the operation" do
    allow(verify_batch).to receive(:call).and_return(Success({verified_bytes: 0}))

    action.call(request_env)

    expect(verify_batch).to have_received(:call).with(ulid: "01UPLOAD", filenames:, actor:)
  end

  context "when the upload does not exist or is not the own upload" do
    before { allow(verify_batch).to receive(:call).and_return(Failure(:not_found)) }

    it "returns 404" do
      response = action.call(request_env)

      expect(response.status).to eq(404)
      expect(response).to conform_to_openapi("POST /api/v1/uploads/{ulid}/verify_batch")
    end
  end

  context "when filenames is empty" do
    let(:filenames) { [] }

    it "returns 400 without calling the operation" do
      response = action.call(request_env)

      expect(response.status).to eq(400)
      expect(response).to conform_to_openapi("POST /api/v1/uploads/{ulid}/verify_batch")
      expect(verify_batch).not_to have_received(:call)
    end
  end

  context "when there are more than 200 filenames" do
    let(:filenames) { Array.new(201) {|i| "s0zoom_4/tile_#{i}_0.jpg" } }

    it "returns 400 without calling the operation" do
      response = action.call(request_env)

      expect(response.status).to eq(400)
      expect(response).to conform_to_openapi("POST /api/v1/uploads/{ulid}/verify_batch")
      expect(verify_batch).not_to have_received(:call)
    end
  end

  context "when an object is missing" do
    before { allow(verify_batch).to receive(:call).and_return(Failure(:verification_failed)) }

    it "returns 422 with verification_failed" do
      response = action.call(request_env)

      expect(response.status).to eq(422)
      expect(response).to conform_to_openapi("POST /api/v1/uploads/{ulid}/verify_batch")
      expect(JSON.parse(response.body.join)).to eq({"error" => "verification_failed"})
    end
  end

  context "when the upload is not pending" do
    before { allow(verify_batch).to receive(:call).and_return(Failure(:unprocessable_entity)) }

    it "returns 422 with not_pending" do
      response = action.call(request_env)

      expect(response.status).to eq(422)
      expect(response).to conform_to_openapi("POST /api/v1/uploads/{ulid}/verify_batch")
      expect(JSON.parse(response.body.join)).to eq({"error" => "not_pending"})
    end
  end

  context "when the cleanup message cannot be queued" do
    before { allow(verify_batch).to receive(:call).and_return(Failure(:sqs_error)) }

    it "returns 500" do
      response = action.call(request_env)

      expect(response.status).to eq(500)
      expect(response).to conform_to_openapi("POST /api/v1/uploads/{ulid}/verify_batch")
    end
  end
end
