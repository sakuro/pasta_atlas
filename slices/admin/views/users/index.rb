# frozen_string_literal: true

module Admin
  module Views
    module Users
      class Index < Admin::View
        expose :users
        expose :q

        expose :deleted do |deleted: nil|
          deleted
        end
      end
    end
  end
end
