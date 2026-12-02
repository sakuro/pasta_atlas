# auto_register: false
# frozen_string_literal: true

module Admin
  # The IAM principal that called the admin Function URL.
  Operator = Data.define(:arn)
end
