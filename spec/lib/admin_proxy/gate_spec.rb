# frozen_string_literal: true

require "rack/mock"
require_relative "../../../lib/admin_proxy/gate"

RSpec.describe AdminProxy::Gate do
  let(:inner) { ->(_env) { [200, {}, ["inside"]] } }
  let(:gate) { AdminProxy::Gate.new(inner, token: "s3cret", port: 7100) }
  let(:cookie) { {"HTTP_COOKIE" => "admin_proxy_token=s3cret"} }
  let(:host) { {"HTTP_HOST" => "127.0.0.1:7100"} }

  def request(method, path, **env) = Rack::MockRequest.new(gate).request(method, path, host.merge(env))

  it "lets a request with the cookie through" do
    expect(request("GET", "/admin", **cookie).body).to eq("inside")
  end

  it "accepts localhost as the host" do
    expect(request("GET", "/admin", "HTTP_HOST" => "localhost:7100", **cookie).status).to be(200)
  end

  it "rejects a Host that does not name the proxy, whatever the cookie" do
    expect(request("GET", "/admin", "HTTP_HOST" => "rebound.example:7100", **cookie).status).to be(403)
  end

  it "rejects a request without the cookie" do
    expect(request("GET", "/admin").status).to be(403)
  end

  it "rejects a request with another token" do
    expect(request("GET", "/admin", "HTTP_COOKIE" => "admin_proxy_token=guess").status).to be(403)
  end

  describe "the token in the address" do
    it "is exchanged for a cookie and taken out of the address" do
      response = request("GET", "/admin/maps?page=2&token=s3cret")

      expect(response.status).to be(302)
      expect(response["location"]).to eq("/admin/maps?page=2")
      expect(response["set-cookie"]).to eq("admin_proxy_token=s3cret; Path=/; HttpOnly; SameSite=Strict")
    end

    it "is refused when it is not the token" do
      response = request("GET", "/admin?token=guess")

      expect(response.status).to be(403)
      expect(response["set-cookie"]).to be_nil
    end

    it "does not redirect to another host" do
      # MockRequest would read //evil.example/x as a host and a path; a client sends it as the path.
      env = Rack::MockRequest.env_for("/x?token=s3cret", host).merge("PATH_INFO" => "//evil.example/x")

      expect(gate.call(env).first).to be(403)
    end

    it "is refused on a request that changes something" do
      expect(request("POST", "/admin?token=s3cret", "HTTP_SEC_FETCH_SITE" => "same-origin").status).to be(403)
    end
  end

  describe "a request that changes something" do
    it "is refused without a hint of where it comes from" do
      expect(request("POST", "/admin", **cookie).status).to be(403)
    end

    it "is refused from a page of the same site on another port" do
      expect(request("POST", "/admin", "HTTP_SEC_FETCH_SITE" => "same-site", **cookie).status).to be(403)
    end

    it "is accepted from the origin of the proxy" do
      expect(request("POST", "/admin", "HTTP_SEC_FETCH_SITE" => "same-origin", **cookie).status).to be(200)
    end

    it "is accepted with the Origin of the proxy when the browser sends no fetch metadata" do
      expect(request("POST", "/admin", "HTTP_ORIGIN" => "http://127.0.0.1:7100", **cookie).status).to be(200)
    end

    it "is refused with the Origin of another page" do
      expect(request("POST", "/admin", "HTTP_ORIGIN" => "http://localhost:3000", **cookie).status).to be(403)
    end
  end
end
