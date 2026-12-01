# frozen_string_literal: true

RSpec.describe PastaAtlas::Policies::UserPolicy do
  let(:user) { double("User", id: 1, public_profile?: true) }
  let(:system_user) { double("User", id: 3, public_profile?: false) }
  let(:self_actor) { PastaAtlas::Actor::SignedIn[user: double("User", id: 1)] }
  let(:other) { PastaAtlas::Actor::SignedIn[user: double("User", id: 2)] }
  let(:anonymous) { PastaAtlas::Actor::Anonymous[] }

  def authorize(actor, target, rule) = PastaAtlas::Policies::UserPolicy.new(actor, target).authorize(rule)

  it "lets anyone view a user with a public profile" do
    [anonymous, other, self_actor].each do |actor|
      expect(authorize(actor, user, :view)).to eq(Success(user))
    end
  end

  it "hides a system user from everyone" do
    [anonymous, other].each do |actor|
      expect(authorize(actor, system_user, :view)).to eq(Failure(:not_found))
      expect(authorize(actor, system_user, :manage)).to eq(Failure(:not_found))
    end
  end

  describe ":manage" do
    it("allows the user themselves") { expect(authorize(self_actor, user, :manage)).to eq(Success(user)) }
    it("forbids another user") { expect(authorize(other, user, :manage)).to eq(Failure(:forbidden)) }
    it("asks an anonymous actor to sign in") { expect(authorize(anonymous, user, :manage)).to eq(Failure(:unauthorized)) }
  end

  it "reports the permissions" do
    expect(PastaAtlas::Policies::UserPolicy.new(self_actor, user).permissions).to eq({manage: true})
    expect(PastaAtlas::Policies::UserPolicy.new(other, user).permissions).to eq({manage: false})
  end
end
