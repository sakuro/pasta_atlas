# frozen_string_literal: true

RSpec.describe Admin::Queries::UserDetail, :db do
  let(:query) { Admin::Slice["queries.user_detail"] }
  let(:connection) { Admin::Slice["db.gateway"].connection }

  it "is nil for an unknown user" do
    expect(query.call(name: "nobody")).to be_nil
  end

  it "is nil for a system user" do
    Factory[:user, name: "compilatron"]

    expect(query.call(name: "compilatron")).to be_nil
  end

  it "tells the case of the name apart" do
    Factory[:user, name: "alice"]

    expect(query.call(name: "Alice")).to be_nil
  end

  it "holds the profile and the sign-in methods in the order they were linked" do
    user = Factory[:user, name: "alice"]
    connection[:user_profiles].where(user_id: user.id).update(display_name: "Alice")
    Factory[:credential, user_id: user.id, provider: "github"]
    Factory[:credential, user_id: user.id, provider: "steam"]

    detail = query.call(name: "alice")

    expect(detail).to have_attributes(id: user.id, name: "alice", display_name: "Alice")
    expect(detail.joined_at).to be_a(Time)
    expect(detail.credentials.map(&:provider)).to eq(%w[github steam])
    expect(detail.credentials.first.linked_at).to be_a(Time)
  end

  it "holds the maps with their generations and the date of the last one, the newest map first" do
    user = Factory[:user, name: "alice"]
    old = Factory[:map, user_id: user.id, display_name: "Old", created_at: Time.now - 86_400]
    recent = Factory[:map, user_id: user.id, display_name: "Recent"]
    Factory[:generation, map_id: old.id, created_at: Time.now - 7200]
    Factory[:generation, map_id: old.id, created_at: Time.now - 3600]
    last = Factory[:generation, map_id: old.id, created_at: Time.now - 60]

    detail = query.call(name: "alice")

    expect(detail.maps.map(&:name)).to eq(%w[Recent Old])
    expect(detail.maps.last).to have_attributes(generation_count: 3, mapshot_map_id: old.mapshot_map_id)
    expect(detail.maps.last.last_generation_at).to be_within(1).of(last.created_at)
    expect(detail.maps.first).to have_attributes(name: recent.display_name, generation_count: 0, last_generation_at: nil)
    expect(detail.generation_total).to be(3)
  end

  it "holds no sign-in method and no map for a user without any" do
    Factory[:user, name: "alice"]

    expect(query.call(name: "alice")).to have_attributes(credentials: [], maps: [], generation_total: 0)
  end

  it "is nil for a name that is not valid text" do
    expect(query.call(name: "\xFF")).to be_nil
  end

  it "is nil for a name with a NUL character" do
    expect(query.call(name: "a\0b")).to be_nil
  end

  it "does not mix up the maps of other users" do
    other = Factory[:user, name: "bob"]
    Factory[:map, user_id: other.id]
    Factory[:user, name: "alice"]

    expect(query.call(name: "alice").maps).to be_empty
  end
end
