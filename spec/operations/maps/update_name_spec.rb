# frozen_string_literal: true

RSpec.describe PastaAtlas::Operations::Maps::UpdateName do
  let(:map_repo) { instance_double(PastaAtlas::Repos::MapRepo) }
  let(:operation) { PastaAtlas::Operations::Maps::UpdateName.new(map_repo:) }

  let(:owner) { PastaAtlas::Actor::SignedIn[user_id: 1] }
  let(:map) { double("Map", id: 10, ulid: "01MAP1", user_id: 1) }
  let(:renamed_map) { double("Map", id: 10, display_name: "New Name") }

  before do
    allow(map_repo).to receive(:find_by_ulid).with("01MAP1").and_return(map)
    allow(map_repo).to receive(:update_display_name)
  end

  describe "#call" do
    context "when the actor is anonymous" do
      it "returns failure with :unauthorized and renames nothing" do
        result = operation.call(ulid: "01MAP1", display_name: "New Name", actor: PastaAtlas::Actor::Anonymous[])

        expect(result.failure).to eq(:unauthorized)
        expect(map_repo).not_to have_received(:update_display_name)
      end
    end

    context "when the map is not found" do
      before { allow(map_repo).to receive(:find_by_ulid).with("NOTFOUND").and_return(nil) }

      it "returns failure with :not_found" do
        result = operation.call(ulid: "NOTFOUND", display_name: "New Name", actor: owner)

        expect(result.failure).to eq(:not_found)
      end
    end

    context "when the actor does not own the map" do
      let(:other) { PastaAtlas::Actor::SignedIn[user_id: 99] }

      it "returns failure with :forbidden and renames nothing" do
        result = operation.call(ulid: "01MAP1", display_name: "New Name", actor: other)

        expect(result.failure).to eq(:forbidden)
        expect(map_repo).not_to have_received(:update_display_name)
      end

      it "returns :forbidden before validating the name" do
        result = operation.call(ulid: "01MAP1", display_name: "", actor: other)

        expect(result.failure).to eq(:forbidden)
      end
    end

    context "when the name is empty" do
      it "returns Failure([:invalid, message])" do
        result = operation.call(ulid: "01MAP1", display_name: "", actor: owner)

        expect(result.failure).to eq([:invalid, "error-map-name-blank"])
      end
    end

    context "when the name is only whitespace" do
      it "returns Failure([:invalid, message])" do
        result = operation.call(ulid: "01MAP1", display_name: " 　", actor: owner)

        expect(result.failure).to eq([:invalid, "error-map-name-blank"])
      end
    end

    context "when the name exceeds 30 grapheme clusters" do
      it "returns Failure([:invalid, message])" do
        result = operation.call(ulid: "01MAP1", display_name: "あ" * 31, actor: owner)

        expect(result.failure).to eq([:invalid, "error-map-name-too-long"])
      end
    end

    context "when the name contains disallowed characters" do
      it "returns Failure([:invalid, message])" do
        result = operation.call(ulid: "01MAP1", display_name: "bad\tname", actor: owner)

        expect(result.failure).to eq([:invalid, "error-map-name-invalid-chars"])
      end
    end

    context "when the name is valid" do
      before { allow(map_repo).to receive(:find_by_id!).with(10).and_return(renamed_map) }

      it "renames the map and returns it" do
        result = operation.call(ulid: "01MAP1", display_name: "New Name", actor: owner)

        expect(result.value!).to eq(renamed_map)
        expect(map_repo).to have_received(:update_display_name).with(id: 10, display_name: "New Name")
      end

      it "stores the name without the whitespace at its edges" do
        operation.call(ulid: "01MAP1", display_name: "　New Name ", actor: owner)

        expect(map_repo).to have_received(:update_display_name).with(id: 10, display_name: "New Name")
      end
    end
  end
end
