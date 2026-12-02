# frozen_string_literal: true

require "dry/monads"

module Admin
  module Actions
    module Users
      class Destroy < Admin::Action
        include Dry::Monads[:result]
        include Deps[
          "audit_log",
          "queries.user_detail",
          destroy_user: "operations.user.destroy"
        ]

        PARTIAL_FAILURE = "The deletion could not be completed. The user still exists, but some of their files " \
                          "may already be scheduled for deletion. Delete the user again to finish."
        private_constant :PARTIAL_FAILURE

        def handle(request, response)
          user = user_detail.call(name: request.params[:name])
          halt :not_found unless user

          actor = operator(request)
          unless Confirmation.matches?(request.params[:confirmation], user.name)
            record(actor, user, "name_mismatch")
            return refuse(response, user, 422, "The name you typed does not match. Nothing was deleted.")
          end

          case destroy(actor, user)
          in Success
            record(actor, user, "deleted")
            response.redirect_to(Paths.users(deleted: user.name), status: 303)
          in Failure
            # The operation queues the S3 prefixes one by one and the cleanup function deletes a prefix
            # without checking that the user is gone, so the messages queued before the failing one
            # may already be at work while the user still exists.
            record(actor, user, "failed")
            refuse(response, user, 502, PARTIAL_FAILURE)
          end
        end

        # An exception the operation does not turn into a Failure would leave no audit line. The audit
        # line is a stable, queryable record, so it carries only the class; the message goes to the
        # error log of the application.
        private def destroy(actor, user)
          destroy_user.call(user:)
        rescue => e
          record(actor, user, "error", error: e.class.name)
          raise
        end

        private def refuse(response, user, status, error)
          response.status = status
          response.render(view, user:, error:)
        end

        private def record(actor, user, result, **details)
          audit_log.record(
            event: "admin.user.delete",
            operator: actor,
            result:,
            user_id: user.id,
            user: user.name,
            maps: user.maps.size,
            generations: user.generation_total,
            **details
          )
        end
      end
    end
  end
end
