# frozen_string_literal: true

RSpec.describe PastaAtlas::Actions::API::Maps::DeletionRequests::Create do
  let(:request_deletion) { instance_double(PastaAtlas::Operations::Maps::RequestDeletion) }
  let(:actor) { PastaAtlas::Actor::SignedIn[user: double("User", id: 1)] }
  let(:actor_resolver) { instance_double(PastaAtlas::Resolvers::ActorResolver, call: actor) }
  let(:action) { PastaAtlas::Actions::API::Maps::DeletionRequests::Create.new(actor_resolver:, request_deletion:) }

  let(:action_params) { {"rack.session" => {"user_id" => 1}, :ulid => "01MAP"} }

  context "when the deletion request succeeds" do
    before do
      allow(request_deletion).to receive(:call).with(ulid: "01MAP", actor:).and_return(Success(double("Map")))
    end

    it "redirects to /" do
      response = action.call(action_params)

      expect(response.status).to eq(302)
      expect(response.headers["Location"]).to eq("/")
      expect(response).to conform_to_openapi("POST /api/v1/maps/{ulid}/deletion_requests")
    end
  end

  {unauthorized: 401, forbidden: 403, not_found: 404}.each do |failure, status|
    context "when the operation fails with #{failure.inspect}" do
      before { allow(request_deletion).to receive(:call).and_return(Failure(failure)) }

      it "returns #{status}" do
        response = action.call(action_params)

        expect(response.status).to eq(status)
        expect(response).to conform_to_openapi("POST /api/v1/maps/{ulid}/deletion_requests")
      end
    end
  end
end
