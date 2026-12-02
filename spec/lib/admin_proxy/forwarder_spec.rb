# frozen_string_literal: true

require "rack/mock"
require_relative "../../../lib/admin_proxy/forwarder"

RSpec.describe AdminProxy::Forwarder do
  let(:upstream) { URI.parse("https://abc123.lambda-url.ap-northeast-1.on.aws/") }
  let(:signer) do
    provider = Aws::Sigv4::StaticCredentialsProvider.new(access_key_id: "AKIDEXAMPLE", secret_access_key: "secret", session_token: "token")
    Aws::Sigv4::Signer.new(service: "lambda", region: "ap-northeast-1", credentials_provider: provider)
  end
  let(:answer) { AdminProxy::Transport::Response[status: 200, headers: {"content-type" => ["text/html"]}, body: "<h1>Admin</h1>"] }
  let(:calls) { [] }
  let(:transport) do
    ->(**call) {
      calls << call
      answer
    }
  end
  let(:forwarder) { AdminProxy::Forwarder.new(upstream:, signer:, transport:) }

  def request(method, path, **env) = Rack::MockRequest.new(forwarder).request(method, path, env)

  describe "the request" do
    it "is signed for the lambda service with the credentials of the administrator" do
      request("GET", "/admin?page=2", "HTTP_ACCEPT" => "text/html")

      call = calls.first
      expect(call[:url].to_s).to eq("https://abc123.lambda-url.ap-northeast-1.on.aws/admin?page=2")
      expect(call[:headers]["authorization"]).to match(%r{\AAWS4-HMAC-SHA256 Credential=AKIDEXAMPLE/\d{8}/ap-northeast-1/lambda/aws4_request})
      expect(call[:headers]).to include("x-amz-security-token" => "token", "accept" => "text/html")
    end

    it "carries the method, the type and the body of a form" do
      request("POST", "/admin/maps", "CONTENT_TYPE" => "application/x-www-form-urlencoded", :input => "a=1")

      expect(calls.first).to include(method: "POST", body: "a=1")
      expect(calls.first[:headers]["content-type"]).to eq("application/x-www-form-urlencoded")
    end

    it "does not carry what the browser could use to pose as someone else" do
      request(
        "GET",
        "/admin",
        "HTTP_AUTHORIZATION" => "Bearer stolen",
        "HTTP_COOKIE" => "admin_proxy_token=s3cret",
        "HTTP_X_AMZN_REQUEST_CONTEXT" => "{\"authorizer\":{\"iam\":{\"userArn\":\"arn:aws:iam::1:user/other\"}}}"
      )

      headers = calls.first[:headers]
      expect(headers.keys).not_to include("cookie", "x-amzn-request-context")
      expect(headers["authorization"]).to start_with("AWS4-HMAC-SHA256")
    end

    it "keeps the host of the Function URL whatever the path says" do
      # MockRequest would read //evil.example/x as a host and a path; a client sends it as the path.
      forwarder.call(Rack::MockRequest.env_for("/x").merge("PATH_INFO" => "//evil.example/x"))

      expect(calls.first[:url]).to have_attributes(host: "abc123.lambda-url.ap-northeast-1.on.aws", path: "//evil.example/x")
    end

    it "is refused for a method the application does not use" do
      expect(request("TRACE", "/admin").status).to be(405)
    end

    it "is refused for a path that is not plain ASCII" do
      response = forwarder.call(Rack::MockRequest.env_for("/admin").merge("PATH_INFO" => "/ad min"))

      expect(response.first).to be(400)
    end

    it "is refused above the payload limit of a Function URL" do
      expect(request("POST", "/admin", "CONTENT_LENGTH" => (6 * 1024 * 1024 + 1).to_s, :input => "x").status).to be(413)
    end
  end

  describe "the response" do
    it "is passed on" do
      response = request("GET", "/admin")

      expect(response.status).to be(200)
      expect(response.body).to eq("<h1>Admin</h1>")
      expect(response["content-type"]).to eq("text/html")
    end

    it "leaves the framing to the server of the proxy" do
      framed = AdminProxy::Transport::Response[
        status: 200, headers: {"content-length" => ["14"], "transfer-encoding" => ["chunked"], "x-kept" => ["yes"]}, body: "<h1>Admin</h1>"
      ]
      transport_answer = framed
      forwarder = AdminProxy::Forwarder.new(upstream:, signer:, transport: ->(**) { transport_answer })

      response = Rack::MockRequest.new(forwarder).get("/admin")

      expect(response.headers).to include("x-kept" => "yes")
      expect(response.headers).not_to include("transfer-encoding")
    end

    it "keeps a redirect to the Function URL on the proxy" do
      redirect = AdminProxy::Transport::Response[
        status: 302, headers: {"location" => ["https://abc123.lambda-url.ap-northeast-1.on.aws/admin/next?y=2"]}, body: ""
      ]
      forwarder = AdminProxy::Forwarder.new(upstream:, signer:, transport: ->(**) { redirect })

      expect(Rack::MockRequest.new(forwarder).get("/admin")["location"]).to eq("/admin/next?y=2")
    end

    it "leaves a redirect to another host alone" do
      redirect = AdminProxy::Transport::Response[status: 302, headers: {"location" => ["https://github.com/login"]}, body: ""]
      forwarder = AdminProxy::Forwarder.new(upstream:, signer:, transport: ->(**) { redirect })

      expect(Rack::MockRequest.new(forwarder).get("/admin")["location"]).to eq("https://github.com/login")
    end
  end

  describe "a failure" do
    it "of the transport is a bad gateway" do
      failing = AdminProxy::Forwarder.new(upstream:, signer:, transport: ->(**) { raise AdminProxy::Transport::Error, "timed out" })

      response = Rack::MockRequest.new(failing).get("/admin")

      expect(response.status).to be(502)
      expect(response.body).to include("timed out")
    end

    it "to get credentials is a bad gateway" do
      broken_signer = instance_double(Aws::Sigv4::Signer)
      allow(broken_signer).to receive(:sign_request).and_raise(AdminProxy::Credentials::Error, "no credentials")
      failing = AdminProxy::Forwarder.new(upstream:, signer: broken_signer, transport:)

      expect(Rack::MockRequest.new(failing).get("/admin").status).to be(502)
    end
  end
end
