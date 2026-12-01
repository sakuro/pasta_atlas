# frozen_string_literal: true

RSpec.describe PastaAtlas::Policies::MapPolicy do
  let(:map) { double("Map", user_id: 1) }
  let(:owner) { PastaAtlas::Actor::SignedIn[user: double("User", id: 1)] }
  let(:other) { PastaAtlas::Actor::SignedIn[user: double("User", id: 2)] }
  let(:anonymous) { PastaAtlas::Actor::Anonymous[] }

  def authorize(actor, rule) = PastaAtlas::Policies::MapPolicy.new(actor, map).authorize(rule)

  it "lets anyone view a map" do
    [anonymous, other, owner].each do |actor|
      expect(authorize(actor, :view)).to eq(Success(map))
    end
  end

  %i[rename delete].each do |rule|
    describe rule.inspect do
      it("allows the owner") { expect(authorize(owner, rule)).to eq(Success(map)) }
      it("forbids another user") { expect(authorize(other, rule)).to eq(Failure(:forbidden)) }
      it("asks an anonymous actor to sign in") { expect(authorize(anonymous, rule)).to eq(Failure(:unauthorized)) }
    end
  end

  describe ".authorize_upload" do
    it "succeeds with the user of a signed-in actor" do
      expect(PastaAtlas::Policies::MapPolicy.authorize_upload(owner)).to eq(Success(owner.user))
    end

    it "asks an anonymous actor to sign in" do
      expect(PastaAtlas::Policies::MapPolicy.authorize_upload(anonymous)).to eq(Failure(:unauthorized))
    end
  end

  it "reports the permissions of the owner and of another user" do
    expect(PastaAtlas::Policies::MapPolicy.new(owner, map).permissions).to eq({rename: true, delete: true})
    expect(PastaAtlas::Policies::MapPolicy.new(other, map).permissions).to eq({rename: false, delete: false})
  end
end
