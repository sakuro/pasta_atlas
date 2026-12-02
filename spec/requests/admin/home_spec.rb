# frozen_string_literal: true

RSpec.describe "Admin home", type: :request do
  let(:operator_arn) { "arn:aws:sts::123456789012:assumed-role/pasta-atlas-production-admin/alice" }
  let(:request_context) { JSON.generate({authorizer: {iam: {userArn: operator_arn}}}) }

  it "shows the title and the operator taken from the request context" do
    header "x-amzn-request-context", request_context
    get "/admin"

    expect(last_response.status).to be(200)
    expect(last_response.body).to include("Pasta Atlas Admin")
    expect(last_response.body).to include(operator_arn)
  end

  it "rejects a request without an operator" do
    get "/admin"

    expect(last_response.status).to be(403)
  end

  it "rejects a request whose context has no IAM caller" do
    header "x-amzn-request-context", JSON.generate({authorizer: {}})
    get "/admin"

    expect(last_response.status).to be(403)
  end

  it "rejects a request whose context is not JSON" do
    header "x-amzn-request-context", "not json"
    get "/admin"

    expect(last_response.status).to be(403)
  end

  it "is not cacheable and cannot be framed" do
    header "x-amzn-request-context", request_context
    get "/admin"

    expect(last_response.headers).to include(
      "Cache-Control" => "no-store, private",
      "X-Content-Type-Options" => "nosniff",
      "X-Frame-Options" => "DENY"
    )
  end

  # The public pages allow scripts and connections to S3; none of that may carry over.
  it "allows no script, no connection and only a stylesheet of its own origin" do
    header "x-amzn-request-context", request_context
    get "/admin"

    expect(last_response.headers["Content-Security-Policy"].split(";")).to contain_exactly(
      "base-uri 'none'",
      "default-src 'none'",
      "form-action 'self'",
      "frame-ancestors 'none'",
      "style-src 'self'"
    )
  end

  it "leaves the policy of the public pages alone" do
    header "Accept", "text/html"
    get "/"

    expect(last_response.headers["Content-Security-Policy"]).to include("script-src 'self'")
  end
end
