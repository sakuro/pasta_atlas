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
    it "is signed in" do
      expect(PastaAtlas::Actor::SignedIn[user_id: 1].signed_in?).to be(true)
    end

    it "carries the id of the user" do
      expect(PastaAtlas::Actor::SignedIn[user_id: 1].user_id).to eq(1)
    end

    it "is signed in as its own user only" do
      expect(PastaAtlas::Actor::SignedIn[user_id: 1].signed_in_as?(1)).to be(true)
      expect(PastaAtlas::Actor::SignedIn[user_id: 1].signed_in_as?(2)).to be(false)
    end
  end
end
