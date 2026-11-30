# frozen_string_literal: true

RSpec.describe PastaAtlas::Actions::API::Uploads::Policy::Show do
  let(:show_policy) { instance_double(PastaAtlas::Operations::Uploads::Policy::Show) }
  let(:guest) { double("User", id: 99) }
  let(:action) { PastaAtlas::Actions::API::Uploads::Policy::Show.new(show_policy:, guest:) }

  before do
    allow(show_policy).to receive(:call).and_return(Success({max_image_bytes: 1234, max_image_count: 56}))
  end

  it "returns the limits without a session" do
    response = action.call({"rack.session" => {}})

    expect(response.status).to eq(200)
    expect(JSON.parse(response.body.join)).to eq("max_image_bytes" => 1234, "max_image_count" => 56)
    expect(response).to conform_to_openapi("GET /api/v1/uploads/policy")
  end
end
