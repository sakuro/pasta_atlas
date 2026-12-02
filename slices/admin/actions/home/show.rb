# frozen_string_literal: true

module Admin
  module Actions
    module Home
      class Show < Admin::Action
        def handle(request, response) = response.render(view, operator: operator(request))
      end
    end
  end
end
