# frozen_string_literal: true

class IssuesController < ApplicationController
  def show
    resource_id = params[:resource_id] # "4000-36430"

    client = Comicvine::Client.new
    data = client.issue(
      resource_id,
      field_list: "id,name,issue_number,description,character_credits,api_detail_url,image,volume,cover_date"
    )

    issue = data.fetch(results)
    render inertia: "Issues/Show", props: {
      resourceId: resource_id,
      sourceApiUrl: "#{Comicvine::Client::BASE_URL}/issue/#{resource_id}/"
    }

  rescue Comicvine::Client::Error => e
    render inertia: "Issues/Show", props: {
      resourceId: resource_id,
      error: e.message
    }, status: :bad_gateway
  end
end
