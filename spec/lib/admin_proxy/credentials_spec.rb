# frozen_string_literal: true

require_relative "../../../lib/admin_proxy/credentials"

RSpec.describe AdminProxy::Credentials do
  let(:now) { Time.utc(2026, 12, 2, 12, 0, 0) }
  let(:clock) { class_double(Time, now:) }
  let(:expiration) { now + 3600 }
  let(:calls) { [] }
  let(:exporter) do
    ->(profile) {
      calls << profile
      JSON.generate({
        "Version" => 1,
"AccessKeyId" => "AKID#{calls.size}",
"SecretAccessKey" => "secret",
        "SessionToken" => "token",
"Expiration" => expiration&.iso8601
      })
    }
  end
  let(:credentials) { AdminProxy::Credentials.new(profile: "admin", exporter:, clock:) }

  it "reads the credentials of the profile" do
    result = credentials.credentials

    expect(result).to have_attributes(access_key_id: "AKID1", secret_access_key: "secret", session_token: "token")
    expect(calls).to eq(["admin"])
  end

  it "reuses them while they are valid" do
    credentials.credentials
    allow(clock).to receive(:now).and_return(now + 3000)

    expect(credentials.credentials.access_key_id).to eq("AKID1")
  end

  it "reads them again shortly before they expire" do
    credentials.credentials
    allow(clock).to receive(:now).and_return(now + 3400)

    expect(credentials.credentials.access_key_id).to eq("AKID2")
  end

  context "without an expiration" do
    let(:expiration) { nil }

    it "keeps them" do
      credentials.credentials
      allow(clock).to receive(:now).and_return(now + 86_400 * 365)

      expect(credentials.credentials.access_key_id).to eq("AKID1")
    end
  end

  it "fails when the output is not what the CLI documents" do
    broken = AdminProxy::Credentials.new(profile: "admin", exporter: ->(_profile) { "{}" }, clock:)

    expect { broken.credentials }.to raise_error(AdminProxy::Credentials::Error, /unexpected output/)
  end
end
