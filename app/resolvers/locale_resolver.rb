# frozen_string_literal: true

module PastaAtlas
  module Resolvers
    class LocaleResolver
      include Deps[
        "locale.supported_locales",
        load_preferences: "operations.user.preferences.load"
      ]

      def call(actor:, accept_language: nil) = preferred(actor) || negotiate(accept_language)

      private def preferred(actor)
        return unless actor.signed_in?

        load_preferences.call(user_id: actor.user_id).value!.locale
      end

      private def negotiate(header)
        return "en" unless header

        tags = header.split(",").filter_map {|part| weighted_tag(part) }.sort_by {|_, q| -q }.map(&:first)

        tags.each do |tag|
          return tag if supported_locales.include?(tag)

          lang = tag.split("-").first
          return lang if supported_locales.include?(lang)
        end
        "en"
      end

      # The header is client input, so a part with a malformed q-value is skipped instead of
      # failing the request.
      private def weighted_tag(part)
        tag, *params = part.split(";").map(&:strip)
        return if tag.nil? || tag.empty?

        # Parameter names are case-insensitive (RFC 9110).
        q_value = params.filter_map {|param| param[/\Aq\s*=\s*(.*)\z/i, 1] }.first
        q = q_value ? Float(q_value, exception: false) : 1.0
        [tag, q] if q
      end
    end
  end
end
