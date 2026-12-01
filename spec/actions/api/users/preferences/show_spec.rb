# frozen_string_literal: true

RSpec.describe PastaAtlas::Actions::API::Users::Preferences::Show do
  let(:load_preferences) { instance_double(PastaAtlas::Operations::User::Preferences::Load) }
  let(:authorize_user) { instance_double(PastaAtlas::Operations::User::Authorize) }
  let(:actor_resolver) { instance_double(PastaAtlas::Resolvers::ActorResolver) }
  let(:action) { PastaAtlas::Actions::API::Users::Preferences::Show.new(load_preferences:, authorize_user:, actor_resolver:) }

  let(:user) { double("User", id: 1, name: "wube") }
  let(:preference) { double("UserPreference", timezone: "Asia/Tokyo", locale: "ja", relative_timestamps: true) }

  context "when not logged in" do
    let(:env) { {"rack.session" => {}, :user_name => "wube"} }

    before do
      allow(actor_resolver).to receive(:call).with(nil).and_return(PastaAtlas::Actor::Anonymous[])
      allow(authorize_user).to receive(:call)
        .with(actor: PastaAtlas::Actor::Anonymous[], user_name: "wube", rule: :manage)
        .and_return(Failure(:unauthorized))
    end

    it "returns 401" do
      response = action.call(env)

      expect(response.status).to eq(401)
      expect(response).to conform_to_openapi("GET /api/v1/users/{user_name}/preferences")
    end
  end

  context "when logged in as a different user" do
    let(:other_user) { double("User", id: 2, name: "bob") }
    let(:env) { {"rack.session" => {"user_id" => 2}, :user_name => "wube"} }

    before do
      allow(actor_resolver).to receive(:call).with(2).and_return(PastaAtlas::Actor::SignedIn[user_id: other_user.id])
      allow(authorize_user).to receive(:call)
        .with(actor: PastaAtlas::Actor::SignedIn[user_id: other_user.id], user_name: "wube", rule: :manage)
        .and_return(Failure(:forbidden))
    end

    it "returns 403" do
      response = action.call(env)

      expect(response.status).to eq(403)
      expect(response).to conform_to_openapi("GET /api/v1/users/{user_name}/preferences")
    end
  end

  context "when logged in as the owner" do
    let(:env) { {"rack.session" => {"user_id" => 1}, :user_name => "wube"} }

    before do
      allow(actor_resolver).to receive(:call).with(1).and_return(PastaAtlas::Actor::SignedIn[user_id: user.id])
      allow(authorize_user).to receive(:call)
        .with(actor: PastaAtlas::Actor::SignedIn[user_id: user.id], user_name: "wube", rule: :manage)
        .and_return(Success(user))
      allow(load_preferences).to receive(:call)
        .with(user_id: 1)
        .and_return(Success(preference))
    end

    it "returns 200 with preferences JSON" do
      response = action.call(env)

      expect(response.status).to eq(200)
      expect(response).to conform_to_openapi("GET /api/v1/users/{user_name}/preferences")
      body = JSON.parse(response.body.join)
      expect(body).to include(
        "timezone" => "Asia/Tokyo",
        "locale" => "ja",
        "relative_timestamps" => true
      )
      expect(body["timezone_identifiers"]).to be_an(Array).and include("UTC")
    end
  end
end
