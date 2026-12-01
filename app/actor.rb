# auto_register: false
# frozen_string_literal: true

module PastaAtlas
  # Who a request acts as. It carries only the id of the user; an operation that needs the user
  # loads it. A request without a signed-in user is Anonymous; there is no user behind it.
  module Actor
    Anonymous = Data.define
    SignedIn = Data.define(:user_id)

    class Anonymous
      def signed_in? = false
      def signed_in_as?(_user_id) = false
    end

    class SignedIn
      def signed_in? = true
      def signed_in_as?(id) = user_id == id
    end
  end
end
