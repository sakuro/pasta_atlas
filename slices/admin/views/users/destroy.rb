# frozen_string_literal: true

module Admin
  module Views
    module Users
      # The page of the user again, with the reason a deletion was refused.
      class Destroy < Show
        config.template = "users/show"
      end
    end
  end
end
