# auto_register: false
# frozen_string_literal: true

require "dry/monads"
require "hanami/action"
require "json"

module PastaAtlas
  class Action < Hanami::Action
    include Deps["resolvers.actor_resolver", "routes"]
    include Dry::Monads[:result]

    # An unparsable JSON body, including one with a duplicate key (json 3 rejects those), would
    # otherwise reach the user as a 500.
    handle_exception Hanami::Action::BodyParsingError => :handle_body_parsing_error

    private def handle_body_parsing_error(_request, _response, _exception) = halt :bad_request

    before :reject_body_overriding_router_params

    # A body key that repeats a path or query parameter is a malformed request: hanami-action would
    # silently prefer the path parameter over the body, and the body over the query string.
    private def reject_body_overriding_router_params(request, _response)
      router_keys = request.env.fetch("router.params", {}).keys.map(&:to_s)
      body_keys = request.env.fetch(Hanami::Action::ACTION_BODY_PARAMS, {}).keys.map(&:to_s)
      halt :bad_request if router_keys.intersect?(body_keys)
    end

    # A CSRF token that does not match is almost always one of a session that has ended, for example
    # by signing out in another tab. Hanami clears the session and raises, which reaches the client
    # as a 500; answering 401 instead lets the client tell the user that the session has ended.
    private def handle_invalid_csrf_token(_request, response)
      response.session.clear
      halt :unauthorized
    end

    private def json_response(response, data, status: :ok)
      response.status = status
      response.headers["Content-Type"] = "application/json"
      response.body = JSON.generate(data)
    end

    private def current_actor(request) = actor_resolver.call(request.session[:user_id])
  end
end
