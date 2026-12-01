# frozen_string_literal: true

RSpec.describe PastaAtlas::Action do
  describe "a request whose CSRF token does not match the session" do
    # Hanami leaves the CSRF check out of the test environment, so the action adds it itself.
    let(:action_class) do
      Class.new(PastaAtlas::Action) do
        before :verify_csrf_token

        def handle(_request, response) = response.body = "handled"
      end
    end

    let(:session) { {"_csrf_token" => "token-of-the-session", "user_id" => 1} }

    def request(token) = action_class.new.call("REQUEST_METHOD" => "PATCH", "rack.session" => session, "HTTP_X_CSRF_TOKEN" => token)

    it "is answered 401 instead of raising" do
      response = request("token-of-an-ended-session")

      expect(response.status).to eq(401)
      expect(response.body).not_to eq(["handled"])
    end

    it "clears the session" do
      response = request("token-of-an-ended-session")

      expect(response.session.to_h).to be_empty
    end

    it "lets a request with the matching token through" do
      expect(request("token-of-the-session").body).to eq(["handled"])
    end
  end
end
