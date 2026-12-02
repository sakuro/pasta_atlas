# frozen_string_literal: true

require "hanami/router/inspector"
require "hanami/slice/router"

# Requests every route as each kind of actor against the database, so that an endpoint that skips
# its policy, or a policy that answers the wrong status, shows up here. A route missing from the
# table fails the suite: adding an endpoint means stating who may use it.
RSpec.describe "Authorization of every route", :db, type: :request do
  # Columns: anonymous, another signed-in user, the owner of the resource, and a resource that
  # does not exist (requested by the owner). A row with `everyone:` does not depend on the actor;
  # `signed_in:` stands for both signed-in actors where no resource of someone else is involved.
  routes = {
    "GET /" => {everyone: 200},
    "GET /up" => {everyone: 200},
    "GET /about" => {everyone: 200},
    "GET /auth/register" => {everyone: 200},
    "GET /privacy" => {everyone: 200},
    "GET /terms" => {everyone: 200},
    "GET /@:user_name" => {anonymous: 200, other: 200, owner: 200, missing: 404, system: 404},
    "GET /maps/:map_ulid" => {everyone: 200, missing: 404},

    # The admin pages answer only a caller the IAM-authenticated Function URL identified, which no
    # actor here is; spec/requests/admin covers the operators. /admin only redirects.
    "GET /admin" => {everyone: 302},
    "GET /admin/users" => {everyone: 403},
    "GET /admin/users/:name" => {everyone: 403},
    "DELETE /admin/users/:name" => {everyone: 403},

    "GET /api/v1/auth/current" => {everyone: 200},
    # Answers from session[:pending_auth], which no actor has.
    "GET /api/v1/auth/registration" => {everyone: 403},

    "GET /api/v1/maps" => {everyone: 200},
    "GET /api/v1/maps/:ulid" => {everyone: 200, missing: 404},
    "POST /api/v1/maps/:ulid/deletion_requests" => {anonymous: 401, other: 403, owner: 302, missing: 404},
    "PATCH /api/v1/maps/:ulid/name" => {anonymous: 401, other: 403, owner: 200, missing: 404, body: {display_name: "Renamed"}},
    # A lookup is scoped to the actor's own maps, so another user finds nothing.
    "GET /api/v1/maps/lookup" => {anonymous: 401, other: 404, owner: 200},
    "GET /api/v1/pages/:slug" => {everyone: 200},

    # Starting an upload creates a map of the requester's own, whoever is signed in.
    "POST /api/v1/uploads" => {
      anonymous: 401,
      signed_in: 201,
      body: {metadata: {map_id: "abcd1234", unique_id: "abcd5678", tick: 1}, total_image_count: 1, display_name: "New"}
    },
    "GET /api/v1/uploads/limits" => {everyone: 200},
    # An upload is private to its uploader, so anyone else is told it does not exist. The owner's
    # upload has no verified file yet, so completing it is rejected after authorization.
    "PATCH /api/v1/uploads/:ulid" => {anonymous: 404, other: 404, owner: 422, missing: 404, body: {status: "complete"}},
    "POST /api/v1/uploads/:ulid/presigned_posts" => {
      anonymous: 404, other: 404, owner: 200, missing: 404, body: {filenames: ["s1zoom_4/tile_0_0.jpg"]}
    },
    "POST /api/v1/uploads/:ulid/verify_batch" => {
      anonymous: 404, other: 404, owner: 200, missing: 404, body: {filenames: ["s1zoom_4/tile_0_0.jpg"]}
    },

    "GET /api/v1/users/:user_name" => {anonymous: 200, other: 200, owner: 200, missing: 404, system: 404},
    "DELETE /api/v1/users/:user_name" => {
      anonymous: 401, other: 403, owner: 200, missing: 404, body: ->(user_name) { {confirm_user_name: user_name} }
    },
    "DELETE /api/v1/users/:user_name/avatar" => {anonymous: 401, other: 403, owner: 204, missing: 404},
    "GET /api/v1/users/:user_name/credentials" => {anonymous: 401, other: 403, owner: 200, missing: 404},
    # The owner has no credential to spare, so unlinking is rejected after authorization.
    "DELETE /api/v1/users/:user_name/credentials/:provider" => {anonymous: 401, other: 403, owner: 422, missing: 404},
    "GET /api/v1/users/:user_name/maps" => {anonymous: 200, other: 200, owner: 200, missing: 404, system: 404},
    "GET /api/v1/users/:user_name/preferences" => {anonymous: 401, other: 403, owner: 200, missing: 404},
    "PATCH /api/v1/users/:user_name/preferences" => {
      anonymous: 401, other: 403, owner: 200, missing: 404, body: {relative_timestamps: true}
    },
    "POST /api/v1/users/:user_name/profile/avatar_presigned_post" => {
      anonymous: 401, other: 403, owner: 200, missing: 404, body: {content_type: "image/png"}
    },
    "GET /api/v1/users/:user_name/profile" => {anonymous: 401, other: 403, owner: 200, missing: 404},
    "PATCH /api/v1/users/:user_name/profile" => {
      anonymous: 401, other: 403, owner: 200, missing: 404, body: {display_name: "Owner"}
    },

    # The OAuth callbacks and the sign-up answer from the OmniAuth data or session[:pending_auth];
    # without them they are rejected whoever asks.
    "GET /auth/discord/callback" => {everyone: 302},
    "GET /auth/failure" => {everyone: 302},
    "GET /auth/github/callback" => {everyone: 302},
    "POST /auth/register" => {everyone: 403, body: {name: "newcomer", terms: true}},
    "DELETE /auth/session" => {everyone: 302},
    "POST /auth/steam/callback" => {everyone: 302},
    "GET /*path" => {everyone: 404}
  }

  actors = %i[anonymous other owner]

  let(:owner) { Factory[:user, name: "owner"] }
  let(:other) { Factory[:user, name: "other"] }
  let(:system_user) { Factory[:user, name: "compilatron"] }
  let(:map) { Factory[:map, user_id: owner.id] }
  let(:upload) do
    generation = Factory[:generation, map_id: map.id]
    Factory[:upload, generation_id: generation.id].tap {|upload| Factory[:upload_event, upload_id: upload.id] }
  end

  before do
    # The map page and the map detail need a generation whose upload is complete.
    generation = Factory[:generation, map_id: map.id]
    complete = Factory[:upload, generation_id: generation.id]
    Factory[:upload_event, upload_id: complete.id, event_type: "pending", occurred_at: Time.now - 2]
    Factory[:upload_event, upload_id: complete.id, event_type: "complete", occurred_at: Time.now - 1]
  end

  # The OAuth callbacks are requested without an OAuth flow, which OmniAuth logs as an error.
  around do |example|
    logger = OmniAuth.config.logger
    OmniAuth.config.logger = Logger.new(IO::NULL)
    example.run
  ensure
    OmniAuth.config.logger = logger
  end

  def user_for(actor) = {anonymous: nil, other:, owner:}[actor]

  def path_for(template, target)
    {
      ":user_name" => {missing: "nobody", system: system_user.name}.fetch(target, owner.name),
      ":map_ulid" => target == :missing ? "01NOSUCHMAP0000000000000000" : map.ulid,
      ":ulid" => if template.start_with?("/api/v1/uploads/")
                   target == :missing ? "01NOSUCHUPLOAD0000000000000" : upload.ulid
                 else
                   target == :missing ? "01NOSUCHMAP0000000000000000" : map.ulid
                 end,
      ":slug" => "about",
      ":provider" => "github",
      ":name" => "alice",
      "*path" => "no/such/page"
    }.reduce(template) {|path, (param, value)| path.sub(param, value) }
  end

  def request_as(actor, route, expectation, target)
    http_method, template = route.split(" ", 2)
    session = actor ? {"user_id" => actor.id} : {}
    body = expectation[:body]
    body = body.call(path_for(":user_name", target)) if body.respond_to?(:call)
    params = route == "GET /api/v1/maps/lookup" ? {mapshot_map_id: map.mapshot_map_id} : {}

    if body
      header "Content-Type", "application/json"
      custom_request(http_method, path_for(template, target), JSON.generate(body), "rack.session" => session)
    else
      custom_request(http_method, path_for(template, target), params, "rack.session" => session)
    end
    last_response.status
  end

  it "lists every route of the application", routes: routes.keys do |example|
    app = Hanami.app
    listed = []
    # Hanami::Slice::Router is how the app builds its router; a second one with an inspector lists
    # the routes without touching the router the app serves.
    Hanami::Slice::Router.new(
      inspector: Hanami::Router::Inspector.new(routes: listed),
      inflector: app.inflector,
      routes: app.routes,
      resolver: app.config.router.resolver.new(slice: app)
    ) do
      # No middleware: this router is only inspected.
    end

    expect(example.metadata[:routes]).to match_array(listed.filter_map {|route| "#{route.http_method} #{route.path}" unless route.http_method == "HEAD" })
  end

  routes.each do |route, expectation|
    describe route do
      actors.map {|actor| [actor, expectation[actor] || (expectation[:signed_in] unless actor == :anonymous) || expectation[:everyone]] }.each do |actor, status|
        next unless status

        it "answers #{status} to #{actor}" do
          expect(request_as(user_for(actor), route, expectation, :existing)).to eq(status)
        end
      end

      if expectation.key?(:missing)
        it "answers #{expectation[:missing]} for a resource that does not exist" do
          expect(request_as(owner, route, expectation, :missing)).to eq(expectation[:missing])
        end
      end

      if expectation.key?(:system)
        it "answers #{expectation[:system]} for a system user" do
          expect(request_as(owner, route, expectation, :system)).to eq(expectation[:system])
        end
      end
    end
  end
end
