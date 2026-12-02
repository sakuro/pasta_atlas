# frozen_string_literal: true

RSpec.describe Admin::SearchTerm do
  describe ".normalize" do
    it "is empty for no term" do
      expect(Admin::SearchTerm.normalize(nil)).to eq("")
      expect(Admin::SearchTerm.normalize("")).to eq("")
    end

    it "removes white space at both ends" do
      expect(Admin::SearchTerm.normalize("  alice \n")).to eq("alice")
    end

    it "removes the Unicode white space that String#strip leaves" do
      expect(Admin::SearchTerm.normalize("\u3000alice\u3000")).to eq("alice") # IDEOGRAPHIC SPACE
      expect(Admin::SearchTerm.normalize("\u00A0alice\u00A0")).to eq("alice") # NO-BREAK SPACE
    end

    it "is empty for white space only" do
      expect(Admin::SearchTerm.normalize("   ")).to eq("")
    end

    it "keeps white space and symbols inside, which match no user" do
      expect(Admin::SearchTerm.normalize("ali ce")).to eq("ali ce")
      expect(Admin::SearchTerm.normalize("50%_off")).to eq("50%_off")
    end

    it "accepts 15 characters and refuses 16" do
      expect(Admin::SearchTerm.normalize("a" * 15)).to eq("a" * 15)
      expect(Admin::SearchTerm.normalize("a" * 16)).to be_nil
    end

    it "counts the length after the white space is removed" do
      expect(Admin::SearchTerm.normalize("  #{"a" * 15}  ")).to eq("a" * 15)
    end

    it "refuses a control character, NUL included" do
      expect(Admin::SearchTerm.normalize("a\u0000b")).to be_nil
      expect(Admin::SearchTerm.normalize("a\tb")).to be_nil
    end

    it "refuses invalid UTF-8" do
      expect(Admin::SearchTerm.normalize("a\xFFb")).to be_nil
    end
  end
end
