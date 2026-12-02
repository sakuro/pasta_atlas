# frozen_string_literal: true

RSpec.describe "Admin user page", :db, type: :request do
  let(:request_context) { JSON.generate({authorizer: {iam: {userArn: "arn:aws:sts::123456789012:assumed-role/admin/sakuro"}}}) }
  let!(:alice) { Factory[:user, name: "alice"] }

  before { header "x-amzn-request-context", request_context }

  it "shows the user, the sign-in methods and the maps" do
    Factory[:credential, user_id: alice.id, provider: "discord"]
    map = Factory[:map, user_id: alice.id, display_name: "Nauvis base"]
    Factory[:generation, map_id: map.id]

    get "/admin/users/alice"

    expect(last_response.status).to be(200)
    expect(last_response.body).to include("alice", "Nauvis base", %(href="/admin/users"))
  end

  it "has a button that opens the delete dialog without a script, and a form that sends the name typed" do
    get "/admin/users/alice"

    expect(last_response.body).to include(
      %(commandfor="delete-dialog"),
      %(command="show-modal"),
      %(<dialog id="delete-dialog" aria-labelledby="delete-dialog-title">),
      %(name="_method" value="delete"),
      %(name="confirmation"),
      %(action="/admin/users/alice")
    )
    expect(last_response.body).not_to include("<script")
  end

  it "tells what the deletion removes" do
    map = Factory[:map, user_id: alice.id]
    Factory[:generation, map_id: map.id]
    Factory[:generation, map_id: map.id]

    get "/admin/users/alice"

    expect(last_response.body).to include("1 map (2 generations)")
  end

  it "shows a user without sign-in methods and maps" do
    get "/admin/users/alice"

    expect(last_response.status).to be(200)
    expect(last_response.body.scan("None.").size).to be(2)
  end

  it "shows a map without generations" do
    Factory[:map, user_id: alice.id, display_name: "Empty map"]

    get "/admin/users/alice"

    expect(last_response.status).to be(200)
    expect(last_response.body).to include("Empty map")
  end

  it "names each provider once as text, and leaves out the title of a decorative icon" do
    Factory[:credential, user_id: alice.id, provider: "discord"]
    Factory[:credential, user_id: alice.id, provider: "steam"]

    get "/admin/users/alice"

    # The delete dialog lists the providers again, as text; the page above it must not.
    body = last_response.body.split("<dialog").first
    expect(body.scan("discord").size).to be(1)
    expect(body.scan("steam").size).to be(1)
    expect(body).not_to include(%(title="discord"))
  end

  it "fails for a provider that has no icon, so that a new provider is not left out unnoticed" do
    Factory[:credential, user_id: alice.id, provider: "foo"]

    expect { get "/admin/users/alice" }.to raise_error(KeyError, /foo/)
  end

  it "renders without a join date when the profile is gone" do
    Admin::Slice["db.gateway"].connection[:user_profiles].where(user_id: alice.id).delete

    get "/admin/users/alice"

    expect(last_response.status).to be(200)
    expect(last_response.body).not_to include("Joined")
  end

  it "shows never for a map without generations" do
    Factory[:map, user_id: alice.id]

    get "/admin/users/alice"

    expect(last_response.body).to include("never")
  end

  it "answers 404 for an unknown user" do
    get "/admin/users/nobody"

    expect(last_response.status).to be(404)
  end

  it "answers 404 for a system user, which the admin interface does not manage" do
    Factory[:user, name: "compilatron"]

    get "/admin/users/compilatron"

    expect(last_response.status).to be(404)
  end

  it "answers 404 for a name that is not valid text" do
    get "/admin/users/%FF"

    expect(last_response.status).to be(404)
  end

  it "escapes what it shows" do
    connection = Admin::Slice["db.gateway"].connection
    connection[:user_profiles].where(user_id: alice.id).update(display_name: "<i>Alice</i>")

    get "/admin/users/alice"

    expect(last_response.body).to include("&lt;i&gt;Alice&lt;/i&gt;")
    expect(last_response.body).not_to include("<i>Alice</i>")
  end
end
