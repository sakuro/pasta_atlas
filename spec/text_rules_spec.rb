# frozen_string_literal: true

require "json"

RSpec.describe PastaAtlas::TextRules do
  let(:rules) do
    {
      "name" => PastaAtlas::TextRules::NAME,
      "display_name" => PastaAtlas::TextRules::DISPLAY_NAME,
      "map_name" => PastaAtlas::TextRules::MAP_NAME
    }
  end

  # Shared with frontend/lib/text-rules.test.ts, so both sides agree on every case.
  JSON.parse(SPEC_ROOT.join("fixtures/text_rules.json").read).each do |c|
    it "#{c["rule"]}: #{c["note"]}" do
      result = rules[c["rule"]].validate(c["input"])

      expect(result).to have_attributes(normalized: c["normalized"], count: c["count"], error: c["error"])
    end
  end

  describe "Validation#to_result" do
    it "is Success with the normalized value when there is no error" do
      expect(PastaAtlas::TextRules::MAP_NAME.validate(" Nauvis ").to_result).to eq(Dry::Monads::Success("Nauvis"))
    end

    it "is Failure with :invalid and the message id when there is an error" do
      expect(PastaAtlas::TextRules::MAP_NAME.validate("").to_result).to eq(Dry::Monads::Failure([:invalid, "error-map-name-blank"]))
    end
  end
end
