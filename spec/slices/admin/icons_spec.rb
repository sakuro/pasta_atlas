# frozen_string_literal: true

require "tmpdir"

RSpec.describe Admin::Icons do
  describe ".svg" do
    it "returns the icon with the size, so that no style is needed" do
      svg = Admin::Icons.svg(:github, size: 20)

      expect(svg).to start_with("<svg ")
      expect(svg).to include('width="20"', 'height="20"', 'fill="currentColor"', 'aria-hidden="true"')
    end

    it "keeps the attribution of the icon" do
      expect(Admin::Icons.svg(:github, size: 16)).to include("Font Awesome Free")
    end

    it "carries nothing the content security policy forbids" do
      svg = Admin::Icons.svg(:users, size: 16)

      expect(svg).not_to include("style=", "<script")
    end

    it "finds the icons with a hyphen in the file name by an underscore" do
      expect(Admin::Icons.svg(:magnifying_glass, size: 16)).to start_with("<svg ")
    end

    it "refuses an unknown icon" do
      expect { Admin::Icons.svg(:nothing, size: 16) }.to raise_error(ArgumentError, /nothing/)
    end

    it "renders every icon of the admin pages as an SVG without style or script" do
      %i[github discord steam users magnifying_glass trash].each do |name|
        svg = Admin::Icons.svg(name, size: 16)

        expect(svg).to start_with("<svg ")
        expect(svg).not_to include("style=", "<script")
      end
    end

    it "refuses a size that is not a positive Integer, since it goes into markup" do
      ['1" onload="x', nil, 0, -1].each do |size|
        expect { Admin::Icons.svg(:github, size:) }.to raise_error(ArgumentError, /size/)
      end
    end
  end

  describe ".load_sources" do
    it "refuses a directory without SVG files" do
      Dir.mktmpdir do |dir|
        expect { Admin::Icons.load_sources(Pathname(dir)) }.to raise_error(ArgumentError, /no SVG file/)
      end
    end

    it "refuses a file that does not start with the svg tag" do
      Dir.mktmpdir do |dir|
        Pathname(dir).join("broken.svg").write("<?xml version=\"1.0\"?><svg></svg>")

        expect { Admin::Icons.load_sources(Pathname(dir)) }.to raise_error(ArgumentError, /broken\.svg/)
      end
    end
  end
end
