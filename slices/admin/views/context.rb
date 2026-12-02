# auto_register: false
# frozen_string_literal: true

module Admin
  module Views
    # Helpers of the templates.
    class Context < Hanami::View::Context
      PROVIDER_ICONS = {"github" => :github, "discord" => :discord, "steam" => :steam}.freeze
      private_constant :PROVIDER_ICONS

      def operator = request.env[Admin::Action::OPERATOR_KEY]

      def search_term_max_length = SearchTerm::MAX_LENGTH

      def users_path(**query) = Paths.users(**query)

      def user_path(name) = Paths.user(name)

      def current_section?(path) = request.path == path || request.path.start_with?("#{path}/")

      def format_date(time)
        return unless time

        time.utc.strftime("%Y-%m-%d")
      end

      # The SVG is markup, not text: it must not be escaped.
      def icon(name, size: 16) = Hanami::View::HTML::SafeString.new(Icons.svg(name, size:))

      # The icon of a sign-in provider; a provider without an icon raises KeyError, so that adding one
      # to the application cannot go unnoticed here. Next to the name as text, the icon is
      # `decorative`: it carries neither a title nor a hidden name.
      def provider_icon(provider, decorative: false)
        svg = Icons.svg(PROVIDER_ICONS.fetch(provider), size: 16)
        html = decorative ? %(<span class="icon">#{svg}</span>) : %(<span class="icon" title="#{provider}">#{svg}<span class="is-sr-only">#{provider}</span></span>)
        Hanami::View::HTML::SafeString.new(html)
      end
    end
  end
end
