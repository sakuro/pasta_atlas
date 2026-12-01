# frozen_string_literal: true

RSpec.describe PastaAtlas::Policies::UploadPolicy do
  let(:upload) { double("Upload") }
  let(:map) { double("Map", user_id: 1) }
  let(:owner) { PastaAtlas::Actor::SignedIn[user: double("User", id: 1)] }
  let(:other) { PastaAtlas::Actor::SignedIn[user: double("User", id: 2)] }
  let(:anonymous) { PastaAtlas::Actor::Anonymous[] }

  def authorize(actor, rule) = PastaAtlas::Policies::UploadPolicy.new(actor, upload:, map:).authorize(rule)

  it "lets the owner of the map view and update the upload" do
    expect(authorize(owner, :view)).to eq(Success(upload))
    expect(authorize(owner, :update)).to eq(Success(upload))
  end

  it "hides the upload from another user" do
    expect(authorize(other, :view)).to eq(Failure(:not_found))
    expect(authorize(other, :update)).to eq(Failure(:not_found))
  end

  it "hides the upload from an anonymous actor" do
    expect(authorize(anonymous, :view)).to eq(Failure(:not_found))
    expect(authorize(anonymous, :update)).to eq(Failure(:not_found))
  end

  it "reports the permissions" do
    expect(PastaAtlas::Policies::UploadPolicy.new(owner, upload:, map:).permissions).to eq({update: true})
    expect(PastaAtlas::Policies::UploadPolicy.new(other, upload:, map:).permissions).to eq({update: false})
  end
end
