# frozen_string_literal: true

RSpec.describe Admin::Middleware::DevOperator do
  let(:arn) { "arn:aws:sts::000000000000:assumed-role/pasta-atlas-local-admin/dev" }
  let(:inner) { ->(env) { [200, {}, [env["HTTP_X_AMZN_REQUEST_CONTEXT"].to_s]] } }

  def call(middleware, env={}) = middleware.call(env).last.first

  it "sets the operator in development when there is no request context" do
    middleware = Admin::Middleware::DevOperator.new(inner, arn, development: true)

    expect(JSON.parse(call(middleware)).dig("authorizer", "iam", "userArn")).to eq(arn)
  end

  it "keeps the request context a request carries" do
    middleware = Admin::Middleware::DevOperator.new(inner, arn, development: true)

    expect(call(middleware, "HTTP_X_AMZN_REQUEST_CONTEXT" => "given")).to eq("given")
  end

  it "does nothing outside development, whatever the variable says" do
    middleware = Admin::Middleware::DevOperator.new(inner, arn, development: false)

    expect(call(middleware)).to eq("")
  end

  it "does nothing without an operator" do
    middleware = Admin::Middleware::DevOperator.new(inner, nil, development: true)

    expect(call(middleware)).to eq("")
  end
end
