# frozen_string_literal: true

RSpec.describe PastaAtlas::Actions::API::Maps::Index do
  let(:list_maps) { instance_double(PastaAtlas::Operations::Maps::List) }
  let(:actor) { PastaAtlas::Actor::Anonymous[] }
  let(:actor_resolver) { instance_double(PastaAtlas::Resolvers::ActorResolver, call: actor) }
  let(:action) { PastaAtlas::Actions::API::Maps::Index.new(actor_resolver:, list_maps:) }

  let(:payload) do
    user_info = PastaAtlas::Values::UserInfo[name: "wube", display_name: "Wube", avatar_url: nil]
    map_info = PastaAtlas::Values::MapInfo[ulid: "01MAP", display_name: "My Map", user_info:, thumbnail_url: "https://cdn.example.com/wube/maps/ae8ec3ab/550f41a9/thumbnail.jpg", metadata_url: "https://cdn.example.com/wube/maps/ae8ec3ab/550f41a9/mapshot.json", updated_at: Time.new(2024, 1, 15, 12, 0, 0, "+00:00")]
    {map_infos: [map_info], page: 1, per_page: 20, total: 1}
  end

  before do
    allow(list_maps).to receive(:call).and_return(Success(payload))
  end

  it "returns 200 with JSON content type" do
    response = action.call({})

    expect(response.status).to eq(200)
    expect(response.headers["Content-Type"]).to eq("application/json")
  end

  it "returns map data with pagination metadata" do
    response = action.call({})

    body = JSON.parse(response.body.first, symbolize_names: true)
    expect(body[:maps].length).to eq(1)
    expect(body[:maps].first[:ulid]).to eq("01MAP")
    expect(body[:page]).to eq(1)
    expect(body[:per_page]).to eq(20)
    expect(body[:total]).to eq(1)
    expect(response).to conform_to_openapi("GET /api/v1/maps")
  end

  it "calls the operation with the requested page" do
    action.call({page: "3"})

    expect(list_maps).to have_received(:call).with(page: 3, actor:)
  end
end
