# frozen_string_literal: true

RSpec.describe PastaAtlas::Resolvers::ActorResolver do
  let(:user_repo) { instance_double(PastaAtlas::Repos::UserRepo) }
  let(:resolver) { PastaAtlas::Resolvers::ActorResolver.new(user_repo:) }

  describe "#call" do
    it "resolves a session without a user to an anonymous actor" do
      expect(resolver.call(nil)).to eq(PastaAtlas::Actor::Anonymous[])
    end

    it "resolves a known user to a signed-in actor" do
      user = double("User", id: 1)
      allow(user_repo).to receive(:find_by_id).with(1).and_return(user)

      expect(resolver.call(1)).to eq(PastaAtlas::Actor::SignedIn[user:])
    end

    it "resolves a user who no longer exists to an anonymous actor" do
      allow(user_repo).to receive(:find_by_id).with(999).and_return(nil)

      expect(resolver.call(999)).to eq(PastaAtlas::Actor::Anonymous[])
    end
  end
end
