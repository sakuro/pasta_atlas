# frozen_string_literal: true

RSpec.describe PastaAtlas::Actions::Spa::User do
  let(:authorize_user) { instance_double(PastaAtlas::Operations::User::Authorize) }
  let(:actor) { PastaAtlas::Actor::Anonymous[] }
  let(:actor_resolver) { instance_double(PastaAtlas::Resolvers::ActorResolver, call: actor) }
  let(:action) { PastaAtlas::Actions::Spa::User.new(actor_resolver:, authorize_user:) }

  context "when the user exists" do
    let(:user) { double("User", public_profile?: true) }

    before { allow(authorize_user).to receive(:call).with(actor:, user_name: "wube", rule: :view).and_return(Success(user)) }

    it "returns 200" do
      response = action.call({user_name: "wube"})

      expect(response.status).to eq(200)
    end
  end

  context "when the user is a system account" do
    before { allow(authorize_user).to receive(:call).with(actor:, user_name: "compilatron", rule: :view).and_return(Failure(:not_found)) }

    it "returns 404" do
      response = action.call({user_name: "compilatron"})

      expect(response.status).to eq(404)
    end
  end

  context "when the user does not exist" do
    before { allow(authorize_user).to receive(:call).with(actor:, user_name: "nobody", rule: :view).and_return(Failure(:not_found)) }

    it "returns 404" do
      response = action.call({user_name: "nobody"})

      expect(response.status).to eq(404)
    end
  end
end
