# frozen_string_literal: true

require "rails_helper"

RSpec.describe Comicvine::Client do
  let(:api_key) { "test_key_123" }
  let(:client) { described_class.new(api_key: api_key) }

  describe "#initialize" do
    it "raises when api_key is missing" do
      expect { described_class.new(api_key: "  ") }
        .to raise_error(Comicvine::Client::Error, /API key is missing/)
    end
  end

  describe "#issue" do
    it "calls the /api/issue endpoint with query params and returns parsed body" do
      stub_request(:get, "https://comicvine.gamespot.com/api/issue/4000-36430/")
        .with(query: hash_including("api_key" => api_key, "format" => "json"))
        .to_return(
          status: 200,
          headers: { "Content-Type" => "application/json" },
          body: {
            status_code: 1,
            error: "OK",
            results: { id: 36430, name: "The Underworld Rises Again" }
          }.to_json
        )

      data = client.issue("4000-36430")

      expect(data["status_code"]).to eq(1)
      expect(data["results"]["id"]).to eq(36430)
    end

    it "strips leading slashes from path (regression test for /api being dropped)" do
      # We can't call #get directly (private), so we exercise it via character_by_detail_url
      # with a URL that turns into a path that could have leading slashes in other code paths.
      stub_request(:get, "https://comicvine.gamespot.com/api/character/4005-1807/")
        .with(query: hash_including("api_key" => api_key, "format" => "json"))
        .to_return(
          status: 200,
          headers: { "Content-Type" => "application/json" },
          body: { status_code: 1, error: "OK", results: { id: 1807, name: "Superman" } }.to_json
        )

      data = client.character_by_detail_url("https://comicvine.gamespot.com/api/character/4005-1807/")

      expect(data["results"]["name"]).to eq("Superman")
    end

    it "raises RequestError on non-2xx responses" do
      stub_request(:get, "https://comicvine.gamespot.com/api/issue/4000-36430/")
        .with(query: hash_including("api_key" => api_key, "format" => "json"))
        .to_return(
        status: 500,
        headers: { "Content-Type" => "application/json" },
        body: { message: "boom" }.to_json
        )

      expect { client.issue("4000-36430") }
        .to raise_error(Comicvine::Client::RequestError, /HTTP 500/)
    end

    it "raises ApiError when ComicVine status_code is not 1" do
    stub_request(:get, "https://comicvine.gamespot.com/api/issue/4000-36430/")
        .with(query: hash_including("api_key" => api_key, "format" => "json"))
        .to_return(
        status: 200,
        headers: { "Content-Type" => "application/json" },
        body: { status_code: 100, error: "Invalid API Key", results: nil }.to_json
        )

    expect { client.issue("4000-36430") }
        .to raise_error(Comicvine::Client::ApiError, /status_code=100/)
    end
  end

  describe "#character_by_detail_url" do
    it "raises RequestError for an invalid api_detail_url" do
      expect { client.character_by_detail_url("not a url") }
        .to raise_error(Comicvine::Client::RequestError, /Invalid api_detail_url/)
    end

    it "passes field_list when provided" do
      stub_request(:get, "https://comicvine.gamespot.com/api/character/4005-1807/")
        .with(query: hash_including(
          "api_key" => api_key,
          "format" => "json",
          "field_list" => "id,name,image"
        ))
        .to_return(
          status: 200,
          headers: { "Content-Type" => "application/json" },
          body: { status_code: 1, error: "OK", results: { id: 1807, name: "Superman" } }.to_json
        )

      data = client.character_by_detail_url(
        "https://comicvine.gamespot.com/api/character/4005-1807/",
        field_list: "id,name,image"
      )

      expect(data["status_code"]).to eq(1)
      expect(data["results"]["id"]).to eq(1807)
    end
  end
end
