# frozen_string_literal: true

module Admin
  class Routes < Hanami::Routes
    # `to:` is relative to the mount of the slice: this answers Location: /admin/users.
    redirect "/", to: "/users", code: 302

    get "/users", to: "users.index"
    get "/users/:name", to: "users.show"
    delete "/users/:name", to: "users.destroy"
  end
end
