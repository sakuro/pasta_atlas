# frozen_string_literal: true

RSpec.describe PastaAtlas::Structs::User, :db do
  let(:user_repo) { Hanami.app["repos.user_repo"] }

  def load(name) = user_repo.find_by_id(Factory[:user, name:].id)

  describe "#public_profile?" do
    it "is true for a registered user" do
      expect(load("wube").public_profile?).to be(true)
    end

    it "is false for a system user" do
      expect(load("compilatron").public_profile?).to be(false)
    end
  end
end
