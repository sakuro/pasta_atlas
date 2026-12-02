# frozen_string_literal: true

RSpec.describe Admin::Confirmation do
  describe ".matches?" do
    it "accepts the name" do
      expect(Admin::Confirmation.matches?("alice", "alice")).to be(true)
    end

    it "removes ASCII white space at both ends, as the app does when it saves a name" do
      expect(Admin::Confirmation.matches?(" alice\n", "alice")).to be(true)
    end

    it "removes only ASCII white space at both ends, unlike the search term, as when a name is saved" do
      expect(Admin::Confirmation.matches?("\u3000alice\u3000", "alice")).to be(false)
      expect(Admin::Confirmation.matches?("\u00A0alice", "alice")).to be(false)
    end

    it "is case-sensitive" do
      expect(Admin::Confirmation.matches?("Alice", "alice")).to be(false)
    end

    it "does not remove white space inside" do
      expect(Admin::Confirmation.matches?("ali ce", "alice")).to be(false)
    end

    it "refuses what is not a string or not valid UTF-8" do
      expect(Admin::Confirmation.matches?(nil, "alice")).to be(false)
      expect(Admin::Confirmation.matches?("alice\xFF", "alice")).to be(false)
    end
  end
end
