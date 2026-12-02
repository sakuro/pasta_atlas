# frozen_string_literal: true

require_relative "../../../lib/admin_proxy/server"

RSpec.describe AdminProxy::Server do
  describe ".new" do
    it "accepts the Function URL of a function" do
      expect { AdminProxy::Server.new(url: "https://abc123.lambda-url.ap-northeast-1.on.aws/", profile: "admin", port: 7100) }.not_to raise_error
    end

    it "refuses a URL of another service, which the proxy would sign for" do
      expect { AdminProxy::Server.new(url: "https://example.com/", profile: "admin", port: 7100) }
        .to raise_error(ArgumentError, /not a Lambda Function URL/)
    end

    it "refuses a Function URL over plain HTTP" do
      expect { AdminProxy::Server.new(url: "http://abc123.lambda-url.ap-northeast-1.on.aws/", profile: "admin", port: 7100) }
        .to raise_error(ArgumentError, /not a Lambda Function URL/)
    end

    it "refuses a host that only ends like a Function URL" do
      expect { AdminProxy::Server.new(url: "https://evil.example/abc123.lambda-url.ap-northeast-1.on.aws", profile: "admin", port: 7100) }
        .to raise_error(ArgumentError, /not a Lambda Function URL/)
    end
  end
end
