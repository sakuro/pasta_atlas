# frozen_string_literal: true

RSpec.describe PastaAtlas::Actions::Auth::Session::Destroy do
  # Hanami leaves the CSRF check out of the test environment, so the action adds it itself.
  let(:action_class) do
    Class.new(PastaAtlas::Actions::Auth::Session::Destroy) do
      before :verify_csrf_token
    end
  end

  let(:session) { {"_csrf_token" => "token-of-the-session", "user_id" => 1} }

  def sign_out(token) = action_class.new.call("REQUEST_METHOD" => "DELETE", "rack.session" => session, "_csrf_token" => token)

  it "clears the session and redirects to the top page" do
    response = sign_out("token-of-the-session")

    expect(response.status).to eq(302)
    expect(response.headers["Location"]).to eq("/")
    expect(response.session.to_h).not_to have_key("user_id")
  end

  it "signs out the same way with the token of a session that has already ended" do
    response = sign_out("token-of-an-ended-session")

    expect(response.status).to eq(302)
    expect(response.headers["Location"]).to eq("/")
    expect(response.session.to_h).not_to have_key("user_id")
  end
end
