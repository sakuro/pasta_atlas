# frozen_string_literal: true

RSpec.describe Admin::Origin do
  [nil, "", "  "].each do |blank|
    it "is nil for #{blank.inspect}" do
      expect(Admin::Origin.of(blank)).to be_nil
    end
  end

  {
    "https://pasta-atlas.app" => "https://pasta-atlas.app",
    "https://pasta-atlas.app/" => "https://pasta-atlas.app",
    "https://pasta-atlas.app/some/path" => "https://pasta-atlas.app",
    "http://localhost:2300/x" => "http://localhost:2300",
    "https://user:pw@host/" => "https://host",
    "https://host:443/" => "https://host"
  }.each do |url, origin|
    it "reduces #{url} to #{origin}" do
      expect(Admin::Origin.of(url)).to eq(origin)
    end
  end

  ["pasta.app", "javascript:alert(1)", "ftp://x", "https://a b", "https://a\nb"].each do |url|
    it "rejects #{url.inspect}" do
      expect { Admin::Origin.of(url) }.to raise_error(ArgumentError, /APP_BASE_URL/)
    end
  end
end
