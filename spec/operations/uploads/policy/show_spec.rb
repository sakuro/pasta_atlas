# frozen_string_literal: true

RSpec.describe PastaAtlas::Operations::Uploads::Policy::Show do
  let(:settings) { double("Settings", max_upload_image_bytes: 1234, max_upload_image_count: 56) }
  let(:operation) { PastaAtlas::Operations::Uploads::Policy::Show.new(settings:) }

  it "returns the limits of the settings" do
    expect(operation.call).to eq(Success({max_image_bytes: 1234, max_image_count: 56}))
  end
end
