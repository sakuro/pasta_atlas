# frozen_string_literal: true

RSpec.describe PastaAtlas::Actions::API::Maps::UpdateName do
  let(:update_map_name) { instance_double(PastaAtlas::Operations::Maps::UpdateName) }
  let(:actor) { PastaAtlas::Actor::SignedIn[user_id: 1] }
  let(:actor_resolver) { instance_double(PastaAtlas::Resolvers::ActorResolver, call: actor) }
  let(:action) { PastaAtlas::Actions::API::Maps::UpdateName.new(actor_resolver:, update_map_name:) }

  let(:env) { {"rack.session" => {"user_id" => 1}, :ulid => "01MAP", :display_name => "  renamed  "} }

  context "when the map is renamed" do
    before do
      allow(update_map_name).to receive(:call)
        .with(ulid: "01MAP", display_name: "  renamed  ", actor:)
        .and_return(Success(double("Map", display_name: "renamed")))
    end

    it "returns 200 with the new display name" do
      response = action.call(env)

      expect(response.status).to eq(200)
      expect(JSON.parse(response.body.join)).to eq("display_name" => "renamed")
      expect(response).to conform_to_openapi("PATCH /api/v1/maps/{ulid}/name")
    end
  end

  context "when the name is rejected" do
    before do
      allow(update_map_name).to receive(:call).and_return(Failure([:invalid, "error-map-name-too-long"]))
    end

    it "returns 422 with the error key" do
      response = action.call(env)

      expect(response.status).to eq(422)
      expect(JSON.parse(response.body.join)).to eq("error" => "error-map-name-too-long")
      expect(response).to conform_to_openapi("PATCH /api/v1/maps/{ulid}/name")
    end
  end

  context "when the actor is not signed in" do
    before { allow(update_map_name).to receive(:call).and_return(Failure(:unauthorized)) }

    it "returns 401" do
      response = action.call(env)

      expect(response.status).to eq(401)
      expect(response).to conform_to_openapi("PATCH /api/v1/maps/{ulid}/name")
    end
  end

  context "when the user may not rename the map" do
    before { allow(update_map_name).to receive(:call).and_return(Failure(:forbidden)) }

    it "returns 403" do
      response = action.call(env)

      expect(response.status).to eq(403)
      expect(response).to conform_to_openapi("PATCH /api/v1/maps/{ulid}/name")
    end
  end

  context "when the map does not exist" do
    before { allow(update_map_name).to receive(:call).and_return(Failure(:not_found)) }

    it "returns 404" do
      response = action.call(env)

      expect(response.status).to eq(404)
      expect(response).to conform_to_openapi("PATCH /api/v1/maps/{ulid}/name")
    end
  end

  [["Nauvis"], 123].each do |display_name|
    context "when display_name is #{display_name.inspect}" do
      let(:env) { {"rack.session" => {"user_id" => 1}, :ulid => "01MAP", :display_name => display_name} }

      before { allow(update_map_name).to receive(:call) }

      it "returns 400 without renaming the map" do
        response = action.call(env)

        expect(response.status).to eq(400)
        expect(response).to conform_to_openapi("PATCH /api/v1/maps/{ulid}/name")
        expect(update_map_name).not_to have_received(:call)
      end
    end
  end
end
