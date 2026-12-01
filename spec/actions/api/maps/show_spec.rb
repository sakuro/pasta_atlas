# frozen_string_literal: true

RSpec.describe PastaAtlas::Actions::API::Maps::Show do
  let(:show_map) { instance_double(PastaAtlas::Operations::Maps::Show) }
  let(:actor) { PastaAtlas::Actor::Anonymous[] }
  let(:actor_resolver) { instance_double(PastaAtlas::Resolvers::ActorResolver, call: actor) }
  let(:action) { PastaAtlas::Actions::API::Maps::Show.new(actor_resolver:, show_map:) }

  let(:action_params) { {ulid: "01MAP"} }

  context "when the map is found" do
    let(:updated_at) { Time.new(2024, 1, 15, 12, 0, 0, "+00:00") }
    let(:map) { double("Map", ulid: "01MAP", display_name: "my-save") }
    let(:owner) { PastaAtlas::Values::UserInfo[name: "wube", display_name: "Wube", avatar_url: nil] }
    let(:generations) { [{ulid: "01GEN", tick: 1000, metadata_url: "https://cdn.example.com/ae8ec3ab/550f41a9/mapshot.json"}] }

    before do
      allow(show_map).to receive(:call).and_return(
        Success({map:, owner:, updated_at:, generations:, permissions: {rename: false, delete: false}})
      )
    end

    it "passes the actor to the operation" do
      action.call(action_params)

      expect(show_map).to have_received(:call).with(ulid: "01MAP", actor:)
    end

    it "returns 200 with map data" do
      response = action.call(action_params)

      expect(response.status).to eq(200)
      body = JSON.parse(response.body.join)
      expect(body).to include(
        "ulid" => "01MAP",
        "display_name" => "my-save",
        "updated_at" => "2024-01-15T12:00:00+00:00"
      )
      expect(body["owner"]).to include(
        "name" => "wube",
        "display_name" => "Wube",
        "avatar_url" => nil
      )
      expect(body["generations"].first).to include(
        "ulid" => "01GEN",
        "tick" => 1000
      )
      expect(body["generations"].first["metadata_url"]).to end_with("ae8ec3ab/550f41a9/mapshot.json")
      expect(body["permissions"]).to eq("rename" => false, "delete" => false)
      expect(response).to conform_to_openapi("GET /api/v1/maps/{ulid}")
    end
  end

  context "when the map is not found" do
    before { allow(show_map).to receive(:call).and_return(Failure(:not_found)) }

    it "returns 404" do
      response = action.call(action_params)

      expect(response.status).to eq(404)
      expect(response).to conform_to_openapi("GET /api/v1/maps/{ulid}")
    end
  end
end
