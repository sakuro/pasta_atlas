# frozen_string_literal: true

require "open3"
require "tmpdir"

# The public function must never serve the admin pages: they trust a request context header that a
# viewer can forge there. Whether the slice is loaded is decided per process, so each case runs one.
RSpec.describe "Loading the admin slice", type: :request do
  let(:probe) { SPEC_ROOT.join("fixtures/admin_slice_probe.rb") }

  def run_probe(slices)
    Dir.mktmpdir do |dir|
      result = Pathname(dir).join("result.json")
      env = {"HANAMI_ENV" => "test", "HANAMI_SLICES" => slices}
      output, status = Open3.capture2e(env, RbConfig.ruby, probe.to_s, result.to_s)
      raise ArgumentError, "probe failed: #{output}" unless status.success?

      JSON.parse(result.read)
    end
  end

  # The loaded slice redirects /admin to the list (302); the unloaded one answers 404.
  it "serves the admin pages when HANAMI_SLICES names the slice" do
    expect(run_probe("admin")).to eq("slices" => ["admin"], "status" => 302)
  end

  it "leaves the slice out when HANAMI_SLICES is not set" do
    expect(run_probe(nil)).to eq("slices" => [], "status" => 404)
  end

  it "leaves the slice out when HANAMI_SLICES names another slice" do
    expect(run_probe("other")).to eq("slices" => [], "status" => 404)
  end
end
