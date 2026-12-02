# frozen_string_literal: true

module Admin
  # One structured line in the log, so that CloudWatch Logs can answer who did what and with what
  # result. It records the attempts that reach the logic of an action, a refused one included; a
  # request that Admin::Action turns away (no operator, wrong origin) is not recorded here.
  class AuditLog
    include Deps["logger"]

    # @param event [String] for example "admin.user.delete"
    # @param operator [Operator]
    # @param result [String] for example "deleted", "name_mismatch", "failed"
    def record(event:, operator:, result:, **details)
      logger.info(event:, operator: operator.arn, result:, **details)
    end
  end
end
