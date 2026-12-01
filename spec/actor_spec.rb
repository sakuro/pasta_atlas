# frozen_string_literal: true

RSpec.describe PastaAtlas::Actor do
  describe PastaAtlas::Actor::Anonymous do
    it "is not signed in" do
      expect(PastaAtlas::Actor::Anonymous[].signed_in?).to be(false)
    end
  end

  describe PastaAtlas::Actor::SignedIn do
    let(:user) { double("User", id: 1) }

    it "is signed in" do
      expect(PastaAtlas::Actor::SignedIn[user:].signed_in?).to be(true)
    end

    it "carries the user" do
      expect(PastaAtlas::Actor::SignedIn[user:].user).to be(user)
    end
  end
end
