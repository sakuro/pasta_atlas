# frozen_string_literal: true

RSpec.describe PastaAtlas::Resolvers::LocaleResolver do
  let(:load_preferences) { instance_double(PastaAtlas::Operations::User::Preferences::Load) }
  let(:supported_locales) { %w[cs en ja ko zh-CN zh-TW] }
  let(:resolver) { PastaAtlas::Resolvers::LocaleResolver.new(load_preferences:, supported_locales:) }
  let(:actor) { PastaAtlas::Actor::SignedIn[user_id: 42] }

  describe "#call" do
    before { allow(load_preferences).to receive(:call).with(user_id: 42).and_return(Success(preference)) }

    context "when locale is set" do
      let(:preference) { double("UserPreference", locale: "ja") }

      it "returns the stored locale" do
        expect(resolver.call(actor:)).to eq("ja")
      end
    end

    context "when locale is nil (follow browser)" do
      let(:preference) { double("UserPreference", locale: nil) }

      context "with no Accept-Language header" do
        it "returns 'en'" do
          expect(resolver.call(actor:)).to eq("en")
        end
      end

      context "with an exact supported locale" do
        it "returns 'ja'" do
          expect(resolver.call(actor:, accept_language: "ja")).to eq("ja")
        end
      end

      context "with a region-qualified locale" do
        it "returns the language part" do
          expect(resolver.call(actor:, accept_language: "ja-JP")).to eq("ja")
        end
      end

      context "with an unsupported locale" do
        it "falls back to 'en'" do
          expect(resolver.call(actor:, accept_language: "xx")).to eq("en")
        end
      end

      context "with multiple locales and q-values" do
        it "returns the highest-quality supported locale" do
          expect(resolver.call(actor:, accept_language: "xx;q=0.9,ja;q=0.8,en;q=0.7")).to eq("ja")
        end

        it "reads a q-value after a space" do
          expect(resolver.call(actor:, accept_language: "en; q=0.5, ja; q=0.8")).to eq("ja")
        end

        it "reads a q-value with an uppercase name or spaces around =" do
          expect(resolver.call(actor:, accept_language: "ja;Q=0.1,ko;q = 0.2,cs;q=0.5")).to eq("cs")
        end
      end

      context "with a malformed q-value" do
        it "skips that locale instead of raising" do
          expect(resolver.call(actor:, accept_language: "ja;q=abc,cs;q=0.5")).to eq("cs")
        end
      end
    end

    context "when the actor is anonymous" do
      let(:preference) { double("UserPreference", locale: "ja") }

      it "follows the browser without loading preferences" do
        expect(resolver.call(actor: PastaAtlas::Actor::Anonymous[], accept_language: "ko")).to eq("ko")
        expect(load_preferences).not_to have_received(:call)
      end
    end
  end
end
