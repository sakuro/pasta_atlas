# frozen_string_literal: true

RSpec.describe PastaAtlas::Actor do
  describe PastaAtlas::Actor::Anonymous do
    it "is not signed in" do
      expect(PastaAtlas::Actor::Anonymous[].signed_in?).to be(false)
    end

    it "is not signed in as anyone" do
      expect(PastaAtlas::Actor::Anonymous[].signed_in_as?(1)).to be(false)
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

    it "is signed in as its own user only" do
      expect(PastaAtlas::Actor::SignedIn[user:].signed_in_as?(1)).to be(true)
      expect(PastaAtlas::Actor::SignedIn[user:].signed_in_as?(2)).to be(false)
    end
  end
end
