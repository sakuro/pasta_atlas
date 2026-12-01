# frozen_string_literal: true

RSpec.describe PastaAtlas::Operations::Registrations::Create do
  let(:user_repo) { instance_double(PastaAtlas::Repos::UserRepo) }
  let(:user_profile_repo) { instance_double(PastaAtlas::Repos::UserProfileRepo) }
  let(:user_preference_repo) { instance_double(PastaAtlas::Repos::UserPreferenceRepo) }
  let(:credential_repo) { instance_double(PastaAtlas::Repos::CredentialRepo) }
  let(:import_avatar) { instance_double(PastaAtlas::Operations::Registrations::ImportAvatar) }
  let(:system_user_names) { %w[guest api admin] }
  let(:operation) do
    PastaAtlas::Operations::Registrations::Create.new(
      user_repo:,
      user_profile_repo:,
      user_preference_repo:,
      credential_repo:,
      import_avatar:,
      system_user_names:
    )
  end

  let(:user) { double("User", id: 1, name: "alice") }

  describe "#call" do
    context "when the name is empty" do
      it "returns failure with :invalid and error key" do
        result = operation.call(name: "", timezone: "UTC", provider: "github", uid: "123", avatar_url: "")

        expect(result).to be_failure
        expect(result.failure).to eq([:invalid, "error-username-blank"])
      end
    end

    context "when the name is too long" do
      it "returns failure with :invalid and error key" do
        result = operation.call(name: "a" * 16, timezone: "UTC", provider: "github", uid: "123", avatar_url: "")

        expect(result).to be_failure
        expect(result.failure).to eq([:invalid, "error-username-too-long"])
      end
    end

    context "when the name contains invalid characters" do
      it "returns failure with :invalid and error key" do
        result = operation.call(name: "alice!", timezone: "UTC", provider: "github", uid: "123", avatar_url: "")

        expect(result).to be_failure
        expect(result.failure).to eq([:invalid, "error-username-invalid-chars"])
      end
    end

    context "when the name is reserved" do
      it "returns failure with :invalid and error key" do
        result = operation.call(name: "admin", timezone: "UTC", provider: "github", uid: "123", avatar_url: "")

        expect(result).to be_failure
        expect(result.failure).to eq([:invalid, "error-username-reserved"])
      end
    end

    context "when the name is already taken" do
      before { allow(user_repo).to receive(:find_by_name).with("alice").and_return(user) }

      it "returns failure with :invalid and error key" do
        result = operation.call(name: "alice", timezone: "UTC", provider: "github", uid: "123", avatar_url: "")

        expect(result).to be_failure
        expect(result.failure).to eq([:invalid, "error-username-taken"])
      end
    end

    context "when registration succeeds" do
      before do
        allow(user_repo).to receive(:find_by_name).with("alice").and_return(nil)
        allow(user_repo).to receive(:transaction).and_yield
        allow(user_repo).to receive(:create).with(name: "alice").and_return(user)
        allow(user_profile_repo).to receive(:create).with(user_id: 1)
        allow(user_preference_repo).to receive(:create).with(user_id: 1, timezone: "Asia/Tokyo")
        allow(credential_repo).to receive(:create).with(user_id: 1, provider: "github", uid: "123")
        allow(import_avatar).to receive(:call).with(user:, avatar_url: "http://example.com/avatar.jpg").and_return(Failure(:error))
      end

      it "returns success with the created user" do
        result = operation.call(name: "alice", timezone: "Asia/Tokyo", provider: "github", uid: "123", avatar_url: "http://example.com/avatar.jpg")

        expect(result).to be_success
        expect(result.value!).to eq(user)
      end

      it "registers the name without the whitespace at its edges" do
        operation.call(name: " alice\t", timezone: "Asia/Tokyo", provider: "github", uid: "123", avatar_url: "http://example.com/avatar.jpg")

        expect(user_repo).to have_received(:create).with(name: "alice")
      end
    end
  end

  describe "#call against the database", :db do
    let(:user_repo) { Hanami.app["repos.user_repo"] }
    let(:operation) { PastaAtlas::Operations::Registrations::Create.new(user_repo:) }
    let(:credential_repo) { Hanami.app["repos.credential_repo"] }

    def row_counts = %w[users user_profiles user_preferences credentials].to_h {|name| [name, Hanami.app["relations.#{name}"].count] }

    def register = operation.call(name: "alice", timezone: "UTC", provider: "github", uid: "123", avatar_url: "")

    context "when the name is registered between the check and the insert" do
      before do
        Factory[:user, name: "alice"]
        # Lets the check pass as if the other registration had not committed yet.
        allow(user_repo).to receive(:find_by_name).with("alice").and_return(nil)
      end

      it "returns failure with :invalid and error-username-taken, leaving no rows behind" do
        counts = row_counts
        result = register

        expect(result).to be_failure
        expect(result.failure).to eq([:invalid, "error-username-taken"])
        expect(row_counts).to eq(counts)
      end
    end

    context "when the OAuth identity is registered between the check and the insert" do
      before do
        other = Factory[:user, name: "bob"]
        credential_repo.create(user_id: other.id, provider: "github", uid: "123")
      end

      it "raises the unique constraint error, leaving no rows behind" do
        counts = row_counts

        expect { register }.to raise_error(ROM::SQL::UniqueConstraintError)
        expect(row_counts).to eq(counts)
      end
    end
  end
end
