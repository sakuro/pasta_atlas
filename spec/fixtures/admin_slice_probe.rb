# frozen_string_literal: true

# Run in a separate process by spec/admin_slice_loading_spec.rb: which slices a process loads is
# fixed when the app is prepared, from HANAMI_SLICES. Writes the result to the file named by the
# first argument.
require "hanami/prepare"
require "json"
require "rack/mock"

context = JSON.generate({authorizer: {iam: {userArn: "arn:aws:sts::123456789012:assumed-role/r/alice"}}})
response = Rack::MockRequest.new(Hanami.app).get("/admin", "HTTP_X_AMZN_REQUEST_CONTEXT" => context)

Pathname(ARGV.first).write(JSON.generate(slices: Hanami.app.slices.keys, status: response.status))
