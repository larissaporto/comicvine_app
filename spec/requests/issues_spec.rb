# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Issues", type: :request do
  let(:resource_id) { "4000-36430" }

  let(:builder_instance) { instance_double(Comicvine::IssuePageBuilder) }

  let(:builder_props) do
    {
      issue: {
        id: 36430,
        name: "The Underworld Rises Again",
        description_html: "<p>Hello</p>",
        cover_image: "https://img.example/super.jpg"
      },
      characters: [
        { id: 1807, name: "Superman", image_url: "https://img.example/superman-icon.jpg" }
      ],
      sourceApiUrl: "https://comicvine.gamespot.com/api/issue/4000-36430/"
    }
  end

  it "renders Issues/Show with props (success path)" do
    allow(Comicvine::IssuePageBuilder).to receive(:new).and_return(builder_instance)
    allow(builder_instance).to receive(:build).with(resource_id).and_return(builder_props)

    get "/issues/#{resource_id}"

    expect(response).to have_http_status(:ok)

    body = response.body
    expect(body).to include("Issues/Show")
    expect(body).to include(resource_id)
    expect(body).to include("The Underworld Rises Again")
    expect(body).to include("https://comicvine.gamespot.com/api/issue/4000-36430/")

    expect(builder_instance).to have_received(:build).with(resource_id).once
  end

  it "returns 502 and includes error prop when builder raises Comicvine::Client::Error" do
    allow(Comicvine::IssuePageBuilder).to receive(:new).and_return(builder_instance)
    allow(builder_instance).to receive(:build).with(resource_id).and_raise(Comicvine::Client::RequestError, "upstream failed")

    get "/issues/#{resource_id}"

    expect(response).to have_http_status(:bad_gateway)

    body = response.body
    expect(body).to include("Issues/Show")
    expect(body).to include(resource_id)
    expect(body).to include("upstream failed")
  end
end
