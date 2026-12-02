# frozen_string_literal: true

RSpec.describe Admin::Queries::UserList, :db do
  let(:query) { Admin::Slice["queries.user_list"] }
  let(:connection) { Admin::Slice["db.gateway"].connection }

  # The profile is created with the user; the join date is what the list orders by.
  def join(user, time) = connection[:user_profiles].where(user_id: user.id).update(created_at: time)

  def names(page) = page.rows.map(&:name)

  it "lists the newest users first" do
    old = Factory[:user, name: "old"]
    recent = Factory[:user, name: "recent"]
    join(old, Time.now - 86_400)
    join(recent, Time.now)

    expect(names(query.call(term: "", page: 1))).to eq(%w[recent old])
  end

  it "leaves the system users out" do
    Factory[:user, name: "alice"]
    Factory[:user, name: "compilatron"]

    page = query.call(term: "", page: 1)

    expect(names(page)).to eq(%w[alice])
    expect(page.total).to be(1)
  end

  # The order of the providers is that of `created_at, id`; the credentials here are created within
  # one transaction, so it passes through the id tie-breaker when the timestamps are equal.
  it "shows the display name, the sign-in providers in the order they were linked, and the number of maps" do
    user = Factory[:user, name: "alice"]
    connection[:user_profiles].where(user_id: user.id).update(display_name: "Alice")
    Factory[:credential, user_id: user.id, provider: "github"]
    Factory[:credential, user_id: user.id, provider: "discord"]
    Factory[:map, user_id: user.id]
    Factory[:map, user_id: user.id]

    row = query.call(term: "", page: 1).rows.first

    expect(row).to have_attributes(name: "alice", display_name: "Alice", providers: %w[github discord], map_count: 2)
    expect(row.joined_at).to be_a(Time)
  end

  it "has no providers and no maps for a new user" do
    Factory[:user, name: "alice"]

    expect(query.call(term: "", page: 1).rows.first).to have_attributes(providers: [], map_count: 0)
  end

  describe "the search" do
    before do
      %w[alice Alicia bob a_c 50pct].each {|name| Factory[:user, name:] }
    end

    it "matches a part of the name, whatever the case" do
      expect(names(query.call(term: "lic", page: 1))).to contain_exactly("alice", "Alicia")
    end

    it "matches the wildcards of LIKE only as themselves" do
      expect(names(query.call(term: "a_c", page: 1))).to eq(%w[a_c])
      expect(query.call(term: "%", page: 1).rows).to be_empty
    end

    it "treats a quote and a backslash as text" do
      expect(query.call(term: "'; DROP TABLE users;--", page: 1).rows).to be_empty
      expect(query.call(term: "\\", page: 1).rows).to be_empty
      expect(connection[:users].count).to be(5)
    end

    it "counts what matches, not the whole table" do
      expect(query.call(term: "lic", page: 1).total).to be(2)
    end
  end

  describe "the pages" do
    before { 21.times {|n| Factory[:user, name: "user#{"%02d" % n}"] } }

    it "holds 20 users" do
      page = query.call(term: "", page: 1)

      expect(page.rows.size).to be(20)
      expect(page).to have_attributes(total: 21, number: 1, per_page: 20, total_pages: 2)
    end

    it "holds the rest on the next page" do
      expect(query.call(term: "", page: 2).rows.size).to be(1)
    end

    it "is empty beyond the last page" do
      expect(query.call(term: "", page: 3).rows).to be_empty
    end
  end

  it "lists a user without a profile, with no display name and no date" do
    user = Factory[:user, name: "alice"]
    connection[:user_profiles].where(user_id: user.id).delete

    expect(query.call(term: "", page: 1).rows).to contain_exactly(have_attributes(name: "alice", display_name: nil, joined_at: nil))
  end

  it "has one page when there is nobody" do
    expect(query.call(term: "", page: 1)).to have_attributes(rows: [], total: 0, total_pages: 1)
  end
end
