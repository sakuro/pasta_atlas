# frozen_string_literal: true

require "stringio"

RSpec.describe Admin::AuditLog do
  it "writes one structured line with the operator, the event, the result and the details" do
    io = StringIO.new
    logger = Dry.Logger(:audit, stream: io, formatter: :json)
    audit_log = Admin::AuditLog.new(logger:)
    operator = Admin::Operator[arn: "arn:aws:sts::123456789012:assumed-role/admin/alice"]

    audit_log.record(event: "admin.user.delete", operator:, result: "deleted", user: "bob", maps: 2)

    line = JSON.parse(io.string)

    expect(line.keys - %w[progname severity time]).to contain_exactly("event", "operator", "result", "user", "maps")
    expect(line).to include(
      "event" => "admin.user.delete",
      "operator" => "arn:aws:sts::123456789012:assumed-role/admin/alice",
      "result" => "deleted",
      "user" => "bob",
      "maps" => 2
    )
  end
end
