# frozen_string_literal: true

RSpec.describe PastaAtlas::Actions::API::Users::Preferences::Update do
  let(:authorize_user) { instance_double(PastaAtlas::Operations::User::Authorize) }
  let(:update_preferences) { instance_double(PastaAtlas::Operations::User::Preferences::Update) }
  let(:actor_resolver) { instance_double(PastaAtlas::Resolvers::ActorResolver) }
  let(:action) { PastaAtlas::Actions::API::Users::Preferences::Update.new(authorize_user:, update_preferences:, actor_resolver:) }

  let(:user) { double("User", id: 1, name: "wube") }

  context "when not logged in" do
    let(:env) { {"rack.session" => {}, :user_name => "wube", :relative_timestamps => false} }

    before do
      allow(actor_resolver).to receive(:call).with(nil).and_return(PastaAtlas::Actor::Anonymous[])
      allow(authorize_user).to receive(:call)
        .with(actor: PastaAtlas::Actor::Anonymous[], user_name: "wube", rule: :manage)
        .and_return(Failure(:unauthorized))
    end

    it "returns 401" do
      response = action.call(env)

      expect(response.status).to eq(401)
      expect(response).to conform_to_openapi("PATCH /api/v1/users/{user_name}/preferences")
    end
  end

  context "when logged in as a different user" do
    let(:other_user) { double("User", id: 1, name: "bob") }
    let(:env) { {"rack.session" => {"user_id" => 1}, :user_name => "wube", :relative_timestamps => false} }

    before do
      allow(actor_resolver).to receive(:call).with(1).and_return(PastaAtlas::Actor::SignedIn[user_id: other_user.id])
      allow(authorize_user).to receive(:call)
        .with(actor: PastaAtlas::Actor::SignedIn[user_id: other_user.id], user_name: "wube", rule: :manage)
        .and_return(Failure(:forbidden))
    end

    it "returns 403" do
      response = action.call(env)

      expect(response.status).to eq(403)
      expect(response).to conform_to_openapi("PATCH /api/v1/users/{user_name}/preferences")
    end
  end

  context "when logged in" do
    let(:env) do
      {"rack.session" => {"user_id" => 1}, :user_name => "wube", :timezone => "Asia/Tokyo", :locale => "ja", :relative_timestamps => true}
    end

    before do
      allow(actor_resolver).to receive(:call).with(1).and_return(PastaAtlas::Actor::SignedIn[user_id: user.id])
      allow(authorize_user).to receive(:call)
        .with(actor: PastaAtlas::Actor::SignedIn[user_id: user.id], user_name: "wube", rule: :manage)
        .and_return(Success(user))
      allow(update_preferences).to receive(:call)
        .with(user:, timezone: "Asia/Tokyo", locale: "ja", relative_timestamps: true)
        .and_return(Success({user:, locale: "ja"}))
    end

    it "returns 200 with locale" do
      response = action.call(env)

      expect(response.status).to eq(200)
      expect(response).to conform_to_openapi("PATCH /api/v1/users/{user_name}/preferences")
      body = JSON.parse(response.body.join)
      expect(body["locale"]).to eq("ja")
    end

    it "returns 400 when relative_timestamps is missing" do
      response = action.call(env.except(:relative_timestamps))

      expect(response.status).to eq(400)
      expect(response).to conform_to_openapi("PATCH /api/v1/users/{user_name}/preferences")
    end

    it "returns 400 when relative_timestamps is not a boolean" do
      response = action.call(env.merge(relative_timestamps: "true"))

      expect(response.status).to eq(400)
      expect(response).to conform_to_openapi("PATCH /api/v1/users/{user_name}/preferences")
    end

    it "returns 400 when timezone is neither a string nor null" do
      response = action.call(env.merge(timezone: 9))

      expect(response.status).to eq(400)
      expect(response).to conform_to_openapi("PATCH /api/v1/users/{user_name}/preferences")
    end
  end
end
