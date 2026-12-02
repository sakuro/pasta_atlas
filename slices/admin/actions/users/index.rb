# frozen_string_literal: true

module Admin
  module Actions
    module Users
      class Index < Admin::Action
        include Deps["queries.user_list"]

        # Mirrors the user-name rule of PastaAtlas::TextRules::NAME, which is not reused: a notice
        # must not fail when the rule changes.
        NAME_FORMAT = /\A[a-zA-Z0-9_-]{1,15}\z/
        private_constant :NAME_FORMAT

        # The offset must stay a small bigint; 10,000 pages of 20 is far beyond the expected number
        # of users.
        MAX_PAGE = 10_000
        private_constant :MAX_PAGE

        params do
          optional(:q).maybe(:string)
          optional(:page).maybe(:integer, gt?: 0, lteq?: MAX_PAGE)
          optional(:deleted).maybe(:string)
        end

        def handle(request, response)
          halt :bad_request unless request.params.valid?

          term = SearchTerm.normalize(request.params[:q])
          halt :bad_request unless term

          users = user_list.call(term:, page: request.params[:page] || 1)
          if users.rows.empty? && users.total.positive?
            response.redirect_to(Paths.users(q: term, page: users.total_pages), status: 302)
            return
          end

          response.render(view, users:, q: term, deleted: deleted_notice(request.params[:deleted]))
        end

        # The notice comes from the query string, since the admin interface has no session: only
        # something shaped like a user name is shown. Anyone who can craft a link could make an
        # operator read such a name; that is accepted, since the audience is the operators and the
        # notice changes nothing.
        private def deleted_notice(name)
          name if name&.valid_encoding? && name.match?(NAME_FORMAT)
        end
      end
    end
  end
end
