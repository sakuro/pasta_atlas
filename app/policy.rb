# auto_register: false
# frozen_string_literal: true

require "dry/monads"

module PastaAtlas
  # What an actor may do with a resource. A subclass declares RULES and defines view? and
  # permitted?(rule); it is given everything it needs and does not access the database.
  class Policy
    include Dry::Monads[:result]
    extend Dry::Monads[:result]

    def self.require_signed_in(actor) = actor.signed_in? ? Success(actor.user_id) : Failure(:unauthorized)

    def initialize(actor, resource)
      @actor = actor
      @resource = resource
    end

    # Viewing is checked first, so that whether a resource exists is told only to those who may
    # view it; an anonymous actor learns nothing more than a missing resource would tell.
    def authorize(rule)
      check_rule(rule)
      return Failure(:not_found) unless view?
      return Success(resource) if rule == :view
      return Failure(:unauthorized) unless actor.signed_in?

      permitted?(rule) ? Success(resource) : Failure(:forbidden)
    end

    def allowed?(rule) = authorize(rule).success?

    def permissions = self.class::RULES.to_h {|rule| [rule, allowed?(rule)] }

    private attr_reader :actor
    private attr_reader :resource

    private def check_rule(rule)
      return if rule == :view || self.class::RULES.include?(rule)

      raise ArgumentError, "#{self.class} has no rule #{rule.inspect}"
    end
  end
end
