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
end
