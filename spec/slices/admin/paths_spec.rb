# frozen_string_literal: true

RSpec.describe Admin::Paths do
  describe ".users" do
    it "is the list under the mount path" do
      expect(Admin::Paths.users).to eq("/admin/users")
    end

    it "adds the query, and leaves out what is empty" do
      expect(Admin::Paths.users(q: "ali", page: 2, deleted: nil)).to eq("/admin/users?q=ali&page=2")
      expect(Admin::Paths.users(q: "", page: nil)).to eq("/admin/users")
    end

    it "encodes the query" do
      expect(Admin::Paths.users(q: "a b&c")).to eq("/admin/users?q=a+b%26c")
    end
  end

  describe ".user" do
    it "is the page of a user" do
      expect(Admin::Paths.user("alice")).to eq("/admin/users/alice")
    end

    it "encodes the name" do
      expect(Admin::Paths.user("a/b")).to eq("/admin/users/a%2Fb")
    end

    it "encodes a space and non-ASCII characters as percent-encoding" do
      expect(Admin::Paths.user("a b")).to eq("/admin/users/a%20b")
      expect(Admin::Paths.user("あ")).to eq("/admin/users/%E3%81%82")
    end
  end
end
