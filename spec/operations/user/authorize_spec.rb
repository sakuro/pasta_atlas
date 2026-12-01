# frozen_string_literal: true

RSpec.describe PastaAtlas::Operations::User::Authorize do
  let(:user_repo) { instance_double(PastaAtlas::Repos::UserRepo) }
  let(:operation) { PastaAtlas::Operations::User::Authorize.new(user_repo:) }

  let(:user) { double("User", id: 1, public_profile?: true) }
  let(:system_user) { double("User", id: 2, public_profile?: false) }
  let(:self_actor) { PastaAtlas::Actor::SignedIn[user_id: 1] }

  before do
    allow(user_repo).to receive(:find_by_name).and_return(nil)
    allow(user_repo).to receive(:find_by_name).with("wube").and_return(user)
    allow(user_repo).to receive(:find_by_name).with("compilatron").and_return(system_user)
  end

  it "succeeds with the user when the actor may manage them" do
    expect(operation.call(actor: self_actor, user_name: "wube", rule: :manage)).to eq(Success(user))
  end

  it "lets anyone view a user with a public profile" do
    expect(operation.call(actor: PastaAtlas::Actor::Anonymous[], user_name: "wube", rule: :view)).to eq(Success(user))
  end

  it "answers :unauthorized to an anonymous actor managing a user" do
    expect(operation.call(actor: PastaAtlas::Actor::Anonymous[], user_name: "wube", rule: :manage)).to eq(Failure(:unauthorized))
  end

  it "answers :forbidden to another user" do
    other = PastaAtlas::Actor::SignedIn[user_id: 3]

    expect(operation.call(actor: other, user_name: "wube", rule: :manage)).to eq(Failure(:forbidden))
  end

  it "answers :not_found for a user who does not exist" do
    expect(operation.call(actor: self_actor, user_name: "nobody", rule: :manage)).to eq(Failure(:not_found))
  end

  it "answers :not_found for a system user" do
    expect(operation.call(actor: self_actor, user_name: "compilatron", rule: :view)).to eq(Failure(:not_found))
  end
end
