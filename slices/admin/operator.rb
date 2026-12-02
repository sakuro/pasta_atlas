# auto_register: false
# frozen_string_literal: true

module Admin
  # The IAM principal that called the admin Function URL.
  Operator = Data.define(:arn)

  class Operator
    # The last path segment of the ARN: the session name for an assumed role, the user name for an IAM user.
    def name = arn.split("/").last
  end
end
