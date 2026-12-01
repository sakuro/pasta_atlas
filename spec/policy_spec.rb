# frozen_string_literal: true

RSpec.describe PastaAtlas::Policy do
  let(:policy_class) do
    Class.new(PastaAtlas::Policy) do
      const_set(:RULES, %i[edit].freeze)

      def initialize(actor, resource, viewable:, permitted:)
        super(actor, resource)
        @viewable = viewable
        @permitted = permitted
      end

      private def view? = @viewable

      private def permitted?(_rule) = @permitted
    end
  end

  let(:resource) { double("Resource") }
  let(:user) { double("User", id: 1) }
  let(:signed_in) { PastaAtlas::Actor::SignedIn[user:] }
  let(:anonymous) { PastaAtlas::Actor::Anonymous[] }

  describe ".require_signed_in" do
    it "succeeds with the user of a signed-in actor" do
      expect(PastaAtlas::Policy.require_signed_in(signed_in)).to eq(Success(user))
    end

    it "fails with :unauthorized for an anonymous actor" do
      expect(PastaAtlas::Policy.require_signed_in(anonymous)).to eq(Failure(:unauthorized))
    end
  end

  describe "#authorize" do
    it "fails with :not_found when the resource may not be viewed, even for a permitted actor" do
      policy = policy_class.new(signed_in, resource, viewable: false, permitted: true)

      expect(policy.authorize(:edit)).to eq(Failure(:not_found))
      expect(policy.authorize(:view)).to eq(Failure(:not_found))
    end

    it "fails with :not_found rather than :unauthorized for an anonymous actor who may not view" do
      policy = policy_class.new(anonymous, resource, viewable: false, permitted: false)

      expect(policy.authorize(:edit)).to eq(Failure(:not_found))
    end

    it "lets anyone view a viewable resource" do
      policy = policy_class.new(anonymous, resource, viewable: true, permitted: false)

      expect(policy.authorize(:view)).to eq(Success(resource))
    end

    it "fails with :unauthorized for an anonymous actor before the rule is asked" do
      policy = policy_class.new(anonymous, resource, viewable: true, permitted: true)

      expect(policy.authorize(:edit)).to eq(Failure(:unauthorized))
    end

    it "fails with :forbidden when the rule is not met" do
      policy = policy_class.new(signed_in, resource, viewable: true, permitted: false)

      expect(policy.authorize(:edit)).to eq(Failure(:forbidden))
    end

    it "succeeds with the resource when the rule is met" do
      policy = policy_class.new(signed_in, resource, viewable: true, permitted: true)

      expect(policy.authorize(:edit)).to eq(Success(resource))
    end

    it "raises ArgumentError for a rule it does not declare, whatever the resource" do
      policy = policy_class.new(anonymous, resource, viewable: false, permitted: false)

      expect { policy.authorize(:destroy) }.to raise_error(ArgumentError, /destroy/)
    end
  end

  describe "#allowed?" do
    it "tells whether #authorize succeeds" do
      expect(policy_class.new(signed_in, resource, viewable: true, permitted: true).allowed?(:edit)).to be(true)
      expect(policy_class.new(signed_in, resource, viewable: true, permitted: false).allowed?(:edit)).to be(false)
    end
  end

  describe "#permissions" do
    it "answers every declared rule, without :view" do
      policy = policy_class.new(signed_in, resource, viewable: true, permitted: true)

      expect(policy.permissions).to eq({edit: true})
    end
  end
end
