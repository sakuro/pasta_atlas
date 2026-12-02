# frozen_string_literal: true

module Admin
  module Views
    module Users
      class Show < Admin::View
        expose :user

        expose :error do |error: nil|
          error
        end
      end
    end
  end
end
