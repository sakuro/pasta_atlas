# frozen_string_literal: true

RSpec.describe "Admin user list", :db, type: :request do
  let(:request_context) { JSON.generate({authorizer: {iam: {userArn: "arn:aws:sts::123456789012:assumed-role/admin/sakuro"}}}) }

  before { header "x-amzn-request-context", request_context }

  it "lists the users with their sign-in icons, the number of maps and the join date" do
    alice = Factory[:user, name: "alice"]
    Factory[:credential, user_id: alice.id, provider: "github"]
    Factory[:map, user_id: alice.id]

    get "/admin/users"

    expect(last_response.status).to be(200)
    expect(last_response.body).to include(%(href="/admin/users/alice"), ">alice<", %(title="github"), "<svg")
  end

  it "leaves the system users out" do
    Factory[:user, name: "compilatron"]

    get "/admin/users"

    expect(last_response.body).not_to include("compilatron")
    expect(last_response.body).to include("No users found")
  end

  it "searches by a part of the name and keeps the term in the field" do
    Factory[:user, name: "alice"]
    Factory[:user, name: "bob"]

    get "/admin/users", q: "ali"

    expect(last_response.body).to include(">alice<")
    expect(last_response.body).not_to include(">bob<")
    expect(last_response.body).to include(%(value="ali"))
  end

  it "escapes the term it shows" do
    get "/admin/users", q: "<b>"

    expect(last_response.status).to be(200)
    expect(last_response.body).to include(%(value="&lt;b&gt;"))
  end

  it "pages with links that keep the term" do
    21.times {|n| Factory[:user, name: "user#{"%02d" % n}"] }

    get "/admin/users", q: "user"

    expect(last_response.body).to include(%(href="/admin/users?q=user&amp;page=2"))
    expect(last_response.body).to include("Page 1 of 2")
  end

  it "says that a user was deleted, when the name is a name" do
    get "/admin/users", deleted: "alice"

    expect(last_response.body).to include("alice</strong> was deleted")
  end

  it "does not repeat what is not a name" do
    get "/admin/users", deleted: "<script>alert(1)</script>"

    expect(last_response.status).to be(200)
    expect(last_response.body).not_to include("was deleted")
    expect(last_response.body).not_to include("<script>alert")
  end

  {
    "a term of 16 characters" => {q: "a" * 16},
    "a control character in the term" => {q: "a\u0000b"},
    "page 0" => {page: "0"},
    "a page that is not a number" => {page: "abc"}
  }.each do |label, params|
    it "refuses #{label}" do
      get "/admin/users", params

      expect(last_response.status).to be(400)
    end
  end

  it "refuses a term that is not valid UTF-8" do
    get "/admin/users?q=%FF"

    expect(last_response.status).to be(400)
  end

  it "accepts white space around the term, a no-break space included" do
    Factory[:user, name: "alice"]

    get "/admin/users?q=%E3%80%80ali%E3%80%80"

    expect(last_response.status).to be(200)
    expect(last_response.body).to include(">alice<")
  end

  it "lists a user without a profile" do
    user = Factory[:user, name: "alice"]
    Admin::Slice["db.gateway"].connection[:user_profiles].where(user_id: user.id).delete

    get "/admin/users"

    expect(last_response.status).to be(200)
    expect(last_response.body).to include(">alice<")
  end

  describe "the pages" do
    before { 21.times {|n| Factory[:user, name: "user#{"%02d" % n}"] } }

    it "links to the previous page, keeping the term" do
      get "/admin/users", q: "user", page: "2"

      expect(last_response.body).to include(%(href="/admin/users?q=user&amp;page=1"))
    end

    it "puts neither an empty term nor an invented page in the links" do
      get "/admin/users"

      expect(last_response.body).to include(%(href="/admin/users?page=2"))
      expect(last_response.body).not_to include("q=")
    end

    it "sends a page beyond the last one to the last one" do
      get "/admin/users", page: "9"

      expect(last_response.status).to be(302)
      expect(last_response.headers["Location"]).to eq("/admin/users?page=2")
    end

    it "keeps the term when it sends the page beyond the last one to the last one" do
      get "/admin/users", q: "user", page: "9"

      expect(last_response.status).to be(302)
      expect(last_response.headers["Location"]).to eq("/admin/users?q=user&page=2")
    end

    it "renders a term that matches nobody" do
      get "/admin/users", q: "zzz"

      expect(last_response.status).to be(200)
      expect(last_response.body).to include("No users found")
    end
  end

  it "accepts the last page that can be asked for" do
    get "/admin/users", page: "10000"

    expect(last_response.status).to be(200)
  end

  %w[10001 99999999999999999999].each do |page|
    it "refuses page #{page}" do
      get("/admin/users", page:)

      expect(last_response.status).to be(400)
    end
  end

  ["", "   "].each do |value|
    it "shows no notice for #{value.inspect} as the deleted user" do
      get "/admin/users", deleted: value

      expect(last_response.status).to be(200)
      expect(last_response.body).not_to include("was deleted")
    end
  end
end
