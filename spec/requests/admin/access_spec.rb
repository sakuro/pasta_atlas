# frozen_string_literal: true

RSpec.describe "Admin access", :db, type: :request do
  let(:operator_arn) { "arn:aws:sts::123456789012:assumed-role/pasta-atlas-production-admin/alice" }
  let(:request_context) { JSON.generate({authorizer: {iam: {userArn: operator_arn}}}) }

  before { header "x-amzn-request-context", request_context }

  it "sends /admin to the list of users" do
    get "/admin"

    expect(last_response.status).to be(302)
    expect(last_response.headers["Location"]).to eq("/admin/users")
  end

  it "rejects a request without an operator" do
    header "x-amzn-request-context", nil
    get "/admin/users"

    expect(last_response.status).to be(403)
  end

  it "rejects a request whose context has no IAM caller" do
    header "x-amzn-request-context", JSON.generate({authorizer: {}})
    get "/admin/users"

    expect(last_response.status).to be(403)
  end

  it "rejects a request whose context is not JSON" do
    header "x-amzn-request-context", "not json"
    get "/admin/users"

    expect(last_response.status).to be(403)
  end

  describe "the headers of every response, a refusal included" do
    before do
      header "x-amzn-request-context", nil
      get "/admin/users"
    end

    it "forbids caching, framing and the Referer" do
      expect(last_response.headers).to include(
        "Cache-Control" => "no-store, private",
        "X-Content-Type-Options" => "nosniff",
        "X-Frame-Options" => "DENY",
        "Referrer-Policy" => "no-referrer"
      )
    end

    it "allows no script, no connection and only a stylesheet of its own origin" do
      policy = last_response.headers["Content-Security-Policy"].split(";")

      expect(policy).to include("base-uri 'none'", "default-src 'none'", "form-action 'self'", "frame-ancestors 'none'")
      expect(policy.grep(/\Astyle-src/)).to match([start_with("style-src 'self'")])
    end
  end

  # The public pages allow scripts and connections to S3; none of that may carry over.
  it "leaves the policy of the public pages alone" do
    header "Accept", "text/html"
    get "/"

    expect(last_response.headers["Content-Security-Policy"]).to include("script-src 'self'")
  end
end
