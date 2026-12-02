# frozen_string_literal: true

require "aws-sdk-sqs"

RSpec.describe "Deleting a user in the admin interface", :db, type: :request do
  let(:operator_arn) { "arn:aws:sts::123456789012:assumed-role/pasta-atlas-production-admin/sakuro" }
  let(:request_context) { JSON.generate({authorizer: {iam: {userArn: operator_arn}}}) }
  let(:sqs_client) { Hanami.app["sqs.client"] }
  let(:logger) { Hanami.app["logger"] }
  let(:connection) { Admin::Slice["db.gateway"].connection }
  let!(:alice) { Factory[:user, name: "alice"] }

  before do
    header "x-amzn-request-context", request_context
    header "Sec-Fetch-Site", "same-origin"
    allow(sqs_client).to receive(:send_message)
    allow(logger).to receive(:info)
  end

  def delete_user(name, confirmation) = post("/admin/users/#{name}", {"_method" => "delete", "confirmation" => confirmation})

  def user_exists?(name) = connection[:users].where(name:).any?

  context "when the typed name matches" do
    let!(:map) { Factory[:map, user_id: alice.id] }

    before do
      Factory[:generation, map_id: map.id]
      delete_user("alice", "alice")
    end

    it "deletes the user and goes back to the list with a notice" do
      expect(user_exists?("alice")).to be(false)
      expect(last_response.status).to be(303)
      expect(last_response.headers["Location"]).to eq("/admin/users?deleted=alice")
    end

    it "queues the S3 prefixes of the maps and the avatar for the cleanup function" do
      queue_url = Hanami.app["settings"].sqs_s3_cleanup_queue_url

      expect(sqs_client).to have_received(:send_message).with(queue_url:, message_body: "alice/maps/#{map.mapshot_map_id}/")
      expect(sqs_client).to have_received(:send_message).with(queue_url:, message_body: "alice/avatar/")
    end

    it "writes the audit line" do
      expect(logger).to have_received(:info).with(
        hash_including(event: "admin.user.delete", operator: operator_arn, result: "deleted", user: "alice", maps: 1, generations: 1)
      )
    end

    it "writes nothing but the operator, the event, the result, the user id and name and the two counts" do
      expect(logger).to have_received(:info).with(
        {event: "admin.user.delete", operator: operator_arn, result: "deleted", user_id: alice.id, user: "alice", maps: 1, generations: 1}
      )
    end
  end

  it "accepts the name with white space around it, as pasted" do
    delete_user("alice", " alice\n")

    expect(user_exists?("alice")).to be(false)
  end

  context "when the typed name does not match" do
    ["bob", "Alice", "", "ali ce"].each do |typed|
      it "refuses #{typed.inspect}, shows the page again with the reason and deletes nothing" do
        delete_user("alice", typed)

        expect(last_response.status).to be(422)
        expect(last_response.body).to include("does not match")
        expect(user_exists?("alice")).to be(true)
        expect(sqs_client).not_to have_received(:send_message)
        expect(logger).to have_received(:info).with(hash_including(event: "admin.user.delete", result: "name_mismatch", user: "alice"))
      end
    end

    it "refuses when no name was typed" do
      post "/admin/users/alice", {"_method" => "delete"}

      expect(last_response.status).to be(422)
      expect(user_exists?("alice")).to be(true)
    end

    it "keeps the typed text out of the audit line" do
      delete_user("alice", "hunter2-secret")

      expect(logger).not_to have_received(:info).with(hash_including(confirmation: anything))
      expect(logger).to have_received(:info).with(
        {event: "admin.user.delete", operator: operator_arn, result: "name_mismatch", user_id: alice.id, user: "alice", maps: 0, generations: 0}
      )
    end
  end

  describe "a refused deletion" do
    it "renders the page of the user with the reason, the dialog and the headers of the other admin pages" do
      delete_user("alice", "bob")

      expect(last_response.status).to be(422)
      expect(last_response.body).to include("does not match", %(<dialog id="delete-dialog" aria-labelledby="delete-dialog-title">), %(action="/admin/users/alice"))
      expect(last_response.headers["Cache-Control"]).to eq("no-store, private")
      expect(last_response.headers["X-Frame-Options"]).to eq("DENY")
      expect(last_response.headers["Content-Security-Policy"]).to include("default-src 'none'")
    end

    it "does the same when the cleanup cannot be queued" do
      allow(sqs_client).to receive(:send_message).and_raise(Aws::SQS::Errors::ServiceError.new(nil, "down"))

      delete_user("alice", "alice")

      expect(last_response.status).to be(502)
      expect(last_response.body).to include("still exists", %(<dialog id="delete-dialog" aria-labelledby="delete-dialog-title">))
      expect(last_response.headers["Cache-Control"]).to eq("no-store, private")
    end
  end

  it "keeps the user when the cleanup cannot be queued" do
    allow(sqs_client).to receive(:send_message).and_raise(Aws::SQS::Errors::ServiceError.new(nil, "down"))

    delete_user("alice", "alice")

    expect(last_response.status).to be(502)
    expect(last_response.body).to include("still exists")
    expect(user_exists?("alice")).to be(true)
    expect(logger).to have_received(:info).with(hash_including(event: "admin.user.delete", result: "failed", user: "alice"))
  end

  it "answers 404 for an unknown user and a system user, and deletes nothing" do
    Factory[:user, name: "compilatron"]

    delete_user("nobody", "nobody")
    expect(last_response.status).to be(404)

    delete_user("compilatron", "compilatron")
    expect(last_response.status).to be(404)
    expect(user_exists?("compilatron")).to be(true)
    expect(sqs_client).not_to have_received(:send_message)
  end

  it "answers 404 for a name that is not valid text or contains NUL, and deletes nothing" do
    delete_user("%FF", "alice")
    expect(last_response.status).to be(404)

    delete_user("%00", "alice")
    expect(last_response.status).to be(404)

    expect(user_exists?("alice")).to be(true)
    expect(sqs_client).not_to have_received(:send_message)
  end

  describe "a cleanup that fails after some prefixes were queued" do
    let(:reason) do
      "The deletion could not be completed. The user still exists, but some of their files " \
        "may already be scheduled for deletion. Delete the user again to finish."
    end

    before do
      Factory[:map, user_id: alice.id]
      Factory[:map, user_id: alice.id]
      calls = 0
      allow(sqs_client).to receive(:send_message) do
        calls += 1
        raise Aws::SQS::Errors::ServiceError.new(nil, "down") if calls == 2
      end
    end

    it "keeps the user, says that files may already be scheduled, and sent only the first message" do
      delete_user("alice", "alice")

      expect(last_response.status).to be(502)
      expect(last_response.body).to include(reason)
      expect(user_exists?("alice")).to be(true)
      expect(sqs_client).to have_received(:send_message).twice
      expect(logger).to have_received(:info).with(hash_including(event: "admin.user.delete", result: "failed", user: "alice"))
    end
  end

  describe "an exception the operation does not handle" do
    def expect_error_line(error_class)
      expect(logger).to have_received(:info).with(
        {
          event: "admin.user.delete",
          operator: operator_arn,
          result: "error",
          user_id: alice.id,
          user: "alice",
          maps: 0,
          generations: 0,
          error: error_class
        }
      )
    end

    it "records the class of a networking error and raises it" do
      allow(sqs_client).to receive(:send_message)
        .and_raise(Seahorse::Client::NetworkingError.new(StandardError.new("boom"), "boom"))

      expect { delete_user("alice", "alice") }.to raise_error(Seahorse::Client::NetworkingError)

      expect_error_line("Seahorse::Client::NetworkingError")
      expect(user_exists?("alice")).to be(true)
    end

    it "records the class of a database error and raises it, without the message" do
      # The container builds a repo for each resolution, so the instance the operation uses cannot be
      # stubbed; every instance built from here on fails.
      allow(PastaAtlas::Repos::UserRepo).to receive(:new).and_wrap_original do |original, *args, **options|
        original.call(*args, **options).tap {|repo| allow(repo).to receive(:destroy).and_raise(Sequel::DatabaseError, "boom") }
      end

      expect { delete_user("alice", "alice") }.to raise_error(Sequel::DatabaseError)

      expect_error_line("Sequel::DatabaseError")
      expect(logger).not_to have_received(:info).with(hash_including(error: "boom"))
    end
  end

  describe "requests that are not a valid deletion" do
    it "answers 405 to a plain POST to the user path, and deletes nothing" do
      post "/admin/users/alice", {"confirmation" => "alice"}

      expect(last_response.status).to be(405)
      expect(user_exists?("alice")).to be(true)
      expect(sqs_client).not_to have_received(:send_message)
    end

    it "answers 422 when the confirmation is an array or a hash" do
      post "/admin/users/alice", {"_method" => "delete", "confirmation" => ["alice"]}
      expect(last_response.status).to be(422)

      post "/admin/users/alice", {"_method" => "delete", "confirmation" => {"a" => "alice"}}
      expect(last_response.status).to be(422)

      expect(user_exists?("alice")).to be(true)
      expect(sqs_client).not_to have_received(:send_message)
    end

    it "answers 422 for the full-width look-alike of the name" do
      delete_user("alice", "ａｌｉｃｅ")

      expect(last_response.status).to be(422)
      expect(user_exists?("alice")).to be(true)
      expect(sqs_client).not_to have_received(:send_message)
    end

    it "answers 303 and then 404 to a double submit, and queues nothing the second time" do
      delete_user("alice", "alice")
      expect(last_response.status).to be(303)

      delete_user("alice", "alice")
      expect(last_response.status).to be(404)
      expect(sqs_client).to have_received(:send_message).once
    end
  end

  describe "the origin of the request" do
    it "refuses a request that says it comes from another site" do
      header "Sec-Fetch-Site", "same-site"
      delete_user("alice", "alice")

      expect(last_response.status).to be(403)
      expect(user_exists?("alice")).to be(true)
    end

    it "refuses a request that says nothing about where it comes from" do
      header "Sec-Fetch-Site", nil
      delete_user("alice", "alice")

      expect(last_response.status).to be(403)
      expect(user_exists?("alice")).to be(true)
    end

    it "refuses a request without an operator" do
      header "x-amzn-request-context", nil
      delete_user("alice", "alice")

      expect(last_response.status).to be(403)
      expect(user_exists?("alice")).to be(true)
    end
  end
end
