# frozen_string_literal: true

# Run in a separate process by spec/admin_content_security_policy_spec.rb: the policy is built when
# the slice class is loaded, from APP_BASE_URL. Requests the list of users as an operator (the list
# needs no data) and writes the status, the policy and the stylesheet link of the page to the file
# named by the first argument.
# The request reads the test database, so PostgreSQL must be running.
require "hanami/prepare"
require "json"
require "rack/mock"

context = JSON.generate({authorizer: {iam: {userArn: "arn:aws:sts::123456789012:assumed-role/admin/probe"}}})
response = Rack::MockRequest.new(Hanami.app).get(
  "/admin/users",
  "HTTP_X_AMZN_REQUEST_CONTEXT" => context,
  "HTTP_SEC_FETCH_SITE" => "same-origin"
)
link = response.body[/<link[^>]*rel="stylesheet"[^>]*>/]
stylesheet = link && link[/href="([^"]*)"/, 1]

Pathname(ARGV.first).write(
  JSON.generate(status: response.status, csp: response["content-security-policy"], stylesheet:)
)
