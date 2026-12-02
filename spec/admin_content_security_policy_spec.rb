# frozen_string_literal: true

require "concurrent/map"
require "open3"
require "tmpdir"
require "uri"

# Runs the probe once for each APP_BASE_URL for the whole file: the origin of the policy is read
# when the slice class is loaded, so each case needs its own process.
module AdminCspProbe
  SCRIPT = SPEC_ROOT.join("fixtures/admin_csp_probe.rb")
  RESULTS = Concurrent::Map.new
  private_constant :SCRIPT, :RESULTS

  def self.with(app_base_url) = RESULTS.compute_if_absent(app_base_url) { run(app_base_url) }

  def self.run(app_base_url)
    Dir.mktmpdir do |dir|
      result = Pathname(dir).join("result.json")
      env = {"HANAMI_ENV" => "test", "HANAMI_SLICES" => "admin", "APP_BASE_URL" => app_base_url}
      output, status = Open3.capture2e(env, RbConfig.ruby, SCRIPT.to_s, result.to_s)
      raise ArgumentError, "probe failed: #{output}" unless status.success?

      JSON.parse(result.read)
    end
  end
  private_class_method :run
end

# The admin pages load the stylesheet of the public site, so the policy names its origin.
RSpec.describe "The content security policy of the admin slice", type: :request do
  let(:common) { ["base-uri 'none'", "default-src 'none'", "form-action 'self'", "frame-ancestors 'none'"] }

  def probe_with(app_base_url) = AdminCspProbe.with(app_base_url)

  def policy_with(app_base_url) = probe_with(app_base_url)["csp"].split(";")

  # A stylesheet the policy does not cover is blocked by the browser without any error here.
  def covered?(href, sources)
    uri = URI.parse(href)
    return sources.include?("'self'") unless uri.absolute?

    origin = "#{uri.scheme}://#{uri.authority}"
    sources.include?(origin)
  end

  it "allows the stylesheet of the public site, and nothing else but its own origin" do
    expect(policy_with("https://pasta-atlas.app")).to contain_exactly(*common, "style-src 'self' https://pasta-atlas.app")
  end

  it "keeps the port of the origin, and leaves the path out" do
    expect(policy_with("http://localhost:2300/some/path")).to contain_exactly(*common, "style-src 'self' http://localhost:2300")
  end

  it "allows its own origin only when the site has no base URL" do
    expect(policy_with(nil)).to contain_exactly(*common, "style-src 'self'")
  end

  ["https://pasta-atlas.app", "http://localhost:2300/some/path", nil].each do |app_base_url|
    it "serves the page with a stylesheet its policy allows, with APP_BASE_URL #{app_base_url.inspect}" do
      result = probe_with(app_base_url)
      style_sources = result["csp"].split(";").map(&:strip).find {|directive| directive.start_with?("style-src ") }.split.drop(1)

      expect(result["status"]).to be(200)
      expect(result["stylesheet"]).not_to be_nil
      expect(covered?(result["stylesheet"], style_sources)).to be(true)
    end
  end
end
