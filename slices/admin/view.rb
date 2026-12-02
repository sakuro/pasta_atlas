# auto_register: false
# frozen_string_literal: true

require "hanami/view"

module Admin
  class View < Hanami::View
    include Deps["stylesheet"]

    # Only the app's own base view gets this default from Hanami.
    config.layout = "app"

    # The layout is rendered with its own scope; without layout: true the exposure is invisible to it.
    expose :stylesheet_url, layout: true do
      stylesheet.url
    end
  end
end
