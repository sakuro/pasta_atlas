# frozen_string_literal: true

RSpec.describe "Layout of the admin pages", :db, type: :request do
  let(:operator_arn) { "arn:aws:sts::123456789012:assumed-role/admin/sakuro" }
  let(:request_context) { JSON.generate({authorizer: {iam: {userArn: operator_arn}}}) }

  before do
    Factory[:user, name: "alice"]
    header "x-amzn-request-context", request_context
  end

  ["/admin/users", "/admin/users/alice"].each do |path|
    it "shows the sidebar, the active section and the stylesheet on #{path}" do
      get path

      body = last_response.body
      expect(body).to include(%(<p class="is-size-7" title="#{operator_arn}">sakuro</p>))
      expect(body).to include('<a href="/admin/users" class="is-active">')
      expect(body).to include(%(<link rel="stylesheet" href="#{Admin::Slice["stylesheet"].url}">))
    end
  end

  # No admin page outside /admin/users exists yet, so the unlit state is not requestable; the
  # helper that decides it is covered below.
  it "does not mark a path outside the section as current" do
    context = Admin::Views::Context.allocate
    allow(context).to receive(:request).and_return(instance_double(Hanami::Action::Request, path: "/admin/usersX"))

    expect(context.current_section?("/admin/users")).to be(false)
  end
end
