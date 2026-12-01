# frozen_string_literal: true

RSpec.describe PastaAtlas::Actions::API::Users::Show do
  let(:authorize_user) { instance_double(PastaAtlas::Operations::User::Authorize) }
  let(:actor) { PastaAtlas::Actor::Anonymous[] }
  let(:actor_resolver) { instance_double(PastaAtlas::Resolvers::ActorResolver, call: actor) }
  let(:load_profile) { instance_double(PastaAtlas::Operations::User::Profile::Load) }
  let(:action) { PastaAtlas::Actions::API::Users::Show.new(actor_resolver:, authorize_user:, load_profile:) }

  let(:user) { double("User", id: 1, name: "wube", public_profile?: true) }

  before do
    allow(load_profile).to receive(:call).with(user_id: 1).and_return(Success({display_name: "Wube", avatar_url: nil}))
  end

  context "when the user is found" do
    before { allow(authorize_user).to receive(:call).with(actor:, user_name: "wube", rule: :view).and_return(Success(user)) }

    it "returns 200 with user data" do
      response = action.call({user_name: "wube"})

      expect(response.status).to eq(200)
      expect(response).to conform_to_openapi("GET /api/v1/users/{user_name}")
      body = JSON.parse(response.body.join, symbolize_names: true)
      expect(body[:user][:name]).to eq("wube")
      expect(body[:user][:display_name]).to eq("Wube")
      expect(body[:user][:avatar_url]).to be_nil
      expect(body[:permissions]).to eq(manage: false)
    end

    context "when the user views their own page" do
      let(:actor) { PastaAtlas::Actor::SignedIn[user_id: 1] }

      it "tells them that the user may be managed" do
        response = action.call({user_name: "wube"})

        expect(JSON.parse(response.body.join, symbolize_names: true)[:permissions]).to eq(manage: true)
      end
    end
  end

  context "when the user is a system account" do
    before { allow(authorize_user).to receive(:call).with(actor:, user_name: "compilatron", rule: :view).and_return(Failure(:not_found)) }

    it "returns 404" do
      response = action.call({user_name: "compilatron"})

      expect(response.status).to eq(404)
      expect(response).to conform_to_openapi("GET /api/v1/users/{user_name}")
    end
  end

  context "when the user does not exist" do
    before { allow(authorize_user).to receive(:call).with(actor:, user_name: "nobody", rule: :view).and_return(Failure(:not_found)) }

    it "returns 404" do
      response = action.call({user_name: "nobody"})

      expect(response.status).to eq(404)
      expect(response).to conform_to_openapi("GET /api/v1/users/{user_name}")
    end
  end
end
