# frozen_string_literal: true

RSpec.describe PastaAtlas::Actions::API::Auth::Current do
  let(:actor) { PastaAtlas::Actor::Anonymous[] }
  let(:actor_resolver) { instance_double(PastaAtlas::Resolvers::ActorResolver, call: actor) }
  let(:find_user) { instance_double(PastaAtlas::Operations::User::FindById) }
  let(:load_profile) { instance_double(PastaAtlas::Operations::User::Profile::Load) }
  let(:load_preferences) { instance_double(PastaAtlas::Operations::User::Preferences::Load) }
  let(:action) do
    PastaAtlas::Actions::API::Auth::Current.new(actor_resolver:, find_user:, load_profile:, load_preferences:)
  end

  describe "the OmniAuth token" do
    let(:env) { {"rack.session" => {}} }

    it "is the token of the session, which the sign-in and linking forms post" do
      response = action.call(env)

      token = JSON.parse(response.body.join)["omniauth_token"]
      sign_in = Rack::MockRequest.env_for("/auth/github", method: "POST", params: {authenticity_token: token})
      # A Rack session reads string and symbol keys alike; the plain Hash standing in for it here does not.
      session = env["rack.session"].transform_keys(&:to_sym)
      expect { OmniAuth::AuthenticityTokenProtection.call(sign_in.merge("rack.session" => session)) }.not_to raise_error
    end

    it "is answered to a signed-in user too" do
      allow(actor_resolver).to receive(:call).and_return(PastaAtlas::Actor::SignedIn[user_id: 42])
      allow(find_user).to receive(:call).with(user_id: 42).and_return(Success(double("User", name: "wube")))
      allow(load_profile).to receive(:call).and_return(Success({display_name: nil, avatar_url: nil}))
      allow(load_preferences).to receive(:call).and_return(Success(double("UserPreference", locale: nil, timezone: nil, relative_timestamps: false)))

      response = action.call({"rack.session" => {"user_id" => 42}})

      expect(JSON.parse(response.body.join)["omniauth_token"]).to be_a(String)
      expect(response).to conform_to_openapi("GET /api/v1/auth/current")
    end
  end

  context "when no user is in session" do
    it "returns 200 with null user and default preferences" do
      response = action.call({})

      expect(response.status).to eq(200)
      expect(response).to conform_to_openapi("GET /api/v1/auth/current")
      body = JSON.parse(response.body.join)
      expect(body["user"]).to be_nil
      expect(body["preferences"]).to include(
        "locale" => nil,
        "timezone" => nil,
        "relative_timestamps" => false
      )
    end
  end

  context "when a user is in session" do
    let(:env) { {"rack.session" => {"user_id" => 42}} }
    let(:actor) { PastaAtlas::Actor::SignedIn[user_id: 42] }
    let(:user) { double("User", name: "wube") }
    let(:preference) do
      double("UserPreference", locale: "ja", timezone: "Asia/Tokyo", relative_timestamps: true)
    end

    before do
      allow(find_user).to receive(:call).with(user_id: 42).and_return(Success(user))
      allow(load_profile).to receive(:call).with(user_id: 42).and_return(Success({display_name: "Wube Ozawa", avatar_url: "https://cdn.example.com/avatars/42/abc.jpg"}))
      allow(load_preferences).to receive(:call).with(user_id: 42).and_return(Success(preference))
    end

    it "returns 200 with user data and preferences" do
      response = action.call(env)

      expect(response.status).to eq(200)
      expect(response).to conform_to_openapi("GET /api/v1/auth/current")
      body = JSON.parse(response.body.join)
      expect(body["user"]).to include(
        "name" => "wube",
        "display_name" => "Wube Ozawa",
        "avatar_url" => "https://cdn.example.com/avatars/42/abc.jpg"
      )
      expect(body["preferences"]).to include(
        "locale" => "ja",
        "timezone" => "Asia/Tokyo",
        "relative_timestamps" => true
      )
    end

    context "when the profile has no display name" do
      before do
        allow(load_profile).to receive(:call).with(user_id: 42).and_return(Success({display_name: nil, avatar_url: nil}))
      end

      it "falls back to the username" do
        response = action.call(env)

        body = JSON.parse(response.body.join)
        expect(body["user"]).to include("display_name" => "wube")
      end
    end

    context "when the profile has no avatar" do
      before do
        allow(load_profile).to receive(:call).with(user_id: 42).and_return(Success({display_name: "Wube", avatar_url: nil}))
      end

      it "returns null avatar_url" do
        response = action.call(env)

        body = JSON.parse(response.body.join)
        expect(body["user"]["avatar_url"]).to be_nil
      end
    end
  end

  context "when the user of the session no longer exists" do
    let(:env) { {"rack.session" => {"user_id" => 999}} }

    it "drops the stale user id from the session" do
      action.call(env)

      expect(env["rack.session"]).not_to have_key("user_id")
    end

    it "returns 200 with null user and default preferences" do
      response = action.call(env)

      expect(response.status).to eq(200)
      expect(response).to conform_to_openapi("GET /api/v1/auth/current")
      body = JSON.parse(response.body.join)
      expect(body["user"]).to be_nil
      expect(body["preferences"]).to include("locale" => nil, "timezone" => nil)
    end
  end

  context "when the user is deleted after the session was resolved" do
    let(:env) { {"rack.session" => {"user_id" => 42}} }
    let(:actor) { PastaAtlas::Actor::SignedIn[user_id: 42] }

    before { allow(find_user).to receive(:call).with(user_id: 42).and_return(Failure(:not_found)) }

    it "drops the user id and answers as signed out" do
      response = action.call(env)

      expect(JSON.parse(response.body.join)["user"]).to be_nil
      expect(env["rack.session"]).not_to have_key("user_id")
    end
  end

  context "when the user is deleted between the lookup and loading the profile" do
    let(:env) { {"rack.session" => {"user_id" => 42}} }
    let(:actor) { PastaAtlas::Actor::SignedIn[user_id: 42] }

    before do
      allow(find_user).to receive(:call).with(user_id: 42).and_return(Success(double("User", name: "wube")))
      allow(load_profile).to receive(:call).with(user_id: 42).and_raise(ROM::TupleCountMismatchError)
    end

    it "drops the user id and answers as signed out" do
      response = action.call(env)

      expect(response.status).to eq(200)
      expect(response).to conform_to_openapi("GET /api/v1/auth/current")
      expect(JSON.parse(response.body.join)["user"]).to be_nil
      expect(env["rack.session"]).not_to have_key("user_id")
    end
  end
end
