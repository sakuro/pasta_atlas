# frozen_string_literal: true

require "tmpdir"

RSpec.describe Admin::Stylesheet do
  def manifest(dir) = Pathname(dir).join("assets.json").tap {|path| path.write(JSON.generate({"app.css" => {"url" => "/assets/app-HASH.css"}})) }

  it "is the path of the stylesheet when the site has no base URL (development, tests)" do
    Dir.mktmpdir do |dir|
      expect(Admin::Stylesheet.new(manifest_path: manifest(dir), base_url: "").url).to eq("/assets/app-HASH.css")
    end
  end

  it "is on the public site when there is a base URL (production)" do
    Dir.mktmpdir do |dir|
      expect(Admin::Stylesheet.new(manifest_path: manifest(dir), base_url: "https://pasta-atlas.app").url)
        .to eq("https://pasta-atlas.app/assets/app-HASH.css")
    end
  end

  it "ignores a slash at the end of the base URL" do
    Dir.mktmpdir do |dir|
      expect(Admin::Stylesheet.new(manifest_path: manifest(dir), base_url: "https://pasta-atlas.app/").url)
        .to eq("https://pasta-atlas.app/assets/app-HASH.css")
    end
  end

  it "ignores the path of the base URL, as the policy does" do
    Dir.mktmpdir do |dir|
      expect(Admin::Stylesheet.new(manifest_path: manifest(dir), base_url: "https://pasta-atlas.app/some/path").url)
        .to eq("https://pasta-atlas.app/assets/app-HASH.css")
    end
  end

  it "does not read the manifest when constructed" do
    Dir.mktmpdir do |dir|
      expect { Admin::Stylesheet.new(manifest_path: Pathname(dir).join("assets.json"), base_url: "") }.not_to raise_error
    end
  end

  it "fails when the manifest has no stylesheet" do
    Dir.mktmpdir do |dir|
      path = Pathname(dir).join("assets.json").tap {|file| file.write("{}") }

      expect { Admin::Stylesheet.new(manifest_path: path, base_url: "").url }
        .to raise_error(Admin::Stylesheet::Error, /#{Regexp.escape(path.to_s)}.*hanami assets compile/)
    end
  end

  it "fails when the manifest does not exist" do
    Dir.mktmpdir do |dir|
      path = Pathname(dir).join("assets.json")

      expect { Admin::Stylesheet.new(manifest_path: path, base_url: "").url }
        .to raise_error(Admin::Stylesheet::Error, /#{Regexp.escape(path.to_s)}.*hanami assets compile/)
    end
  end

  it "fails when the manifest is not JSON" do
    Dir.mktmpdir do |dir|
      path = Pathname(dir).join("assets.json").tap {|file| file.write("not json") }

      expect { Admin::Stylesheet.new(manifest_path: path, base_url: "").url }
        .to raise_error(Admin::Stylesheet::Error, /hanami assets compile/)
    end
  end

  it "fails when the manifest has another shape" do
    Dir.mktmpdir do |dir|
      path = Pathname(dir).join("assets.json").tap {|file| file.write('{"app.css": "x"}') }

      expect { Admin::Stylesheet.new(manifest_path: path, base_url: "").url }
        .to raise_error(Admin::Stylesheet::Error, /hanami assets compile/)
    end
  end

  it "reads the manifest of the app by default" do
    expect(Admin::Slice["stylesheet"].url).to match(%r{/assets/app(-[\w-]+)?\.css\z})
  end
end
