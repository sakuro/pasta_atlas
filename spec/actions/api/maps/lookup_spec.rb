# frozen_string_literal: true

RSpec.describe PastaAtlas::Actions::API::Maps::Lookup do
  let(:find_map) { instance_double(PastaAtlas::Operations::Maps::FindByMapshotId) }
  let(:actor) { PastaAtlas::Actor::SignedIn[user: double("User", id: 1)] }
  let(:actor_resolver) { instance_double(PastaAtlas::Resolvers::ActorResolver, call: actor) }
  let(:action) { PastaAtlas::Actions::API::Maps::Lookup.new(actor_resolver:, find_map:) }

  let(:request_env) { {"rack.session" => {"user_id" => 1}, :mapshot_map_id => "ae8ec3ab"} }

  context "when the map is found" do
    before do
      allow(find_map).to receive(:call)
        .with(actor:, mapshot_map_id: "ae8ec3ab")
        .and_return(Success(double("Map", display_name: "My Custom Map")))
    end

    it "returns 200 with the display name of the map" do
      response = action.call(request_env)

      expect(response.status).to eq(200)
      expect(JSON.parse(response.body.join)).to include("display_name" => "My Custom Map")
      expect(response).to conform_to_openapi("GET /api/v1/maps/lookup")
    end
  end

  {unauthorized: 401, not_found: 404}.each do |failure, status|
    context "when the operation fails with #{failure.inspect}" do
      before { allow(find_map).to receive(:call).and_return(Failure(failure)) }

      it "returns #{status}" do
        response = action.call(request_env)

        expect(response.status).to eq(status)
        expect(response).to conform_to_openapi("GET /api/v1/maps/lookup")
      end
    end
  end
end
