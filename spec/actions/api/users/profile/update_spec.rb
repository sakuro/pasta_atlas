# frozen_string_literal: true

RSpec.describe PastaAtlas::Actions::API::Users::Profile::Update do
  let(:authorize_user) { instance_double(PastaAtlas::Operations::User::Authorize) }
  let(:update_profile) { instance_double(PastaAtlas::Operations::User::Profile::Update) }
  let(:load_profile) { instance_double(PastaAtlas::Operations::User::Profile::Load) }
  let(:actor_resolver) { instance_double(PastaAtlas::Resolvers::ActorResolver) }
  let(:action) { PastaAtlas::Actions::API::Users::Profile::Update.new(authorize_user:, load_profile:, update_profile:, actor_resolver:) }

  let(:user) { double("User", id: 1, name: "wube") }

  before do
    allow(load_profile).to receive(:call).with(user_id: 1)
      .and_return(Success({display_name: "Wube", avatar_url: nil}))
  end

  context "when not logged in" do
    let(:env) { {"rack.session" => {}, :user_name => "wube", :display_name => "Wube"} }

    before do
      allow(actor_resolver).to receive(:call).with(nil).and_return(PastaAtlas::Actor::Anonymous[])
      allow(authorize_user).to receive(:call)
        .with(actor: PastaAtlas::Actor::Anonymous[], user_name: "wube", rule: :manage)
        .and_return(Failure(:unauthorized))
    end

    it "returns 401" do
      response = action.call(env)

      expect(response.status).to eq(401)
      expect(response).to conform_to_openapi("PATCH /api/v1/users/{user_name}/profile")
    end
  end

  context "when logged in as a different user" do
    let(:other_user) { double("User", id: 1, name: "bob") }
    let(:env) { {"rack.session" => {"user_id" => 1}, :user_name => "wube", :display_name => "Wube"} }

    before do
      allow(actor_resolver).to receive(:call).with(1).and_return(PastaAtlas::Actor::SignedIn[user_id: other_user.id])
      allow(authorize_user).to receive(:call)
        .with(actor: PastaAtlas::Actor::SignedIn[user_id: other_user.id], user_name: "wube", rule: :manage)
        .and_return(Failure(:forbidden))
    end

    it "returns 403" do
      response = action.call(env)

      expect(response.status).to eq(403)
      expect(response).to conform_to_openapi("PATCH /api/v1/users/{user_name}/profile")
    end
  end

  context "when logged in" do
    let(:env) { {"rack.session" => {"user_id" => 1}, :user_name => "wube", :display_name => "Wube"} }

    before do
      allow(actor_resolver).to receive(:call).with(1).and_return(PastaAtlas::Actor::SignedIn[user_id: user.id])
      allow(authorize_user).to receive(:call)
        .with(actor: PastaAtlas::Actor::SignedIn[user_id: user.id], user_name: "wube", rule: :manage)
        .and_return(Success(user))
      allow(update_profile).to receive(:call)
        .with(hash_including(user:))
        .and_return(Success(user))
    end

    it "returns 200 with updated profile data" do
      response = action.call(env)

      expect(response.status).to eq(200)
      expect(response).to conform_to_openapi("PATCH /api/v1/users/{user_name}/profile")
      body = JSON.parse(response.body.join)
      expect(body["display_name"]).to eq("Wube")
      expect(body["avatar_url"]).to be_nil
    end

    context "when display_name is invalid" do
      let(:env) { {"rack.session" => {"user_id" => 1}, :user_name => "wube", :display_name => "あ" * 65} }

      before do
        allow(update_profile).to receive(:call)
          .with(hash_including(user:))
          .and_return(Failure([:invalid, "error-profile-display-name-too-long"]))
      end

      it "returns 422 with error" do
        response = action.call(env)

        expect(response.status).to eq(422)
        expect(response).to conform_to_openapi("PATCH /api/v1/users/{user_name}/profile")
        body = JSON.parse(response.body.join)
        expect(body["error"]).to eq("error-profile-display-name-too-long")
      end
    end

    context "when the avatar is rejected" do
      let(:env) { {"rack.session" => {"user_id" => 1}, :user_name => "wube", :display_name => "Wube", :avatar_s3_key => "wube/avatar/01HXY.png"} }

      before do
        allow(update_profile).to receive(:call)
          .with(user:, display_name: "Wube", avatar_s3_key: "wube/avatar/01HXY.png")
          .and_return(Failure([:invalid, "error-profile-avatar-invalid"]))
      end

      it "returns 422 with error" do
        response = action.call(env)

        expect(response.status).to eq(422)
        expect(response).to conform_to_openapi("PATCH /api/v1/users/{user_name}/profile")
        expect(JSON.parse(response.body.join)).to eq("error" => "error-profile-avatar-invalid")
      end
    end

    context "when S3 cannot be reached to check the avatar" do
      let(:env) { {"rack.session" => {"user_id" => 1}, :user_name => "wube", :display_name => "Wube", :avatar_s3_key => "wube/avatar/01HXY.png"} }

      before do
        allow(update_profile).to receive(:call)
          .with(user:, display_name: "Wube", avatar_s3_key: "wube/avatar/01HXY.png")
          .and_return(Failure(:bad_gateway))
      end

      it "returns 502" do
        response = action.call(env)

        expect(response.status).to eq(502)
        expect(response).to conform_to_openapi("PATCH /api/v1/users/{user_name}/profile")
      end
    end

    context "when display_name is empty" do
      let(:env) { {"rack.session" => {"user_id" => 1}, :user_name => "wube", :display_name => ""} }

      it "clears the display name" do
        response = action.call(env)

        expect(response.status).to eq(200)
        expect(update_profile).to have_received(:call).with(user:, display_name: "", avatar_s3_key: "")
      end
    end

    [["Nauvis"], 123].each do |display_name|
      context "when display_name is #{display_name.inspect}" do
        let(:env) { {"rack.session" => {"user_id" => 1}, :user_name => "wube", :display_name => display_name} }

        it "returns 400 without updating the profile" do
          response = action.call(env)

          expect(response.status).to eq(400)
          expect(response).to conform_to_openapi("PATCH /api/v1/users/{user_name}/profile")
          expect(update_profile).not_to have_received(:call)
        end
      end
    end
  end
end
