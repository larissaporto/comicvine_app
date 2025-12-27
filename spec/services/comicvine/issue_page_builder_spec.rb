# frozen_string_literal: true

require "rails_helper"

RSpec.describe Comicvine::IssuePageBuilder do
  let(:cache) { ActiveSupport::Cache::MemoryStore.new }
  let(:client) { instance_double(Comicvine::Client) }
  let(:builder) { described_class.new(client: client, cache: cache) }

  let(:resource_id) { "4000-36430" }

  let(:issue_payload) do
    {
      "status_code" => 1,
      "error" => "OK",
      "results" => {
        "id" => 36430,
        "name" => "The Underworld Rises Again",
        "description" => "<p>Hello</p><script>alert(1)</script><a href='x' onclick='evil()'>link</a>",
        "api_detail_url" => "https://comicvine.gamespot.com/api/issue/4000-36430/",
        "image" => { "super_url" => "https://img.example/super.jpg" },
        "character_credits" => [
          { "id" => 1807, "name" => "Superman", "api_detail_url" => "https://comicvine.gamespot.com/api/character/4005-1807/" },
          { "id" => 9999, "name" => "BadChar",  "api_detail_url" => "https://comicvine.gamespot.com/api/character/4005-9999/" }
        ]
      }
    }
  end

  let(:superman_payload) do
    {
      "status_code" => 1,
      "error" => "OK",
      "results" => {
        "id" => 1807,
        "name" => "Superman",
        "image" => { "icon_url" => "https://img.example/superman-icon.jpg" }
      }
    }
  end

  before do
    allow(client).to receive(:issue)
      .with(resource_id, field_list: described_class::ISSUE_FIELDS)
      .and_return(issue_payload)

    allow(client).to receive(:character_by_detail_url)
      .with("https://comicvine.gamespot.com/api/character/4005-1807/", field_list: described_class::CHARACTER_FIELDS)
      .and_return(superman_payload)

    allow(client).to receive(:character_by_detail_url)
      .with("https://comicvine.gamespot.com/api/character/4005-9999/", field_list: described_class::CHARACTER_FIELDS)
      .and_raise(StandardError, "boom")
  end

  it "returns normalized props (issue, characters, sourceApiUrl)" do
    props = builder.build(resource_id)

    expect(props).to include(:issue, :characters, :sourceApiUrl)

    expect(props[:issue]).to match(
      id: 36430,
      name: "The Underworld Rises Again",
      description_html: kind_of(String),
      cover_image: "https://img.example/super.jpg"
    )

    expect(props[:sourceApiUrl]).to eq("https://comicvine.gamespot.com/api/issue/4000-36430/")
  end

  it "sanitizes description_html (removes scripts and disallowed attributes)" do
    props = builder.build(resource_id)
    html = props[:issue][:description_html]

    expect(html).to include("<p>Hello</p>")
    expect(html).not_to include("<script")
    expect(html).not_to include("onclick=")
    expect(html).to include("href=")
  end

  it "hydrates characters and falls back to nil image_url on errors" do
    props = builder.build(resource_id)

    expect(props[:characters]).to match_array([
      { id: 1807, name: "Superman", image_url: "https://img.example/superman-icon.jpg" },
      { id: 9999, name: "BadChar", image_url: nil }
    ])
  end

  it "uses cache so issue fetch is only done once for the same resource_id" do
    builder.build(resource_id)
    builder.build(resource_id)

    expect(client).to have_received(:issue).once
  end

  it "uses cache so successful character hydration is only done once" do
    builder.build(resource_id)
    builder.build(resource_id)

    expect(client).to have_received(:character_by_detail_url)
      .with("https://comicvine.gamespot.com/api/character/4005-1807/", field_list: described_class::CHARACTER_FIELDS)
      .once
  end
end
