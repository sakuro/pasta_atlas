# auto_register: false
# frozen_string_literal: true

module Admin
  # Font Awesome Free icons (CC BY 4.0), kept as the SVG files of the npm package in icons/ with
  # their attribution. They are inlined, since the fonts of the public site are served without CORS
  # headers and the admin pages are not on its origin.
  module Icons
    # Reads the SVG files of the directory: file name without .svg, hyphens as underscores => the SVG.
    # Fails at load time, since `svg` relies on every file starting with `<svg `.
    #
    # @raise [ArgumentError] when the directory has no SVG file or a file does not start with `<svg `
    def self.load_sources(directory)
      paths = directory.glob("*.svg")
      raise ArgumentError, "no SVG file in #{directory}" if paths.empty?

      paths.to_h {|path|
        source = path.read.strip
        raise ArgumentError, "#{path} does not start with <svg " unless source.start_with?("<svg ")

        [path.basename(".svg").to_s.tr("-", "_").to_sym, source.freeze]
      }.freeze
    end

    SOURCES = load_sources(Pathname(__dir__).join("icons"))
    private_constant :SOURCES

    # The size goes into attributes: the content security policy allows no `style` attribute.
    #
    # @raise [ArgumentError] when there is no such icon or the size is not a positive Integer
    def self.svg(name, size:)
      raise ArgumentError, "size must be a positive Integer: #{size.inspect}" unless size.is_a?(Integer) && size.positive?

      source = SOURCES[name]
      raise ArgumentError, "no icon named #{name}" unless source

      source.sub("<svg ", %(<svg width="#{size}" height="#{size}" fill="currentColor" aria-hidden="true" ))
    end
  end
end
