# frozen_string_literal: true

RSpec.describe PastaAtlas::Actions::API::Users::Maps::Index do
  let(:authorize_user) { instance_double(PastaAtlas::Operations::User::Authorize) }
  let(:actor) { PastaAtlas::Actor::Anonymous[] }
  let(:actor_resolver) { instance_double(PastaAtlas::Resolvers::ActorResolver, call: actor) }
  let(:list_recent_maps) { instance_double(PastaAtlas::Operations::Maps::ListRecentByUser) }
  let(:action) { PastaAtlas::Actions::API::Users::Maps::Index.new(actor_resolver:, authorize_user:, list_recent_maps:) }

  let(:user) { double("User", id: 1, name: "wube", public_profile?: true) }
  let(:user_info) { PastaAtlas::Values::UserInfo[name: "wube", display_name: "Wube", avatar_url: nil] }
  let(:map_info) do
    PastaAtlas::Values::MapInfo[
      ulid: "01MAP1",
      display_name: "Map 1",
      user_info:,
      thumbnail_url: "https://cdn.example.com/thumb.jpg",
      metadata_url: "https://cdn.example.com/mapshot.json",
      updated_at: Time.new(2024, 1, 1, 0, 0, 0, "+00:00")
    ]
  end

  context "when the user does not exist" do
    let(:env) { {"rack.session" => {}, :user_name => "nobody"} }

    before { allow(authorize_user).to receive(:call).with(actor:, user_name: "nobody", rule: :view).and_return(Failure(:not_found)) }

    it "returns 404" do
      response = action.call(env)

      expect(response.status).to eq(404)
      expect(response).to conform_to_openapi("GET /api/v1/users/{user_name}/maps")
    end
  end

  context "when the requested user is a system account" do
    let(:env) { {"rack.session" => {}, :user_name => "compilatron"} }

    before { allow(authorize_user).to receive(:call).with(actor:, user_name: "compilatron", rule: :view).and_return(Failure(:not_found)) }

    it "returns 404" do
      response = action.call(env)

      expect(response.status).to eq(404)
      expect(response).to conform_to_openapi("GET /api/v1/users/{user_name}/maps")
    end
  end

  context "when the user exists" do
    let(:env) { {"rack.session" => {}, :user_name => "wube"} }

    before do
      allow(authorize_user).to receive(:call).with(actor:, user_name: "wube", rule: :view).and_return(Success(user))
      allow(list_recent_maps).to receive(:call).with(user_id: 1).and_return(Success([map_info]))
    end

    it "returns 200 with maps JSON" do
      response = action.call(env)

      expect(response.status).to eq(200)
      body = JSON.parse(response.body.join)
      expect(body["maps"].length).to eq(1)
      expect(body["maps"].first).to include(
        "ulid" => "01MAP1",
        "display_name" => "Map 1",
        "user_name" => "wube",
        "author_display_name" => "Wube"
      )
      expect(response).to conform_to_openapi("GET /api/v1/users/{user_name}/maps")
    end

    context "when the user has no maps" do
      before { allow(list_recent_maps).to receive(:call).with(user_id: 1).and_return(Success([])) }

      it "returns an empty maps array" do
        response = action.call(env)

        body = JSON.parse(response.body.join)
        expect(body["maps"]).to eq([])
        expect(response).to conform_to_openapi("GET /api/v1/users/{user_name}/maps")
      end
    end
  end
end
