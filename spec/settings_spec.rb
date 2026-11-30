# frozen_string_literal: true

RSpec.describe PastaAtlas::Settings do
  let(:required_values) do
    {
      session_secret: "secret",
      discord_client_id: "id",
      discord_client_secret: "secret",
      github_client_id: "id",
      github_client_secret: "secret",
      steam_web_api_key: "key",
      s3_bucket: "bucket",
      sqs_s3_cleanup_queue_url: "http://localhost:4566/000000000000/queue",
      cloudfront_base_url: "https://cdn.example.com",
      aws_region: "ap-northeast-1",
      max_upload_image_bytes: "655360",
      max_upload_image_count: "10000",
      presigned_url_expiry: "3600",
      stale_upload_days: "7"
    }
  end

  def build(cloudfront_base_url="https://cdn.example.com", **overrides) = PastaAtlas::Settings.new(**required_values, cloudfront_base_url:, **overrides)

  describe "cloudfront_base_url" do
    it "returns a URI" do
      expect(build("https://cdn.example.com").cloudfront_base_url).to be_a(URI::HTTPS)
    end

    it "keeps a path" do
      expect(build("http://localhost:4566/bucket").cloudfront_base_url.to_s).to eq("http://localhost:4566/bucket")
    end

    it "rejects a trailing slash" do
      expect { build("https://cdn.example.com/") }.to raise_error(Hanami::Settings::InvalidSettingsError, /cloudfront_base_url/)
    end

    it "rejects a value that is not an http(s) URL" do
      expect { build("not a url") }.to raise_error(Hanami::Settings::InvalidSettingsError, /cloudfront_base_url/)
    end

    # The type is chosen when the class is loaded, so this runs against the type that allows HTTP.
    # The HTTPS requirement of production is covered by the CloudFrontBaseURL examples in types_spec.rb.
    it "accepts an http URL in the test environment" do
      expect(build("http://localhost:4566/bucket").cloudfront_base_url).to be_a(URI::HTTP)
    end
  end

  describe "aws_region" do
    it "is required" do
      expect { PastaAtlas::Settings.new(**required_values.except(:aws_region)) }.to raise_error(Hanami::Settings::InvalidSettingsError, /aws_region/)
    end
  end

  %i[max_upload_image_bytes max_upload_image_count presigned_url_expiry stale_upload_days].each do |name|
    describe name.to_s do
      it "reads an integer from an environment string" do
        expect(build(name => "5").public_send(name)).to eq(5)
      end

      it "rejects a value below 1" do
        expect { build(name => "0") }.to raise_error(Hanami::Settings::InvalidSettingsError, /#{name}/)
      end

      it "is required" do
        expect { PastaAtlas::Settings.new(**required_values.except(name)) }.to raise_error(Hanami::Settings::InvalidSettingsError, /#{name}/)
      end
    end
  end
end
