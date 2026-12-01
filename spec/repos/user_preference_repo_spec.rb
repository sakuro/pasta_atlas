# frozen_string_literal: true

RSpec.describe PastaAtlas::Repos::UserPreferenceRepo, :db do
  let(:repo) { Hanami.app["repos.user_preference_repo"] }
  # The repo fills in the preferences of a user created without them, as the seeds do.
  let(:user) { Hanami.app["repos.user_repo"].create(name: "compilatron") }

  describe "#find_or_create_by_user_id" do
    it "creates the preferences once and keeps the existing ones" do
      first = repo.find_or_create_by_user_id(user_id: user.id)
      repo.update_preferences(user.id, timezone: "Asia/Tokyo", locale: "ja", relative_timestamps: true)

      second = repo.find_or_create_by_user_id(user_id: user.id)

      expect([second.id, second.timezone]).to eq([first.id, "Asia/Tokyo"])
    end
  end
end
