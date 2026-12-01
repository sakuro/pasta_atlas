# frozen_string_literal: true

RSpec.describe PastaAtlas::Actions::API::Users::Profile::Show do
  let(:load_profile) { instance_double(PastaAtlas::Operations::User::Profile::Load) }
  let(:authorize_user) { instance_double(PastaAtlas::Operations::User::Authorize) }
  let(:actor_resolver) { instance_double(PastaAtlas::Resolvers::ActorResolver) }
  let(:action) { PastaAtlas::Actions::API::Users::Profile::Show.new(load_profile:, authorize_user:, actor_resolver:) }

  let(:user) { double("User", id: 1, name: "wube") }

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
      expect(response).to conform_to_openapi("GET /api/v1/users/{user_name}/profile")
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
      expect(response).to conform_to_openapi("GET /api/v1/users/{user_name}/profile")
    end
  end

  context "when logged in as the owner" do
    let(:env) { {"rack.session" => {"user_id" => 1}, :user_name => "wube"} }

    before do
      allow(actor_resolver).to receive(:call).with(1).and_return(PastaAtlas::Actor::SignedIn[user_id: user.id])
      allow(authorize_user).to receive(:call)
        .with(actor: PastaAtlas::Actor::SignedIn[user_id: user.id], user_name: "wube", rule: :manage)
        .and_return(Success(user))
      allow(load_profile).to receive(:call)
        .with(user_id: 1)
        .and_return(Success({display_name: "Wube", avatar_url: "https://cdn.example.com/avatar.png"}))
    end

    it "returns 200 with profile JSON" do
      response = action.call(env)

      expect(response.status).to eq(200)
      expect(response).to conform_to_openapi("GET /api/v1/users/{user_name}/profile")
      body = JSON.parse(response.body.join)
      expect(body).to include(
        "user_name" => "wube",
        "display_name" => "Wube",
        "avatar_url" => "https://cdn.example.com/avatar.png"
      )
    end

    context "when the user has no display name or avatar" do
      before do
        allow(load_profile).to receive(:call)
          .with(user_id: 1)
          .and_return(Success({display_name: nil, avatar_url: nil}))
      end

      it "returns nil values" do
        response = action.call(env)

        expect(response.status).to eq(200)
        expect(response).to conform_to_openapi("GET /api/v1/users/{user_name}/profile")
        body = JSON.parse(response.body.join)
        expect(body).to include("display_name" => nil, "avatar_url" => nil)
      end
    end
  end
end
